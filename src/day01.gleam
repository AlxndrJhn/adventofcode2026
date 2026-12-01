//// Day 1.

import gleam/string

pub fn part1(input: String) -> Int {
  let _lines = parse(input)
  0
}

pub fn part2(input: String) -> Int {
  let _lines = parse(input)
  0
}

/// Splits the input into lines, tolerating Windows line endings.
pub fn parse(input: String) -> List(String) {
  input
  |> string.replace("\r\n", "\n")
  |> string.trim
  |> string.split("\n")
}
