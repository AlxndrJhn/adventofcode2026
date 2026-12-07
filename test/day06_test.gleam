import day06
import simplifile

fn example() -> String {
  let assert Ok(input) = simplifile.read("day06/input_example.txt")
  input
}

pub fn part1_test() {
  assert day06.part1(example()) == 6
}

pub fn part2_test() {
  let anchors = [#(1, #(11, 20)), #(2, #(10, 22)), #(3, #(12, 20))]
  assert day06.locate(example(), anchors, 7) == #(12, 22)
}
