module Advent2026.Day01
  ( solve,
  )
where

import Advent.Input (getProblemInputAsText)
import Advent.Parse (Parser, parse)
import Advent.PuzzleAnswerPair (PuzzleAnswerPair (..))
import Advent.CommonParsers (linesOf, natural)
import Data.Text (Text)
import Data.List (group, sort)

inputParser :: Parser [Int]
inputParser = linesOf $ fromIntegral <$> natural

printResults :: [Int] -> PuzzleAnswerPair
printResults ids = PuzzleAnswerPair (Just part1, Just part2)
  where
    counts :: [(Int, Int)]
    counts = sort . map (\(xs@(x:_)) -> (length xs, x)) . group . sort $ ids

    (_, a) : (_, b) : (_, c) : _ = reverse counts
    part1 = show $ a * b * c

    (_, x) : (_, y) : (_, z) : _ = counts
    part2 = show $ x * y * z

solve :: IO (Either String PuzzleAnswerPair)
solve = parse inputParser printResults <$> getProblemInputAsText 1
