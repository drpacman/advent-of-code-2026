import gleam/function.{identity}
import gleam/int
import gleam/io
import gleam/list
import gleam/string
import simplifile

pub fn next_step(journey: List(Int), current: Int, distance: Int) -> Int {
  case journey {
    [] -> distance
    [colour, ..rest] if colour == current -> {
      next_step(rest, colour, distance + 6)
    }
    [colour, ..rest] -> {
      let step = { 6 + colour - current } % 6
      next_step(rest, colour, distance + step)
    }
  }
}

fn to_ints(s: List(String), result: List(Int)) -> List(Int) {
  case s {
    [] -> result
    [head, ..tail] -> {
      let value = case head {
        "r" -> 0
        "o" -> 1
        "y" -> 2
        "g" -> 3
        "b" -> 4
        "v" -> 5
        _ -> panic
      }
      to_ints(tail, list.append(result, [value]))
    }
  }
}

pub fn main() -> Nil {
  let assert Ok(text) = simplifile.read(from: "input/day2.txt")
  let t = to_ints(string.to_graphemes(text), [])
  io.println("Part1 " <> int.to_string(next_step(t, 0, 0)))
  let sorted = list.sort(t, int.compare) |> list.chunk(identity)
  let assert [r, ..rest] = sorted
  let reordered = list.append([r], list.reverse(rest)) |> list.flatten
  io.println("Part2 " <> int.to_string(next_step(reordered, 0, 0)))
}
