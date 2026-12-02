//// Day 2.

import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option
import gleam/string

pub fn part1(input: String) -> Int {
  // Carry #(state, sum); state starts at 0 (red).
  let #(_state, total) =
    parse(input)
    |> list.fold(#(0, 0), fn(acc, color) {
      let #(state, sum) = acc
      #(color, sum + travel(state, color))
    })
  total
}

/// Distance from colour `state` forward to colour `to`, going round the
/// six-colour wheel; staying on the same colour is a full lap (6).
fn travel(state: Int, to: Int) -> Int {
  let distance = case state < to {
    True -> to - state
    False -> to - state + 6
  }
  distance
}

pub fn part2(input: String) -> Int {
  let counts =
    parse(input)
    |> list.fold(dict.new(), fn(counts, color) {
      dict.upsert(counts, color, fn(n) { option.unwrap(n, 0) + 1 })
    })
  longest_path(counts, 0, 0)
}

/// Each step takes the colour still left in `counts` with the longest travel
/// from `state`, uses up one of it and carries on until every count is zero.
fn longest_path(counts: Dict(Int, Int), state: Int, sum: Int) -> Int {
  let farthest =
    list.max(dict.keys(counts), fn(a, b) {
      int.compare(travel(state, a), travel(state, b))
    })
  case farthest {
    Error(Nil) -> sum
    Ok(best) -> {
      let counts = case dict.get(counts, best) {
        Ok(1) -> dict.delete(counts, best)
        Ok(n) -> dict.insert(counts, best, n - 1)
        Error(Nil) -> counts
      }
      longest_path(counts, best, sum + travel(state, best))
    }
  }
}

/// Turns the input into a list of colour numbers.
pub fn parse(input: String) -> List(Int) {
  input
  |> string.trim
  |> string.to_graphemes
  |> list.map(color)
}

fn color(char: String) -> Int {
  case char {
    "r" -> 0
    "o" -> 1
    "y" -> 2
    "g" -> 3
    "b" -> 4
    "v" -> 5
    _ -> panic as { "unknown colour: " <> char }
  }
}
