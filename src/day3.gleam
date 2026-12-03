import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/string
import simplifile

type Point =
  #(Int, Int)

fn lists_to_dict(
  lists: List(List(Bool)),
  row_number: Int,
  result: dict.Dict(Point, Bool),
) -> dict.Dict(Point, Bool) {
  case lists {
    [row, ..rest] -> {
      let updated =
        list.index_fold(row, result, fn(result, value, col) {
          case value {
            True -> dict.insert(result, #(col, row_number), True)
            _ -> result
          }
        })
      lists_to_dict(rest, row_number + 1, updated)
    }
    _ -> result
  }
}

fn count_squares(
  grid: dict.Dict(Point, Bool),
  grid_size: Int,
  rotate: Bool,
) -> Int {
  int.range(0, grid_size, 0, fn(count, y) {
    count
    + int.range(0, grid_size, 0, fn(count, x) {
      count + count_squares_for_position(grid, x, y, grid_size, rotate)
    })
  })
}

fn count_squares_for_position(
  grid: dict.Dict(Point, Bool),
  x: Int,
  y: Int,
  grid_size: Int,
  rotate: Bool,
) -> Int {
  int.range(1, grid_size, 0, fn(count, size) {
    let max_rotations = case rotate {
      True -> size
      _ -> 1
    }
    count
    + int.range(0, max_rotations, 0, fn(count, rotations) {
      case check_square(grid, x, y, size, rotations) {
        True -> count + 1
        _ -> count
      }
    })
  })
}

fn check_square(
  grid: dict.Dict(Point, Bool),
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
  list.all(corners, fn(p) { dict.has_key(grid, p) })
}

pub fn main() -> Nil {
  let assert Ok(text) = simplifile.read(from: "input/day3.txt")
  let lines =
    string.split(text, "\n")
    |> list.map(fn(line) {
      string.to_graphemes(line)
      |> list.map(fn(char) { char == "#" })
    })
  let grid_max = list.count(lines, fn(_x) { True })
  let grid = lists_to_dict(lines, 0, dict.new())
  let part1 = count_squares(grid, grid_max, False)
  io.println("Part1 " <> int.to_string(part1))
  let part2 = count_squares(grid, grid_max, True)
  io.println("Part2 " <> int.to_string(part2))
  Nil
}
