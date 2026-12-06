//// Day 3.

import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string

pub fn part1(input: String) -> Int {
  let matrix = parse(input)
  let height = list.length(matrix)
  let width = case matrix {
    [first, ..] -> list.length(first)
    [] -> 0
  }
  let cells = to_dict(matrix)
  let filled = fn(i, j) { dict.get(cells, #(i, j)) == Ok("#") }

  // For every "#" taken as the top-left corner, try each side length that
  // still fits in the grid and count the squares whose other corners are "#".
  use count, #(i, j) <- list.fold(dict.keys(cells), 0)
  case filled(i, j) {
    False -> count
    True -> {
      let max_side = int.min(height - 1 - i, width - 1 - j)
      count + count_squares(filled, i, j, 1, max_side)
    }
  }
}

/// Counts the side lengths `side..max_side` whose square with top-left corner
/// (i, j) has "#" on its other three corners.
fn count_squares(
  filled: fn(Int, Int) -> Bool,
  i: Int,
  j: Int,
  side: Int,
  max_side: Int,
) -> Int {
  case side > max_side {
    True -> 0
    False -> {
      let found = case
        filled(i + side, j) && filled(i, j + side) && filled(i + side, j + side)
      {
        True -> 1
        False -> 0
      }
      found + count_squares(filled, i, j, side + 1, max_side)
    }
  }
}

/// Indexes the matrix by #(row, column).
fn to_dict(matrix: List(List(String))) -> Dict(#(Int, Int), String) {
  use acc, row, i <- list.index_fold(matrix, dict.new())
  use acc, cell, j <- list.index_fold(row, acc)
  dict.insert(acc, #(i, j), cell)
}

pub fn part2(input: String) -> Int {
  let _lines = parse(input)
  0
}

/// Parses the input into a matrix of cells: one row per line, one cell per
/// character. Tolerates Windows line endings and surrounding blank lines.
pub fn parse(input: String) -> List(List(String)) {
  input
  |> string.replace("\r\n", "\n")
  |> string.trim
  |> string.split("\n")
  |> list.map(string.to_graphemes)
}
