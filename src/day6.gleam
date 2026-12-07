import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/set
import gleam/string
import simplifile

type Point =
  #(Int, Int)

pub type Bulb {
  Bulb(id: Int, neighbours: List(Int), coords: option.Option(Point))
}

fn parse(input: String) -> Bulb {
  case string.split(input, "-") {
    [in, connections] -> {
      let assert Ok(key) = int.parse(in)
      let conns =
        string.split(connections, ",") |> list.map(int.parse) |> result.values
      Bulb(key, conns, None)
    }
    _ -> panic
  }
}

fn parse_file_input(input: String) -> dict.Dict(Int, Bulb) {
  string.split(input, "\n")
  |> list.map(parse)
  |> list.fold(dict.new(), fn(lookup: dict.Dict(Int, Bulb), bulb: Bulb) {
    list.fold(bulb.neighbours, lookup, fn(lookup, neighbour) {
      dict.upsert(lookup, neighbour, fn(current: Option(Bulb)) {
        case current {
          Some(Bulb(id, conns, _)) ->
            Bulb(id, list.append(conns, [bulb.id]) |> list.unique, None)
          None -> Bulb(neighbour, [bulb.id], None)
        }
      })
      |> dict.upsert(bulb.id, fn(current: Option(Bulb)) {
        case current {
          Some(Bulb(id, conns, _)) ->
            Bulb(id, list.append(conns, [neighbour]) |> list.unique, None)
          None -> Bulb(bulb.id, [neighbour], None)
        }
      })
    })
  })
}

fn walk_to_middle(
  entries: dict.Dict(Int, Bulb),
  to_visit: set.Set(Int),
  visited: set.Set(Int),
) -> Int {
  let next =
    set.fold(to_visit, set.new(), fn(next_visit, entry) {
      case dict.get(entries, entry) {
        Ok(Bulb(_, neighbours, _)) ->
          list.fold(neighbours, next_visit, fn(acc, neighbour) {
            case set.contains(visited, neighbour) {
              False -> set.insert(acc, neighbour)
              True -> acc
            }
          })
        _ -> panic
      }
    })
  case set.to_list(next) {
    [] -> panic
    [n] -> n
    _ -> walk_to_middle(entries, next, set.union(to_visit, visited))
  }
}

fn assign_bulb_coordinates(
  entries: dict.Dict(Int, Bulb),
  id: Int,
  coords: Point,
) {
  dict.upsert(entries, id, fn(current) {
    case current {
      Some(Bulb(key, neighbours, _)) -> Bulb(key, neighbours, Some(coords))
      _ -> panic
    }
  })
}

fn get_placed_neighbours(
  entries: dict.Dict(Int, Bulb),
  bulb: Bulb,
) -> List(Bulb) {
  list.map(bulb.neighbours, dict.get(entries, _))
  |> result.values
  |> list.filter(fn(bulb) { option.is_some(bulb.coords) })
}

fn place_edges(entries: dict.Dict(Int, Bulb)) {
  // filter for edges and corners - ones with 3 or lesss neighbours and 1 placed
  let candidates =
    list.filter(dict.values(entries), fn(bulb: Bulb) {
      option.is_none(bulb.coords) && list.length(bulb.neighbours) <= 3
    })
    |> list.filter(fn(bulb) {
      get_placed_neighbours(entries, bulb) |> list.length == 1
    })
  case candidates {
    [] -> entries
    candidates -> {
      let reached_corners = case candidates {
        [candidate, ..] -> list.length(candidate.neighbours) == 2
        _ -> False
      }
      let entries =
        list.fold(candidates, entries, fn(entries, candidate) {
          case
            list.find_map(candidate.neighbours, fn(x) {
              case dict.get(entries, x) {
                Ok(Bulb(_, _, Some(#(x, 0)))) -> {
                  Ok(Bulb(candidate.id, candidate.neighbours, Some(#(x + 1, 0))))
                }
                Ok(Bulb(_, _, Some(#(0, y)))) -> {
                  Ok(Bulb(candidate.id, candidate.neighbours, Some(#(0, y + 1))))
                }
                _ -> Error("Miss")
              }
            })
          {
            Ok(bulb) -> dict.insert(entries, bulb.id, bulb)
            _ -> entries
          }
        })
      case reached_corners {
        True -> entries
        False -> place_edges(entries)
      }
    }
  }
}

fn place_bulbs_with_two_placed_neighbours(entries: dict.Dict(Int, Bulb)) {
  let unplaced =
    list.filter(dict.values(entries), fn(bulb: Bulb) {
      option.is_none(bulb.coords)
    })
  case unplaced {
    [] -> entries
    unplaced -> {
      let candidates_with_placed_neighbours =
        list.map(unplaced, fn(candidate) {
          let placed_neighbours = get_placed_neighbours(entries, candidate)
          #(candidate, placed_neighbours)
        })
      let updated =
        list.fold(candidates_with_placed_neighbours, entries, fn(entries, c) {
          let #(candidate, neighbours) = c
          case neighbours {
            [Bulb(_, _, Some(#(x1, y1))), Bulb(_, _, Some(#(x2, y2)))] -> {
              dict.insert(
                entries,
                candidate.id,
                Bulb(
                  candidate.id,
                  candidate.neighbours,
                  Some(#(int.max(x1, x2), int.max(y1, y2))),
                ),
              )
            }
            _ -> entries
          }
        })
      place_bulbs_with_two_placed_neighbours(updated)
    }
  }
}

pub fn main() -> Nil {
  let assert Ok(text) = simplifile.read("input/day6.txt")
  let entries = parse_file_input(text)
  let corners =
    dict.filter(entries, fn(_, bulb) { list.length(bulb.neighbours) == 2 })
    |> dict.keys
    |> set.from_list
  let middle = walk_to_middle(entries, corners, set.new())
  io.println("Part 1 " <> int.to_string(middle))

  let assert Ok(first_corner) =
    set.to_list(corners)
    |> list.first
    |> result.map(dict.get(entries, _))
    |> result.flatten

  let updated = case first_corner {
    Bulb(id, [a, b], _) ->
      assign_bulb_coordinates(entries, id, #(0, 0))
      |> assign_bulb_coordinates(a, #(1, 0))
      |> assign_bulb_coordinates(b, #(0, 1))
    _ -> panic
  }
  // place all the near side edges
  let updated = place_edges(updated)
  let updated = place_bulbs_with_two_placed_neighbours(updated)
  let assert Ok(one) = dict.get(updated, 1)
  let assert Ok(two) = dict.get(updated, 2)
  let assert Ok(three) = dict.get(updated, 3)
  let assert Ok(part2) = dict.get(updated, 2026)
  echo part2
  // 47,30, 29,59, 56,35
  Nil
}
/// (36,27) -> (47,30) -> x'=y+20, y'=66-x
/// (7,9) -> (29,59) -> x'=y+20, y'=66-x
/// (31,36) -> (56,35) -> x'=y+20, y'=66-x
/// 
/// => (28,26) -> 46, 38
