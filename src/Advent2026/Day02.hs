module Advent2026.Day02
  ( solve,
  )
where

import Advent.Input (getProblemInputAsText)
import Advent.Parse (Parser, parse)
import Advent.PuzzleAnswerPair (PuzzleAnswerPair (..))
import Data.Text (Text)
import Data.List (sort, group, maximumBy)
import Data.Map (Map)
import Data.Ord (compare)
import qualified Data.Map as Map
import Text.Megaparsec (some, (<|>))
import Text.Megaparsec.Char (char, newline)

data Waypoint = Red | Orange | Yellow | Green | Blue | Violet deriving (Show, Enum, Eq, Ord)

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

distanceBetween :: Waypoint -> Waypoint -> Int
distanceBetween x y = if x == y
                      then 6
                      else (fromEnum y + 6 - fromEnum x) `mod` 6

robotDisplacement :: [Waypoint] -> Int
robotDisplacement program = snd $ foldl' advance (Red, 0) program
  where
    advance :: (Waypoint, Int) -> Waypoint -> (Waypoint, Int)
    advance (current, dx) next = (next, dx + distanceBetween current next)

part1 :: [Waypoint] -> String
part1 = show . robotDisplacement

part2 :: [Waypoint] -> String
part2 = show . robotDisplacement . reorderProgram
  where
    options = Map.fromList . map (\ys@(y:_) -> (y, length ys)) . group . sort
    bestProgramFrom current counts = if Map.null counts
                                     then []
                                     else x : bestProgramFrom x newCounts
      where
        stripZeros = Map.filter (> 0)
        zeros = all (== 0) . Map.elems
        bestChoice a b = compare (distanceBetween current a) (distanceBetween current b)
        x = maximumBy bestChoice . Map.keys $ counts
        newCounts = stripZeros $ Map.adjust (\v -> v - 1) x counts
    reorderProgram xs = bestProgramFrom Red . options $ xs

printResults :: [Waypoint] -> PuzzleAnswerPair
printResults input = PuzzleAnswerPair (Just (part1 input), Just (part2 input))

solve :: IO (Either String PuzzleAnswerPair)
solve = parse inputParser printResults <$> getProblemInputAsText 2
