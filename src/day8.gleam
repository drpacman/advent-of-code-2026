import gleam/float
import gleam/int
import gleam/io
import gleam/result
import gleam/string

fn triangular_root(x: Int) {
  let assert Ok(result) = int.square_root(1 + { 8 * x })
  float.truncate({ -1.0 +. result } /. 2.0)
}

fn triangle(n: Int) {
  n * { n + 1 } / 2
}

fn get_char(target: Int, input: String) -> String {
  let len = string.length(input)
  case target < len {
    True -> {
      // get the letter from the original input
      string.drop_start(input, target) |> string.first |> result.unwrap("")
    }
    False -> {
      // which loop generated this position 
      let n = triangular_root(target - len) + 1
      // what position in the extension is the letter at
      let offset = target - len - triangle(n - 1) + 1
      // look up where its originated from
      get_char(n + { n - offset } - 1, input)
    }
  }
}

fn generate(input: String, start: Int, len: Int) {
  // zero based index so take one off the provided start point
  int.range(0, len, "", fn(acc, i) { acc <> get_char(start - 1 + i, input) })
}

pub fn main() {
  io.println("Part 1: " <> generate("cwnfmhvt", 1347, 16))
  io.println("Part 1: " <> generate("cwnfmhvt", 100_000_000_001_347, 16))
}
