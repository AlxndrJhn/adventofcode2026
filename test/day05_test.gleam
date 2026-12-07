import day05
import simplifile

fn example() -> String {
  let assert Ok(input) = simplifile.read("day05/input_example.txt")
  input
}

pub fn part1_test() {
  assert day05.part1(example()) == 4268
}

pub fn part2_test() {
  assert day05.part2(example()) == 35_332_647
}
