# Advent of Code 2026

Solutions to [Advent of Code 2026](https://adventofcode.com/2026).

## Development environment

Everything below runs inside the dev shell, which provides GHC, stack, haskell-language-server and curl:

```sh
nix develop
```

## Run a problem

To run the solution for Day 1, execute

```sh
stack run 1
```

## Run all tests

```sh
stack test
```

Tests are golden tests: each day that has both a downloaded input in `inputs/`
and a solver in `Advent2026.Solve` is run and compared against
`outputs/day_N/part_{1,2}.txt`. If a day's golden files don't exist yet, the
first test run creates them from the current answers, so run the tests once
the answers are accepted. To re-record after changing an answer, pass
`--accept`:

```sh
stack test --ta '-p "/Day 1/" --accept'
```

## Run tests for specific problem

```sh
stack test --ta '-p "/Day 1/"'
```

## Download problem input

Put your session cookie for `adventofcode.com` (the value of the `session` cookie, without the `session=` prefix) in `~/.config/advent-of-code/session-cookie`. Then execute

```sh
./bin/download_input.sh 1
```

to download the input for Day 1. To use a different cookie, set `ADVENT_SESSION_COOKIE` to its value, which takes precedence over the file. Inputs are gitignored, since puzzle inputs aren't meant to be redistributed.
