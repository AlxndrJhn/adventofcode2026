//// Day 3.

import gleam/int
import gleam/list
import gleam/set.{type Set}
import gleam/string

pub fn part1(input: String) -> Int {
  let matrix = parse(input)
  let filled = filled_cells(matrix)
  let has = set.contains(filled, _)

  // Take every "#" as a top-left corner and count the side lengths whose
  // other three corners are "#" too. A side can't reach the grid's height.
  use count, #(i, j) <- set.fold(filled, 0)
  use count, side <- int.range(1, list.length(matrix), count)
  case
    has(#(i + side, j)) && has(#(i, j + side)) && has(#(i + side, j + side))
  {
    True -> count + 1
    False -> count
  }
}

/// The #(row, column) positions of every "#" in the matrix.
fn filled_cells(matrix: List(List(String))) -> Set(#(Int, Int)) {
  use acc, row, i <- list.index_fold(matrix, set.new())
  use acc, cell, j <- list.index_fold(row, acc)
  case cell {
    "#" -> set.insert(acc, #(i, j))
    _ -> acc
  }
}

pub fn part2(input: String) -> Int {
  let matrix = parse(input)
  let filled = filled_cells(matrix)
  let has = set.contains(filled, _)
  let size = list.length(matrix)

  // A square is spanned by a corner and an edge vector #(a, b). Rotating the
  // vector by 90° yields the same square, so only take a > 0 and b >= 0 to
  // count each square once. The other corners are p + v, p + v + w and p + w,
  // where w is v rotated by 90°: #(-b, a).
  use count, #(i, j) <- set.fold(filled, 0)
  use count, a <- int.range(1, size, count)
  use count, b <- int.range(0, size - a, count)
  case
    has(#(i + a, j + b))
    && has(#(i + a - b, j + b + a))
    && has(#(i - b, j + a))
  {
    True -> count + 1
    False -> count
  }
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
