import gleam/function.{identity}
import gleam/int
import gleam/io
import gleam/list
import gleam/order
import gleam/result
import gleam/string
import simplifile

fn compare_list_length(a, b) -> order.Order {
  int.compare(list.length(a), list.length(b))
}

fn result(input) {
  let assert [[a, ..], [b, ..], [c, ..], ..] = list.take(input, 3)
  a * b * c
}

pub fn main() -> Nil {
  let assert Ok(text) = simplifile.read(from: "input/day1.txt")
  let ids = string.split(text, "\n") |> list.map(int.parse) |> result.values
  let sorted =
    list.sort(ids, int.compare)
    |> list.chunk(identity)
    |> list.sort(compare_list_length)

  io.println("Part 1:" <> int.to_string(result(list.reverse(sorted))))
  io.println("Part 2:" <> int.to_string(result(sorted)))
}
