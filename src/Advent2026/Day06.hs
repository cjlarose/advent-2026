module Advent2026.Day06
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

printResults :: Text -> PuzzleAnswerPair
printResults _ = PuzzleAnswerPair (Nothing, Nothing)

solve :: IO (Either String PuzzleAnswerPair)
solve = parse inputParser printResults <$> getProblemInputAsText 6
