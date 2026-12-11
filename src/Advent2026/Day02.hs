module Advent2026.Day02
  ( solve,
  )
where

import Advent.Input (getProblemInputAsText)
import Advent.Parse (Parser, parse)
import Advent.PuzzleAnswerPair (PuzzleAnswerPair (..))
import Data.Text (Text)
import Text.Megaparsec (some, (<|>))
import Text.Megaparsec.Char (char, newline)

data Waypoint = Red | Orange | Yellow | Green | Blue | Violet deriving (Show, Enum, Eq)

inputParser :: Parser [Waypoint]
inputParser = some waypoint <* newline
  where
    red = Red <$ char 'r'
    orange = Orange <$ char 'o'
    yellow = Yellow <$ char 'y'
    green = Green <$ char 'g'
    blue = Blue <$ char 'b'
    violet = Violet <$ char 'v'
    waypoint = red <|> orange <|> yellow <|> green <|> blue <|> violet


part1 :: [Waypoint] -> String
part1 ws = show displacement
  where
    advance :: (Waypoint, Int) -> Waypoint -> (Waypoint, Int)
    advance (current, dx) next = (next, dx + distanceBetween current next)
      where
        distanceBetween x y = if x == y
                              then 6
                              else (fromEnum y + 6 - fromEnum x) `mod` 6

    displacement :: Int
    (_, displacement) = foldl' advance (Red, 0) ws

part2 :: [Waypoint] -> String
part2 _ = error "Day 2, part 2 not solved yet"

printResults :: [Waypoint] -> PuzzleAnswerPair
printResults input = PuzzleAnswerPair (part1 input, part2 input)

solve :: IO (Either String PuzzleAnswerPair)
solve = parse inputParser printResults <$> getProblemInputAsText 2
