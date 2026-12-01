//// Day 1.

import gleam/dict
import gleam/int
import gleam/list
import gleam/option
import gleam/string

pub fn part1(input: String) -> Int {
  let lines = parse(input)

  let product =
    lines
    |> list.fold(dict.new(), fn(counts, line) {
      dict.upsert(counts, line, fn(existing) { option.unwrap(existing, 0) + 1 })
    })
    |> dict.to_list
    |> list.sort(fn(a, b) { int.compare(b.1, a.1) })
    |> list.take(3)
    |> list.map(fn(pair) { pair.0 })
    |> list.map(fn(line) {
      let assert Ok(n) = int.parse(line)
      n
    })
    |> list.fold(1, fn(product, count) { product * count })

  product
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
