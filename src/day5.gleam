import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/set
import gleam/string
import simplifile

type Instruction =
  fn(Int) -> Int

fn parse_instructions(input: List(String)) -> List(Instruction) {
  list.map(input, fn(raw) {
    let ins = string.drop_start(raw, 1) |> string.drop_end(1)
    case ins {
      "oct" -> octal
      "bksp" -> backspace
      other -> {
        case string.to_graphemes(other) {
          [x, "-", ">", y] -> replace(_, to_digit(x), to_digit(y))
          ["*", x] -> times(_, to_digit(x))
          ["/", x] -> divide(_, to_digit(x))
          [x] -> add_digit(_, to_digit(x))
          unexpected -> {
            echo unexpected
            panic
          }
        }
      }
    }
  })
}

fn octal(input: Int) -> Int {
  int.to_base8(input) |> int.parse |> result.unwrap(-1)
}

fn backspace(input: Int) -> Int {
  input / 10
}

fn replace(input: Int, x: Int, y: Int) -> Int {
  int.to_string(input)
  |> string.replace(int.to_string(x), int.to_string(y))
  |> int.parse
  |> result.unwrap(-1)
}

fn times(input: Int, x: Int) -> Int {
  input * x
}

fn divide(input: Int, x: Int) -> Int {
  input / x
}

fn add_digit(input: Int, x: Int) {
  input * 10 + x
}

fn to_digit(d: String) -> Int {
  int.parse(d) |> result.unwrap(-1)
}

fn calculate(instructions: List(fn(Int) -> Int)) -> Int {
  list.fold(instructions, 0, fn(input, ins) { ins(input) })
}

fn permutations(
  current: List(Instruction),
  available: List(Instruction),
  depth: Int,
  result: List(Int),
) -> List(Int) {
  case depth {
    4 -> result
    _ -> {
      list.map(available, fn(ins) {
        let next = list.append(current, [ins])
        permutations(
          next,
          available,
          depth + 1,
          list.append(result, [calculate(next)]),
        )
      })
      |> list.flatten
    }
  }
}

fn sum_results(results: set.Set(Int)) -> String {
  set.fold(results, 0, fn(sum, x) { sum + x }) |> int.to_string
}

fn converge(
  input: set.Set(Int),
  instructions: List(Instruction),
) -> set.Set(Int) {
  let next =
    set.fold(input, set.new(), fn(results, x) {
      let next =
        list.map(instructions, fn(ins) { ins(x) })
        |> list.filter(fn(x) { x < 10_000 && x >= 0 })
      set.union(results, set.from_list(next))
    })
  case set.difference(next, input) |> set.to_list {
    [] -> input
    _ -> converge(next, instructions)
  }
}

pub fn main() {
  let assert Ok(text) = simplifile.read("input/day5.txt")
  let raw_instructions = string.split(text, " ")
  let instructions = parse_instructions(raw_instructions)
  let part1 = set.from_list(permutations([], instructions, 1, []))
  io.println("Part 1 " <> sum_results(part1))
  let part2 = converge(set.from_list([0]), instructions)
  io.println("Part 2 " <> sum_results(part2))
  Nil
}
