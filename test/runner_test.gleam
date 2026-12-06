//// Tests for the runner's day selection (run with `gleam test -- all`).

import aoc

pub fn day_to_run_overrides_today_test() {
  assert aoc.default_day(Ok("3")) == Ok("03")
  assert aoc.default_day(Ok(" 12 ")) == Ok("12")
}

pub fn day_to_run_rejects_bad_days_test() {
  assert aoc.default_day(Ok("26"))
    == Error("dayToRun: Not a day between 1 and 25: 26")
  assert aoc.default_day(Ok("x"))
    == Error("dayToRun: Not a day between 1 and 25: x")
}

pub fn blank_day_to_run_means_today_test() {
  assert aoc.default_day(Ok("")) == aoc.default_day(Error(Nil))
}

pub fn argument_beats_day_to_run_test() {
  assert aoc.pick_day(["7"]) == Ok("07")
}
