import day03

pub fn parse_test() {
  assert day03.parse("\r\n#.\r\n.#\r\n\r\n") == [["#", "."], [".", "#"]]
}

pub fn part1_example1_test() {
  let grid =
    "
#...#
.....
.....
.....
#...#
"
  assert day03.part1(grid) == 1
}

pub fn part1_example2_test() {
  let grid =
    "
.#..#
.....
.....
.#..#
.....

"
  assert day03.part1(grid) == 1
}

pub fn part1_example3_test() {
  let grid =
    "
.....
.....
.##..
.##..
.....
"
  assert day03.part1(grid) == 1
}

pub fn part1_example4_test() {
  let grid =
    "
#.###
.##.#
##.##
.#.#.
.##.#
"
  assert day03.part1(grid) == 1
}

//
pub fn part1_example5_test() {
  let grid =
    "
#..#
.##.
.##.
#..#
"
  assert day03.part1(grid) == 2
}

pub fn part1_example6_test() {
  let grid =
    "
#...#
.....
..#.#
.....
#.#.#
"
  assert day03.part1(grid) == 2
}

pub fn part1_example7_test() {
  let grid =
    "
#...#..
.......
..#...#
.......
#...#..
.......
..#...#
"
  assert day03.part1(grid) == 2
}

pub fn part1_example8_test() {
  let grid =
    "
.##..
.##.#
.....
#.##.
..##.
"
  assert day03.part1(grid) == 2
}

pub fn part1_example9_test() {
  let grid =
    "
#.#.#
.....
#.#.#
.....
#.#.#
"
  assert day03.part1(grid) == 5
}

pub fn part1_example10_test() {
  let grid =
    "
#####
#####
#####
#####
#####
"
  assert day03.part1(grid) == 30
}

//
pub fn part2_example1_test() {
  let grid =
    "
#...#
.....
.....
.....
#...#
"
  assert day03.part2(grid) == 1
}

pub fn part2_example2_test() {
  let grid =
    "
.#...
....#
.....
#....
...#.
"
  assert day03.part2(grid) == 1
}

pub fn part2_example3_test() {
  let grid =
    "
..#..
.....
#...#
.....
..#..

"
  assert day03.part2(grid) == 1
}

pub fn part2_example4_test() {
  let grid =
    "
....#..
.......
#......
.......
......#
.......
..#....
"
  assert day03.part2(grid) == 1
}

//
pub fn part2_example5_test() {
  let grid =
    "
#..#..#
.......
.......
#..#..#
.......
.......
#..#..#
"
  assert day03.part2(grid) == 6
}

pub fn part2_example6_test() {
  let grid =
    "
..#....
....#..
.#....#
...#...
#....#.
..#....
....#..
"
  assert day03.part2(grid) == 6
}

pub fn part2_example7_test() {
  let grid =
    "
#.###
.##.#
##.##
.#.#.
.##.#
"
  assert day03.part2(grid) == 5
}

pub fn part2_example8_test() {
  let grid =
    "
#######
#######
#######
#######
#######
#######
#######
"
  assert day03.part2(grid) == 196
}
