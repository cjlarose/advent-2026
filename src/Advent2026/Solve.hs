module Advent2026.Solve
  ( solverForProblem,
  )
where

import Advent.PuzzleAnswerPair (PuzzleAnswerPair (..))
import qualified Advent2026.Day01
import qualified Advent2026.Day02
import qualified Advent2026.Day03
import qualified Advent2026.Day04
import qualified Advent2026.Day05
import qualified Advent2026.Day06
import qualified Advent2026.Day07

solverForProblem :: Int -> Maybe (IO (Either String PuzzleAnswerPair))
solverForProblem 1 = Just Advent2026.Day01.solve
solverForProblem 2 = Just Advent2026.Day02.solve
solverForProblem 3 = Just Advent2026.Day03.solve
solverForProblem 4 = Just Advent2026.Day04.solve
solverForProblem 5 = Just Advent2026.Day05.solve
solverForProblem 6 = Just Advent2026.Day06.solve
solverForProblem 7 = Just Advent2026.Day07.solve
solverForProblem _ = Nothing
