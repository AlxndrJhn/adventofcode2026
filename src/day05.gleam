//// Day 5.

import gleam/int
import gleam/list
import gleam/set.{type Set}
import gleam/string

pub type Button {
  Append(String)
  Multiply(Int)
  Divide(Int)
  Replace(from: String, to: String)
  Octal
  Backspace
}

/// Sums every distinct value reachable with at most 3 button presses
/// (including the starting 0).
pub fn part1(input: String) -> Int {
  input |> parse_buttons |> sum_reachable(press, 3)
}

/// Sums every distinct value reachable with any number of presses on a
/// screen limited to four digits.
pub fn part2(input: String) -> Int {
  input |> parse_buttons |> sum_reachable(press_limited, -1)
}

/// Breadth-first search from 0; a negative `max_presses` means unlimited.
fn sum_reachable(
  buttons: List(Button),
  step: fn(Int, Button) -> Int,
  max_presses: Int,
) -> Int {
  let start = set.from_list([0])
  reachable(start, start, buttons, step, max_presses)
  |> set.fold(0, int.add)
}

fn reachable(
  seen: Set(Int),
  frontier: Set(Int),
  buttons: List(Button),
  step: fn(Int, Button) -> Int,
  presses_left: Int,
) -> Set(Int) {
  case presses_left == 0 || set.is_empty(frontier) {
    True -> seen
    False -> {
      let next =
        set.fold(frontier, set.new(), fn(acc, value) {
          list.fold(buttons, acc, fn(acc, button) {
            set.insert(acc, step(value, button))
          })
        })
        |> set.difference(seen)
      reachable(set.union(seen, next), next, buttons, step, presses_left - 1)
    }
  }
}

/// Like `press`, but a press that would exceed four digits does nothing.
fn press_limited(value: Int, button: Button) -> Int {
  case press(value, button) {
    next if next > 9999 -> value
    next -> next
  }
}

pub fn press(value: Int, button: Button) -> Int {
  case button {
    Append(digits) ->
      case value {
        0 -> to_int(digits)
        _ -> to_int(int.to_string(value) <> digits)
      }
    Multiply(a) -> value * a
    Divide(a) -> value / a
    Replace(from, to) ->
      int.to_string(value) |> string.replace(from, to) |> to_int
    Octal -> int.to_base8(value) |> to_int
    Backspace -> value / 10
  }
}

fn to_int(digits: String) -> Int {
  let assert Ok(n) = int.parse(digits)
  n
}

/// Parses the button list, e.g. `[9] [*9] [/2] [1->9] [oct] [bksp]`.
pub fn parse_buttons(input: String) -> List(Button) {
  input
  |> string.split("[")
  |> list.filter_map(fn(chunk) {
    case string.split_once(chunk, "]") {
      Ok(#(label, _)) -> Ok(parse_button(label))
      Error(_) -> Error(Nil)
    }
  })
}

fn parse_button(label: String) -> Button {
  case label {
    "oct" -> Octal
    "bksp" -> Backspace
    "*" <> a -> Multiply(to_int(a))
    "/" <> a -> Divide(to_int(a))
    _ ->
      case string.split_once(label, "->") {
        Ok(#(from, to)) -> Replace(from, to)
        Error(_) -> Append(label)
      }
  }
}
