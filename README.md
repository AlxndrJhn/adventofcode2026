# Advent of Code 2026

My solutions for [Advent of Code 2026](https://adventofcode.com/2026), in [Gleam](https://gleam.run).

## Layout

```
dayXX/input.txt        puzzle input (not committed)
dayXX/input_example.txt  example from the puzzle text (not committed)
src/dayXX.gleam        solution for day XX
src/aoc.gleam          runner
test/dayXX_test.gleam  tests against day XX's example
test/aoc_test.gleam    test entry point (picks the day)
fetch_input.py         sets up a new day
```

## Running

Needs Gleam and Erlang/OTP. From the repo root:

```sh
gleam test         # only today's tests (US Eastern date)
gleam test -- 7    # only day 7's tests
gleam test -- all  # every day's tests
gleam run          # only today's solution
gleam run -- 7     # only day 7's solution
```

`gleam test` exits with 1 if the day's tests fail.

To work on another day as if it were today (for `gleam run`, `gleam test`,
`python fetch_input.py` and the F4–F7 keys), set `dayToRun` in the terminal:

```powershell
$env:dayToRun = 3          # "today" is now day 3
Remove-Item Env:dayToRun   # back to the real date
```

A day passed on the command line still wins over `dayToRun`.

## Starting a new day

```sh
python fetch_input.py      # today's puzzle (US Eastern date, when puzzles unlock)
python fetch_input.py 7    # day 7; add --force to re-download the input
```

This downloads the input to `dayXX/input.txt`, saves the example from the
puzzle page to `dayXX/input_example.txt`, creates `src/dayXX.gleam` from a
template, adds the day to `src/aoc.gleam`, and creates `test/dayXX_test.gleam`,
which checks the example against the part 1 answer from the puzzle page (check
both; it warns when it can't find them). Steps already done are skipped. The
part 2 expected value is left at 0 for you to fill in.

It needs your adventofcode.com `session` cookie, in the `AOC_SESSION`
environment variable or in `~/.config/aoc/session`.

Puzzle inputs and examples are not committed, as requested by the Advent of
Code author (`dayXX/input*.txt` is ignored by git).
