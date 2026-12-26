import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string
import simplifile

/// A is at 10606,13707
// B is +17,-161 from A
// C is -91,+60 from D.
// E is at 10379,13888
// G is +0,-0 from H
// SHOVEL is between F and C
// F is at 9960,13817
// D is between E and B

type Point =
  #(Int, Int)

type Instruction {
  At(id: String, coords: Point)
  Distance(id: String, coords: Point, target: String)
  Between(id: String, from: String, to: String)
}

fn parse_point(in: String) -> Point {
  let assert [x, y] =
    string.split(in, ",") |> list.map(int.parse) |> result.values
  #(x, y)
}

fn parse(line: String) -> Instruction {
  case string.split(line, " ") {
    [id, "is", "at", point] -> {
      At(id, parse_point(point))
    }
    [id, "is", point, "from", target] -> {
      Distance(id, parse_point(point), target)
    }
    [id, "is", "between", from, "and", to] -> {
      Between(id, from, to)
    }
    _ -> panic
  }
}

fn resolve(
  instruction: Instruction,
  instructions: dict.Dict(String, Instruction),
) -> #(Bool, Instruction) {
  case instruction {
    At(_, _) -> #(False, instruction)
    Distance(id, #(x1, y1), target) -> {
      case dict.get(instructions, target) {
        Ok(At(_, #(x2, y2))) -> #(True, At(id, #(x2 + x1, y2 + y1)))
        _ -> #(False, instruction)
      }
    }
    Between(id, from, to) -> {
      case dict.get(instructions, from), dict.get(instructions, to) {
        Ok(At(_, #(x1, y1))), Ok(At(_, #(x2, y2))) -> {
          let x_diff = int.absolute_value(x2 - x1) / 2
          let y_diff = int.absolute_value(y2 - y1) / 2
          #(True, At(id, #(int.min(x1, x2) + x_diff, int.min(y1, y2) + y_diff)))
        }
        _, _ -> #(False, instruction)
      }
    }
    _ -> panic
  }
}

fn resolve_instructions(instructions: dict.Dict(String, Instruction)) {
  let #(changed, resolved) =
    dict.keys(instructions)
    |> list.fold(#(False, instructions), fn(acc, key) {
      let #(updated, instructions) = acc
      let assert Ok(#(changed, instruction)) =
        dict.get(instructions, key) |> result.map(resolve(_, instructions))
      #(updated || changed, dict.insert(instructions, key, instruction))
    })
  case changed {
    True -> resolve_instructions(resolved)
    False -> instructions
  }
}

pub fn main() -> Nil {
  let assert Ok(text) = simplifile.read("input/day7.txt")
  let instructions =
    string.split(text, "\n")
    |> list.map(parse)
    |> list.fold(dict.new(), fn(entries, instruction) {
      dict.insert(entries, instruction.id, instruction)
    })
  let instructions = resolve_instructions(instructions)
  case dict.get(instructions, "SHOVEL") {
    Ok(At(_, coords)) ->
      io.println(
        "Part 1: ("
        <> int.to_string(coords.0)
        <> ","
        <> int.to_string(coords.1)
        <> ")",
      )
    _ -> panic
  }
  // create dictionary of instructions keyed by co-ordinates
  let entries =
    list.map(dict.values(instructions), fn(ins) {
      case ins {
        At(id, coords) -> option.Some(#(coords, id))
        _ -> None
      }
    })
    |> echo
    |> option.values
  // |> dict.from_list
  // |> list.fold(dict.new(), fn(lookup, ins) { lookup.ins(ins.co) })

  Nil
}
