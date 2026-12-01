import day01
import simplifile

fn example() -> String {
  let assert Ok(input) = simplifile.read("day01/input_example.txt")
  input
}

pub fn part1_test() {
  assert day01.part1(example()) == 186_276
}

pub fn part2_test() {
  assert day01.part2(example()) == 0
}

pub fn parse_handles_crlf_test() {
  assert day01.parse("a\r\nb\r\n") == ["a", "b"]
}
