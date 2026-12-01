//// Test entry point, used from the repo root:
////   gleam test          today's examples (test/dayXX_test.gleam), then today's solution
////   gleam test -- 7     the same for day 7
////   gleam test -- all   every test, no solutions

import aoc
import argv
import gleam/io
import gleeunit
import simplifile

pub fn main() -> Nil {
  case argv.load().arguments {
    ["all"] -> gleeunit.main()
    arguments ->
      case aoc.pick_day(arguments) {
        Error(message) -> {
          io.println(message)
          halt(1)
        }
        Ok(day) -> test_and_run(day)
      }
  }
}

fn test_and_run(day: String) -> Nil {
  let module = "day" <> day <> "_test"
  let passed = case simplifile.is_file("test/" <> module <> ".gleam") {
    Ok(True) -> run_tests(module)
    _ -> {
      io.println("No tests for day " <> day <> " (test/" <> module <> ".gleam)")
      True
    }
  }
  io.println("")
  aoc.run(day)
  case passed {
    True -> halt(0)
    False -> halt(1)
  }
}

/// Runs one test module with EUnit, reporting like `gleeunit.main` does.
fn run_tests(module: String) -> Bool {
  let options = [
    Verbose,
    NoTty,
    Report(#(GleeunitProgress, [Colored(True)])),
    ScaleTimeouts(10),
  ]
  case run_eunit([binary_to_atom(module, Utf8)], options) {
    Ok(_) -> True
    Error(_) -> False
  }
}

// The same EUnit call and options that gleeunit uses internally; gleeunit has
// no public way to run a single module.

type Atom

type Encoding {
  Utf8
}

type ReportModuleName {
  GleeunitProgress
}

type GleeunitProgressOption {
  Colored(Bool)
}

type EunitOption {
  Verbose
  NoTty
  Report(#(ReportModuleName, List(GleeunitProgressOption)))
  ScaleTimeouts(Int)
}

@external(erlang, "erlang", "binary_to_atom")
fn binary_to_atom(name: String, encoding: Encoding) -> Atom

@external(erlang, "gleeunit_ffi", "run_eunit")
fn run_eunit(modules: List(Atom), options: List(EunitOption)) -> Result(Nil, a)

@external(erlang, "erlang", "halt")
fn halt(code: Int) -> Nil
