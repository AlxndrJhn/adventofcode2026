//// Day 6.

import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option
import gleam/result
import gleam/set.{type Set}
import gleam/string

pub type Graph =
  Dict(Int, Set(Int))

/// Returns the ID of the light in the middle of the network: the one whose
/// farthest other light is the fewest connections away (the graph's centre).
pub fn part1(input: String) -> Int {
  let graph = input |> parse |> build_graph
  graph
  |> dict.keys
  |> list.map(fn(light) { #(light, eccentricity(graph, light)) })
  |> list.fold(#(0, -1), fn(best, candidate) {
    case best.1 < 0 || candidate.1 < best.1 {
      True -> candidate
      False -> best
    }
  })
  |> fn(best) { best.0 }
}

pub fn part2(input: String) -> String {
  let anchors = [#(1, #(47, 30)), #(2, #(29, 59)), #(3, #(56, 35))]
  let #(x, y) = locate(input, anchors, 2026)
  int.to_string(x) <> "," <> int.to_string(y)
}

pub fn locate(
  input: String,
  anchors: List(#(Int, #(Int, Int))),
  target: Int,
) -> #(Int, Int) {
  let graph = input |> parse |> build_graph
  let local = layout(graph)
  let assert Ok(#(transform, #(dx, dy))) =
    list.find_map(symmetries(), fn(transform) {
      fits(local, anchors, transform)
    })
  let assert Ok(position) = dict.get(local, target)
  let #(x, y) = transform(position)
  #(x + dx, y + dy)
}

fn layout(graph: Graph) -> Dict(Int, #(Int, Int)) {
  let corners =
    graph
    |> dict.filter(fn(_, neighbours) { set.size(neighbours) == 2 })
    |> dict.keys
  let assert [origin, ..others] = corners
  let from_origin = distances(graph, origin)
  let assert Ok(#(width, x_corner)) =
    others
    |> list.map(fn(corner) {
      let assert Ok(d) = dict.get(from_origin, corner)
      #(d, corner)
    })
    |> list.sort(fn(a, b) { int.compare(a.0, b.0) })
    |> list.first
  let from_x_corner = distances(graph, x_corner)
  // d0 = x + y and d1 = (width - x) + y.
  dict.map_values(from_origin, fn(light, d0) {
    let assert Ok(d1) = dict.get(from_x_corner, light)
    let x = { d0 - d1 + width } / 2
    #(x, d0 - x)
  })
}

/// Breadth-first distance from `start` to every light.
fn distances(graph: Graph, start: Int) -> Dict(Int, Int) {
  spread(graph, dict.from_list([#(start, 0)]), [start], 0)
}

fn spread(
  graph: Graph,
  seen: Dict(Int, Int),
  frontier: List(Int),
  depth: Int,
) -> Dict(Int, Int) {
  case frontier {
    [] -> seen
    _ -> {
      let #(seen, next) =
        list.fold(frontier, #(seen, []), fn(acc, light) {
          dict.get(graph, light)
          |> result.unwrap(set.new())
          |> set.fold(acc, fn(acc, neighbour) {
            let #(seen, next) = acc
            case dict.has_key(seen, neighbour) {
              True -> acc
              False -> #(dict.insert(seen, neighbour, depth + 1), [
                neighbour,
                ..next
              ])
            }
          })
        })
      spread(graph, seen, next, depth + 1)
    }
  }
}

/// The eight rotations and reflections of the grid.
fn symmetries() -> List(fn(#(Int, Int)) -> #(Int, Int)) {
  [
    fn(p: #(Int, Int)) { #(p.0, p.1) },
    fn(p: #(Int, Int)) { #(-p.0, p.1) },
    fn(p: #(Int, Int)) { #(p.0, -p.1) },
    fn(p: #(Int, Int)) { #(-p.0, -p.1) },
    fn(p: #(Int, Int)) { #(p.1, p.0) },
    fn(p: #(Int, Int)) { #(-p.1, p.0) },
    fn(p: #(Int, Int)) { #(p.1, -p.0) },
    fn(p: #(Int, Int)) { #(-p.1, -p.0) },
  ]
}

/// If `transform` plus some shift puts every anchor in place, returns both.
fn fits(
  local: Dict(Int, #(Int, Int)),
  anchors: List(#(Int, #(Int, Int))),
  transform: fn(#(Int, Int)) -> #(Int, Int),
) -> Result(#(fn(#(Int, Int)) -> #(Int, Int), #(Int, Int)), Nil) {
  let placed =
    list.map(anchors, fn(anchor) {
      let #(light, #(x, y)) = anchor
      let assert Ok(position) = dict.get(local, light)
      let #(tx, ty) = transform(position)
      #(x - tx, y - ty)
    })
  case placed {
    [shift, ..rest] ->
      case list.all(rest, fn(other) { other == shift }) {
        True -> Ok(#(transform, shift))
        False -> Error(Nil)
      }
    [] -> Error(Nil)
  }
}

/// Builds an undirected adjacency map from lines like `5-7,6,2`.
pub fn build_graph(lines: List(String)) -> Graph {
  list.fold(lines, dict.new(), fn(graph, line) {
    let assert Ok(#(from, rest)) = string.split_once(line, "-")
    let from = to_int(from)
    rest
    |> string.split(",")
    |> list.map(to_int)
    |> list.fold(graph, fn(graph, to) {
      graph |> connect(from, to) |> connect(to, from)
    })
  })
}

fn connect(graph: Graph, from: Int, to: Int) -> Graph {
  dict.upsert(graph, from, fn(existing) {
    existing |> option_set |> set.insert(to)
  })
}

fn option_set(existing: option.Option(Set(Int))) -> Set(Int) {
  case existing {
    option.Some(s) -> s
    option.None -> set.new()
  }
}

/// Number of breadth-first layers needed to reach every light from `start`.
fn eccentricity(graph: Graph, start: Int) -> Int {
  let start_set = set.from_list([start])
  layers(graph, start_set, start_set, 0)
}

fn layers(graph: Graph, seen: Set(Int), frontier: Set(Int), depth: Int) -> Int {
  let next =
    set.fold(frontier, set.new(), fn(acc, light) {
      dict.get(graph, light)
      |> result.unwrap(set.new())
      |> set.union(acc)
    })
    |> set.difference(seen)
  case set.is_empty(next) {
    True -> depth
    False -> layers(graph, set.union(seen, next), next, depth + 1)
  }
}

fn to_int(text: String) -> Int {
  let assert Ok(n) = text |> string.trim |> int.parse
  n
}

/// Splits the input into lines, tolerating Windows line endings.
pub fn parse(input: String) -> List(String) {
  input
  |> string.replace("\r\n", "\n")
  |> string.trim
  |> string.split("\n")
}
