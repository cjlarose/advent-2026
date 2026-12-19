module Advent2026.Day07
  ( solve,
  )
where

import Advent.Input (getProblemInputAsText)
import Advent.Parse (Parser, parse)
import Advent.PuzzleAnswerPair (PuzzleAnswerPair (..))
import Advent.CommonParsers (linesOf, symbol, integerWithOptionalLeadingSign)
import Data.Text (pack)
import Data.Map (Map, (!))
import qualified Data.Map as Map
import Text.Megaparsec (some, (<|>), eof)
import Text.Megaparsec.Char (char, upperChar)

type Location = String
type Coord = (Int, Int)
data LocationDescription = Absolute Coord | Relative Coord Location | Between Location Location deriving (Show)
type Instructions = Map Location LocationDescription

inputParser :: Parser Instructions
inputParser = Map.fromList <$> linesOf locationDescription <* eof
  where
    locationName :: Parser Location
    locationName = some upperChar
    coord :: Parser Coord
    coord = (\a b -> (a, b)) <$> integerWithOptionalLeadingSign <* char ',' <*> integerWithOptionalLeadingSign
    absolute = Absolute <$> ((symbol . pack $ "at") *> coord)
    relative = Relative <$> coord <* (symbol . pack $ " from") <*> locationName
    between = Between <$> ((symbol . pack $ "between") *> locationName) <* (symbol . pack $ " and") <*> locationName
    locationDescription = (\k v -> (k, v)) <$> locationName <* (symbol . pack $ " is ") <*> (absolute <|> relative <|> between)

absoluteCoord :: Instructions -> Location -> Coord
absoluteCoord instructions location = go (instructions ! location)
  where
    go (Absolute coord) = coord
    go (Relative (dx, dy) loc) = (x + dx, y + dy)
      where
        (x, y) = go (instructions ! loc) 
    go (Between a b) = ((x1 + x2) `div` 2, (y1 + y2) `div` 2)
      where
        (x1, y1) = go (instructions ! a)
        (x2, y2) = go (instructions ! b)

shovelLocation :: Instructions -> Coord
shovelLocation instructions = absoluteCoord instructions "SHOVEL"

showCoord :: Coord -> String
showCoord (x, y) = show x ++ "," ++ show y

printResults :: Instructions -> PuzzleAnswerPair
printResults instructions = PuzzleAnswerPair (Just . showCoord . shovelLocation $ instructions, Nothing)

solve :: IO (Either String PuzzleAnswerPair)
solve = parse inputParser printResults <$> getProblemInputAsText 7
