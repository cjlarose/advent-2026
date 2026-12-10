module Advent2026.Day02
  ( solve,
  )
where

import Advent.Input (getProblemInputAsText)
import Advent.Parse (Parser, parse)
import Advent.PuzzleAnswerPair (PuzzleAnswerPair (..))
import Data.Text (Text)
import Text.Megaparsec (takeRest)

inputParser :: Parser Text
inputParser = takeRest

part1 :: Text -> String
part1 _ = error "Day 2, part 1 not solved yet"

part2 :: Text -> String
part2 _ = error "Day 2, part 2 not solved yet"

printResults :: Text -> PuzzleAnswerPair
printResults input = PuzzleAnswerPair (part1 input, part2 input)

solve :: IO (Either String PuzzleAnswerPair)
solve = parse inputParser printResults <$> getProblemInputAsText 2
