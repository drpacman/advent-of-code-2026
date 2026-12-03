import gleam/int
import gleam/io
import gleam/list
import gleam/set
import gleam/string
import simplifile

type Point =
  #(Int, Int)

fn convert_lists_to_set(lists: List(List(Bool))) {
  lists_to_set(lists, 0, set.new())
}

fn lists_to_set(
  lists: List(List(Bool)),
  y: Int,
  result: set.Set(Point),
) -> set.Set(Point) {
  case lists {
    [row, ..rest] -> {
      let updated =
        list.index_fold(row, result, fn(result, value, x) {
          case value {
            True -> set.insert(result, #(x, y))
            _ -> result
          }
        })
      lists_to_set(rest, y + 1, updated)
    }
    _ -> result
  }
}

fn count_squares(trees: set.Set(Point), max_size: Int, rotate: Bool) -> Int {
  set.fold(trees, 0, fn(count, tree) {
    count + count_squares_for_position(trees, tree.0, tree.1, max_size, rotate)
  })
}

fn count_squares_for_position(
  trees: set.Set(Point),
  x: Int,
  y: Int,
  max_size: Int,
  rotate: Bool,
) -> Int {
  int.range(1, max_size, 0, fn(count, size) {
    let max_rotations = case rotate {
      True -> size
      _ -> 1
    }
    count
    + int.range(0, max_rotations, 0, fn(count, rotations) {
      case check_square(trees, x, y, size, rotations) {
        True -> count + 1
        _ -> count
      }
    })
  })
}

fn check_square(
  trees: set.Set(Point),
  x: Int,
  y: Int,
  size: Int,
  rotations: Int,
) -> Bool {
  let corners = [
    #(x, y),
    #(x + size - rotations, y + rotations),
    #(x + size - 2 * rotations, y + size),
    #(x - rotations, y + size - rotations),
  ]
  list.all(corners, set.contains(trees, _))
}

pub fn main() -> Nil {
  let assert Ok(text) = simplifile.read(from: "input/day3.txt")
  let lines =
    string.split(text, "\n")
    |> list.map(fn(line) {
      string.to_graphemes(line)
      |> list.map(fn(char) { char == "#" })
    })
  let width = list.length(lines)
  let trees = convert_lists_to_set(lines)
  let part1 = count_squares(trees, width, False)
  io.println("Part1 " <> int.to_string(part1))
  let part2 = count_squares(trees, width, True)
  io.println("Part2 " <> int.to_string(part2))
  Nil
}
