//// Day 1.

import gleam/dict
import gleam/int
import gleam/list
import gleam/option
import gleam/order.{type Order}
import gleam/string

pub fn part1(input: String) -> Int {
  // Most frequent lines first.
  product_of_top3(input, fn(a, b) { int.compare(b, a) })
}

pub fn part2(input: String) -> Int {
  // Least frequent lines first.
  product_of_top3(input, int.compare)
}

fn product_of_top3(input: String, by_count: fn(Int, Int) -> Order) -> Int {
  parse(input)
  |> list.fold(dict.new(), fn(counts, line) {
    dict.upsert(counts, line, fn(existing) { option.unwrap(existing, 0) + 1 })
  })
  |> dict.to_list
  |> list.sort(fn(a, b) { by_count(a.1, b.1) })
  |> list.take(3)
  |> list.map(fn(pair) { pair.0 })
  |> int.product
}

pub fn parse(input: String) -> List(Int) {
  input
  |> string.replace("\r\n", "\n")
  |> string.trim
  |> string.split("\n")
  |> list.filter_map(int.parse)
}
