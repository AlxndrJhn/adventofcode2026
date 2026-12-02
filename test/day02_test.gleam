import day02

pub fn part1_extra_example1_test() {
  assert day02.part1("roygbv") == 11
}

pub fn part1_extra_example2_test() {
  assert day02.part1("vbgyor") == 30
}

pub fn part1_extra_example3_test() {
  assert day02.part1("vvvvvv") == 35
}

pub fn part1_example_test() {
  assert day02.part1("obbvb") == 16
}

pub fn part2_example1_test() {
  assert day02.part2("rybryb") == 32
}

pub fn part2_example2_test() {
  assert day02.part2("vrvbvg") == 33
}

pub fn part2_example3_test() {
  assert day02.part2("groovyyoyo") == 55
}

pub fn part2_example4_test() {
  assert day02.part2("roygbvroygbvroygbv") == 103
}
