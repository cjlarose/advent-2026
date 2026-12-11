module Advent2026.Solve
  ( solverForProblem,
  )
where

import Advent.PuzzleAnswerPair (PuzzleAnswerPair (..))
import qualified Advent2026.Day01
import qualified Advent2026.Day02
import qualified Advent2026.Day03

solverForProblem :: Int -> Maybe (IO (Either String PuzzleAnswerPair))
solverForProblem 1 = Just Advent2026.Day01.solve
solverForProblem 2 = Just Advent2026.Day02.solve
solverForProblem 3 = Just Advent2026.Day03.solve
solverForProblem _ = Nothing
