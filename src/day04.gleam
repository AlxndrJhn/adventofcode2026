//// Day 4.

import gleam/dict
import gleam/int
import gleam/list
import gleam/string

pub fn part1(input: String) -> Int {
  input
  |> parse
  |> list.map(shortest_instruction)
  |> int.sum
}

fn shortest_instruction(line: String) -> Int {
  let cells = string.to_graphemes(line)
  let length = list.length(cells)
  find_period(cells, 1, length)
}

fn find_period(cells: List(String), period: Int, length: Int) -> Int {
  case period >= length || has_period(cells, period) {
    True -> period
    False -> find_period(cells, period + 1, length)
  }
}

fn has_period(cells: List(String), period: Int) -> Bool {
  let result =
    list.index_fold(cells, Ok(dict.new()), fn(acc, cell, i) {
      case acc, cell {
        Error(_), _ -> acc
        _, "?" -> acc
        Ok(seen), _ ->
          case dict.get(seen, i % period) {
            Ok(letter) if letter != cell -> Error(Nil)
            Ok(_) -> acc
            Error(_) -> Ok(dict.insert(seen, i % period, cell))
          }
      }
    })
  result != Error(Nil)
}

pub fn part2(input: String) -> Int {
  input
  |> parse
  |> string.concat
  |> shortest_instruction
}

/// Splits the input into lines, tolerating Windows line endings.
pub fn parse(input: String) -> List(String) {
  input
  |> string.replace("\r\n", "\n")
  |> string.trim
  |> string.split("\n")
}
