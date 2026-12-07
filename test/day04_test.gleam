import day04
import simplifile

fn example() -> String {
  let assert Ok(input) = simplifile.read("day04/input_example.txt")
  input
}

pub fn part1_test() {
  assert day04.part1(example()) == 16
}

pub fn part1_example1_test() {
  assert day04.part1("rgbrgbrgbr") == 3
}

pub fn part1_example2_test() {
  assert day04.part1("?rv") == 2
}

pub fn part1_example3_test() {
  assert day04.part1("o??v???y") == 5
}

pub fn part1_example4_test() {
  assert day04.part1("??bg?v??") == 4
}

pub fn part1_example5_test() {
  assert day04.part1("??b?????") == 1
}

pub fn part1_example6_test() {
  assert day04.part1("???") == 1
}

pub fn part2_test() {
  assert day04.part1(
      "rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r",
    )
    == 16
}
