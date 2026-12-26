import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string
import simplifile

type Point =
  #(Int, Int)

type Equation {
  Equation(coefficients: dict.Dict(String, Int), coords: Point)
}

fn parse_point(in: String) -> Point {
  let assert [x, y] =
    string.split(in, ",")
    |> list.map(int.parse)
    |> result.values
  #(x, y)
}

fn gcd(a: Int, b: Int) -> Int {
  let abs_a = int.absolute_value(a)
  let abs_b = int.absolute_value(b)
  case abs_b {
    0 -> abs_a
    _ -> gcd(abs_b, abs_a % abs_b)
  }
}

fn gcd_all(items: List(Int)) -> Int {
  case items {
    [head, ..tail] -> {
      list.fold(tail, head, gcd)
    }
    [] -> panic
  }
}

fn parse(line: String) -> Equation {
  case string.split(line, " ") {
    [id, "is", "at", point] -> {
      Equation(dict.from_list([#(id, 1)]), parse_point(point))
    }
    [id, "is", point, "from", target] -> {
      Equation(dict.from_list([#(id, 1), #(target, -1)]), parse_point(point))
    }
    [id, "is", "between", from, "and", to] -> {
      Equation(dict.from_list([#(id, 2), #(from, -1), #(to, -1)]), #(0, 0))
    }
    _ -> panic
  }
}

fn simplify(equation: Equation) {
  // remove cancelled items
  let coeffs = dict.filter(equation.coefficients, fn(_, value) { value != 0 })
  let values = dict.values(coeffs)
  let divisor =
    list.append(values, [equation.coords.0, equation.coords.1]) |> gcd_all
  let updated_coeffs =
    dict.to_list(coeffs)
    |> list.map(fn(kv) {
      let #(id, value) = kv
      #(id, value / divisor)
    })
    |> dict.from_list
  Equation(updated_coeffs, #(
    equation.coords.0 / divisor,
    equation.coords.1 / divisor,
  ))
}

fn combine(a: Equation, b: Equation) -> Equation {
  Equation(
    dict.combine(a.coefficients, b.coefficients, fn(v1, v2) { v2 + v1 }),
    #(b.coords.0 + a.coords.0, b.coords.1 + a.coords.1),
  )
}

fn scale(equation: Equation, scale: Int) -> Equation {
  Equation(
    dict.to_list(equation.coefficients)
      |> list.map(fn(kv) {
        let #(key, value) = kv
        #(key, value * scale)
      })
      |> dict.from_list,
    #(equation.coords.0 * scale, equation.coords.1 * scale),
  )
}

fn eliminate(v: String, a: Equation, b: Equation) -> Equation {
  case dict.get(a.coefficients, v), dict.get(b.coefficients, v) {
    Ok(n), Ok(m) if n < 0 && m > 0 || n > 0 && m < 0 -> {
      combine(scale(b, int.absolute_value(n)), scale(a, int.absolute_value(m)))
      |> simplify
    }
    Ok(n), Ok(m) if n > 0 && m > 0 || n < 0 && m < 0 -> {
      combine(scale(b, n), scale(a, -1 * m)) |> simplify
    }
    _, _ -> b
  }
}

fn solve(
  target: String,
  equations: List(Equation),
  resolved: dict.Dict(String, Point),
) -> Option(Point) {
  case dict.get(resolved, target) {
    Ok(point) -> Some(point)
    _ -> {
      case equations {
        [equation, ..rest] -> {
          case dict.size(equation.coefficients) {
            0 -> solve(target, rest, resolved)
            1 -> {
              let assert Ok(#(key, multiplier)) =
                dict.to_list(equation.coefficients) |> list.first
              let result = #(
                equation.coords.0 / multiplier,
                equation.coords.1 / multiplier,
              )
              // eliminate this variable from all the other equations
              let updated = list.map(rest, eliminate(key, equation, _))
              solve(target, updated, dict.insert(resolved, key, result))
            }
            _ -> {
              let assert Ok(#(key, _)) =
                dict.to_list(equation.coefficients) |> list.first
              // eliminate first variable from all the other equations
              let updated = list.map(rest, eliminate(key, equation, _))
              solve(target, list.append(updated, [equation]), resolved)
            }
          }
        }
        [] -> option.None
      }
    }
  }
}

fn format_coords(coords: Point) {
  "(" <> int.to_string(coords.0) <> "," <> int.to_string(coords.1) <> ")"
}

pub fn main() -> Nil {
  let assert Ok(text) = simplifile.read("input/day7.txt")
  let equations =
    string.split(text, "\n")
    |> list.map(parse)
  let resolved = solve("SHOVEL", equations, dict.new())
  case resolved {
    Some(coords) -> io.println("Part 1: " <> format_coords(coords))
    _ -> panic
  }
  let resolved = solve("X", equations, dict.new())
  case resolved {
    Some(coords) -> io.println("Part 2: " <> format_coords(coords))
    _ -> panic
  }
}
