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
  list.take(input, 3)
  |> list.fold(1, fn(acc, a) {
    let x = list.first(a)
    result.unwrap(x, 1) * acc
  })
  |> int.to_string
}

pub fn main() -> Nil {
  let assert Ok(text) = simplifile.read(from: "input/day1.txt")
  let assert Ok(ids) = string.split(text, "\n") |> list.try_map(int.parse)
  let sorted =
    list.sort(ids, int.compare)
    |> list.chunk(identity)
    |> list.sort(compare_list_length)

  io.println("Part 1:" <> result(list.reverse(sorted)))
  io.println("Part 2:" <> result(sorted))
}
