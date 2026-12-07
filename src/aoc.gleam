//// Runner, used from the repo root:
//// `gleam run` solves today's puzzle, `gleam run -- 7` solves day 7.
//// Each reads its input from dayXX/input.txt and prints both parts.
//// Add `example` (`gleam run -- example`, `gleam run -- 7 example`) to use
//// dayXX/input_example.txt instead.
//// `gleam test` runs the day's tests instead (see test/aoc_test.gleam).
//// Set `$env:dayToRun = 3` to make "today" mean day 3 (for `gleam run`,
//// `gleam test` and fetch_input.py); `Remove-Item Env:dayToRun` undoes it.

import argv
import day01
import day02
import day03
import day04
import day05
import day06
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import gleam/time/calendar
import gleam/time/duration
import gleam/time/timestamp
import simplifile

pub fn main() -> Nil {
  let #(arguments, file) = case list.reverse(argv.load().arguments) {
    ["example", ..rest] -> #(list.reverse(rest), "input_example.txt")
    _ -> #(argv.load().arguments, "input.txt")
  }
  case pick_day(arguments) {
    Ok(day) -> run_file(day, file)
    Error(message) -> io.println(message)
  }
}

/// The day to work on as two digits ("07"): the one given, else the one in
/// the `dayToRun` environment variable, else today's.
pub fn pick_day(arguments: List(String)) -> Result(String, String) {
  case arguments {
    [] -> default_day(get_env("dayToRun"))
    [day] -> parse_day(day)
    _ -> Error("Usage: gleam run [-- [<day>] [example]]")
  }
}

/// The day to use when none is given: `override` (the value of `dayToRun`)
/// if it is set and not blank, else today's.
pub fn default_day(override: Result(String, Nil)) -> Result(String, String) {
  case override |> result.map(string.trim) {
    Ok("") | Error(_) -> today()
    Ok(day) ->
      parse_day(day)
      |> result.map_error(fn(message) { "dayToRun: " <> message })
  }
}

fn parse_day(day: String) -> Result(String, String) {
  case int.parse(day) {
    Ok(n) if n >= 1 && n <= 25 -> Ok(pad(n))
    _ -> Error("Not a day between 1 and 25: " <> day)
  }
}

@external(erlang, "aoc_ffi", "get_env")
fn get_env(name: String) -> Result(String, Nil)

/// Today's puzzle number. Puzzles unlock at midnight EST (UTC-5).
fn today() -> Result(String, String) {
  let #(date, _) =
    timestamp.system_time() |> timestamp.to_calendar(duration.hours(-5))
  case date {
    calendar.Date(year: 2026, month: calendar.December, day:) -> Ok(pad(day))
    _ -> Error("It is not December 2026 in US Eastern time; pass a day number.")
  }
}

fn pad(day: Int) -> String {
  string.pad_start(int.to_string(day), 2, "0")
}

/// Solves day `day` ("07") against dayXX/input.txt and prints both parts.
pub fn run(day: String) -> Nil {
  run_file(day, "input.txt")
}

/// Solves day `day` against dayXX/`file` and prints both parts.
pub fn run_file(day: String, file: String) -> Nil {
  let path = "day" <> day <> "/" <> file
  case file {
    "input_example.txt" -> io.println("Day " <> day <> " example data")
    _ -> io.println("Day " <> day)
  }
  case simplifile.read(path) {
    Error(_) -> io.println("missing input: " <> path)
    Ok(input) ->
      case day {
        "01" -> report(day01.part1(input), day01.part2(input))
        "02" -> report(day02.part1(input), day02.part2(input))
        "03" -> report(day03.part1(input), day03.part2(input))
        "04" -> report(day04.part1(input), day04.part2(input))
        "05" -> report(day05.part1(input), day05.part2(input))
        "06" ->
          report_text(int.to_string(day06.part1(input)), day06.part2(input))
        // Add new days here.
        _ -> io.println("day " <> day <> " not solved yet")
      }
  }
}

fn report(part1: Int, part2: Int) -> Nil {
  report_text(int.to_string(part1), int.to_string(part2))
}

/// Like `report`, for days whose answers aren't plain numbers.
fn report_text(part1: String, part2: String) -> Nil {
  io.println("Part 1: " <> part1)
  io.println("Part 2: " <> part2)
}
