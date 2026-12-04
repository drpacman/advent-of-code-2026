import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import simplifile

fn get_instruction_count(
  item: List(String),
  count: Int,
  mask: List(String),
) -> Result(Int, String) {
  let prefix = list.take(item, count)
  let check =
    list.zip(prefix, mask)
    |> list.map_fold(True, fn(valid, pair) {
      case pair {
        #("?", x) -> #(valid, Ok(x))
        #(x, "?") -> #(valid, Ok(x))
        #(x, y) if x == y -> #(valid, Ok(x))
        _ -> #(False, Error("mismatch"))
      }
    })

  case check {
    #(True, matched_mask) ->
      case list.drop(item, count) {
        [] -> Ok(list.length(mask))
        remaining ->
          get_instruction_count(remaining, count, result.values(matched_mask))
      }
    #(False, _) -> Error("Fail")
  }
}

fn find_instruction(item: List(String), mask_len: Int) {
  let mask = list.repeat("?", mask_len)
  let max = list.length(item)
  case get_instruction_count(item, mask_len, mask) {
    Ok(n) -> n
    Error(_) if mask_len < max -> find_instruction(item, mask_len + 1)
    _ -> panic
  }
}

pub fn main() -> Nil {
  let assert Ok(text) = simplifile.read("input/day4.txt")
  let items = string.split(text, "\n")
  let part1 =
    list.fold(items, 0, fn(count, item) {
      let n = find_instruction(string.to_graphemes(item), 1)
      count + n
    })
  io.println("Part 1 " <> int.to_string(part1))
  let combined = string.concat(items)
  let part2 = find_instruction(string.to_graphemes(combined), 1)
  io.println("Part 2 " <> int.to_string(part2))
}
