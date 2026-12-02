//// Day 2.

import gleam/list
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
  let _colors = parse(input)
  0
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
