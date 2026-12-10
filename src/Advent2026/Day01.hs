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

part1 :: [Int] -> String
part1 ids = show $ a * b * c
  where
    counts :: [(Int, Int)]
    counts = reverse . sort . map (\xs -> (length xs, head xs)) . group . sort $ ids

    (_, a) : (_, b) : (_, c) : _ = counts

part2 :: [Int] -> String
part2 _ = error "Day 1, part 2 not solved yet"

printResults :: [Int] -> PuzzleAnswerPair
printResults input = PuzzleAnswerPair (part1 input, part2 input)

solve :: IO (Either String PuzzleAnswerPair)
solve = parse inputParser printResults <$> getProblemInputAsText 1
