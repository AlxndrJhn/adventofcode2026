"""Prepare an Advent of Code 2026 day: download the input and scaffold the Gleam code.

Usage:
    python fetch_input.py            # today's puzzle (by US Eastern time, when AoC unlocks)
    python fetch_input.py 7          # day 7
    python fetch_input.py 7 --force  # re-download an existing input.txt

For the given day it
  1. downloads the input to dayXX/input.txt,
  2. saves the example input from the puzzle page to dayXX/input_example.txt,
  3. creates src/dayXX.gleam from a template,
  4. adds the day to the runner in src/aoc.gleam,
  5. creates test/dayXX_test.gleam, which checks the example against the part 1
     answer from the puzzle page (0 if it cannot be found).
Steps that are already done are skipped, so it is safe to run again.

The session cookie is read from the AOC_SESSION environment variable or,
failing that, from ~/.config/aoc/session. Get it from the "session" cookie
on adventofcode.com in your browser.
"""

import argparse
import html
import os
import re
import shutil
import subprocess
import sys
import urllib.error
import urllib.request
from datetime import datetime, timedelta, timezone
from pathlib import Path

YEAR = 2026
ROOT = Path(__file__).resolve().parent
RUNNER = ROOT / "src" / "aoc.gleam"
RUNNER_MARKER = "// Add new days here."
SESSION_FILE = Path.home() / ".config" / "aoc" / "session"
USER_AGENT = "github.com/AlxndrJhn/adventofcode2026 fetch_input.py"

MODULE_TEMPLATE = """\
//// Day {day}.

import gleam/string

pub fn part1(input: String) -> Int {{
  let _lines = parse(input)
  0
}}

pub fn part2(input: String) -> Int {{
  let _lines = parse(input)
  0
}}

/// Splits the input into lines, tolerating Windows line endings.
pub fn parse(input: String) -> List(String) {{
  input
  |> string.replace("\\r\\n", "\\n")
  |> string.trim
  |> string.split("\\n")
}}
"""

TESTS_TEMPLATE = """\
import {mod}
import simplifile

fn example() -> String {{
  let assert Ok(input) = simplifile.read("{example_path}")
  input
}}

pub fn part1_test() {{
  assert {mod}.part1(example()) == {part1}
}}

pub fn part2_test() {{
  assert {mod}.part2(example()) == 0
}}
"""


# --- Advent of Code -----------------------------------------------------------


def today_in_eastern() -> datetime:
    # AoC unlocks at midnight EST (UTC-5); December has no daylight saving time.
    return datetime.now(timezone(timedelta(hours=-5)))


def default_day() -> int:
    # dayToRun (e.g. $env:dayToRun = 3) stands in for today, like in src/aoc.gleam.
    override = os.environ.get("dayToRun", "").strip()
    if override:
        if not override.isdigit() or not 1 <= int(override) <= 25:
            sys.exit(f"dayToRun: Not a day between 1 and 25: {override}")
        return int(override)
    now = today_in_eastern()
    if now.year != YEAR or now.month != 12:
        sys.exit(f"It is not December {YEAR} in US Eastern time; pass a day number.")
    return now.day


def read_session() -> str:
    session = os.environ.get("AOC_SESSION", "").strip()
    if not session and SESSION_FILE.is_file():
        session = SESSION_FILE.read_text(encoding="utf-8").strip()
    if not session:
        sys.exit(f"No session cookie: set AOC_SESSION or write it to {SESSION_FILE}")
    return session


def get(path: str, session: str) -> bytes:
    request = urllib.request.Request(
        f"https://adventofcode.com/{YEAR}/{path}",
        headers={"Cookie": f"session={session}", "User-Agent": USER_AGENT},
    )
    with urllib.request.urlopen(request, timeout=30) as response:
        return response.read()


def download_input(day: int, session: str, force: bool) -> None:
    target = ROOT / f"day{day:02d}" / "input.txt"
    rel = target.relative_to(ROOT).as_posix()
    if target.exists() and not force:
        print(f"skip  {rel} already exists (use --force to re-download)")
        return
    try:
        data = get(f"day/{day}/input", session)
    except urllib.error.HTTPError as err:
        if err.code == 404:
            sys.exit(f"Day {day} is not unlocked yet (HTTP 404).")
        if err.code in (400, 500):
            sys.exit(f"HTTP {err.code}: the session cookie is probably invalid or expired.")
        sys.exit(f"HTTP {err.code}: {err.reason}")
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(data)
    print(f"save  {rel} ({data.count(b'\n')} lines)")


def strip_tags(fragment: str) -> str:
    return html.unescape(re.sub(r"<[^>]+>", "", fragment))


def parse_example(page: str) -> tuple[str | None, str | None]:
    """Guesses the example input and part 1 answer from a puzzle page.

    The example is the first code block in part 1's description; the answer is
    usually the last emphasised code span in it.
    """
    article = re.search(r'<article class="day-desc">(.*?)</article>', page, re.S)
    if not article:
        return None, None
    part1 = article.group(1)
    block = re.search(r"<pre><code>(.*?)</code></pre>", part1, re.S)
    example = strip_tags(block.group(1)).rstrip("\n") if block else None
    answers = re.findall(r"<code><em>(.*?)</em></code>|<em><code>(.*?)</code></em>", part1, re.S)
    answer = strip_tags("".join(answers[-1])).strip() if answers else None
    return example, answer


def fetch_example(day: int, session: str) -> tuple[str | None, str | None]:
    try:
        page = get(f"day/{day}", session).decode("utf-8")
    except (urllib.error.URLError, UnicodeDecodeError) as err:
        print(f"warn  could not read the puzzle page ({err}); using placeholders")
        return None, None
    return parse_example(page)


# --- Gleam scaffolding --------------------------------------------------------


def read_lf(path: Path) -> str:
    return path.read_text(encoding="utf-8")


def write_lf(path: Path, text: str) -> None:
    path.write_text(text, encoding="utf-8", newline="\n")


def add_import(source: str, mod: str) -> str:
    """Adds `import mod` after the last `import dayNN` line, or after the first import."""
    lines = source.split("\n")
    day_imports = [i for i, line in enumerate(lines) if re.fullmatch(r"import day\d\d", line)]
    imports = [i for i, line in enumerate(lines) if line.startswith("import ")]
    at = (day_imports or imports[:1] or [-1])[-1] + 1
    lines.insert(at, f"import {mod}")
    return "\n".join(lines)


def has_import(source: str, mod: str) -> bool:
    return re.search(rf"^import {mod}$", source, re.M) is not None


def gleam_int(answer: str | None) -> str:
    if answer and re.fullmatch(r"-?\d+", answer):
        return answer
    return "0"


def create_module(day: int, mod: str) -> None:
    path = ROOT / "src" / f"{mod}.gleam"
    rel = path.relative_to(ROOT).as_posix()
    if path.exists():
        print(f"skip  {rel} already exists")
        return
    write_lf(path, MODULE_TEMPLATE.format(day=day))
    print(f"new   {rel}")


def add_to_runner(day: int, mod: str) -> None:
    rel = RUNNER.relative_to(ROOT).as_posix()
    source = read_lf(RUNNER)
    if has_import(source, mod):
        print(f"skip  {rel} already runs {mod}")
        return
    if RUNNER_MARKER not in source:
        print(f"warn  {rel} has no '{RUNNER_MARKER}' line; add {mod} by hand")
        return
    source = add_import(source, mod)
    case = f'"{day:02d}" -> report({mod}.part1(input), {mod}.part2(input))'
    source = re.sub(
        rf"^(\s*)({re.escape(RUNNER_MARKER)})",
        lambda m: f"{m.group(1)}{case}\n{m.group(1)}{m.group(2)}",
        source,
        count=1,
        flags=re.M,
    )
    write_lf(RUNNER, source)
    print(f"edit  {rel} (import and case for {mod})")


def save_example(path: Path, example: str | None) -> None:
    rel = path.relative_to(ROOT).as_posix()
    if path.exists():
        print(f"skip  {rel} already exists")
        return
    if example is None:
        print(f"warn  no example found on the puzzle page; paste it into {rel} by hand")
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    write_lf(path, example + "\n")
    print(f"save  {rel} ({example.count(chr(10)) + 1} lines)")


def create_tests(path: Path, mod: str, example_path: Path, answer: str | None) -> None:
    rel = path.relative_to(ROOT).as_posix()
    if path.exists():
        print(f"skip  {rel} already exists")
        return
    if gleam_int(answer) == "0":
        print("warn  no numeric part 1 answer found; fill in the expected value by hand")
    source = TESTS_TEMPLATE.format(
        mod=mod,
        example_path=example_path.relative_to(ROOT).as_posix(),
        part1=gleam_int(answer),
    )
    write_lf(path, source)
    print(f"new   {rel} (part 1 expects {gleam_int(answer)})")


def format_gleam() -> None:
    gleam = shutil.which("gleam")
    if gleam is None:
        print("warn  gleam not on PATH; skipped gleam format")
        return
    subprocess.run([gleam, "format", "src", "test"], cwd=ROOT, check=True)


# --- main ---------------------------------------------------------------------


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("day", nargs="?", type=int, help="day number (default: today)")
    parser.add_argument("-f", "--force", action="store_true", help="re-download an existing input")
    args = parser.parse_args()

    day = args.day if args.day is not None else default_day()
    if not 1 <= day <= 25:
        sys.exit(f"Day must be between 1 and 25, got {day}.")
    mod = f"day{day:02d}"
    session = read_session()

    example_path = ROOT / mod / "input_example.txt"
    tests_path = ROOT / "test" / f"{mod}_test.gleam"

    download_input(day, session, args.force)
    example, answer = None, None
    if not example_path.exists() or not tests_path.exists():
        example, answer = fetch_example(day, session)
    save_example(example_path, example)
    create_module(day, mod)
    add_to_runner(day, mod)
    create_tests(tests_path, mod, example_path, answer)
    format_gleam()
    print(f"\nReady: edit src/{mod}.gleam, then run `gleam test -- {day}`.")


if __name__ == "__main__":
    main()
