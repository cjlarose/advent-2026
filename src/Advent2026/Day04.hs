module Advent2026.Day04
  ( solve,
  )
where

import Advent.Input (getProblemInputAsText)
import Advent.Parse (Parser, parse)
import Advent.PuzzleAnswerPair (PuzzleAnswerPair (..))
import Advent.CommonParsers (linesOf)
import Data.Text (Text)
import Data.List (find)
import Data.Maybe (fromJust)
import Text.Megaparsec ((<|>), some)
import Text.Megaparsec.Char (char)

type Barcode = [Maybe BarcodeColor]
data BarcodeColor = Red | Orange | Yellow | Green | Blue | Violet deriving (Eq, Show)

inputParser :: Parser [Barcode]
inputParser = linesOf barcode
  where
    barcode :: Parser Barcode
    barcode = some barcodeColor
    barcodeColor :: Parser (Maybe BarcodeColor)
    barcodeColor = Just Red <$ char 'r' <|> Just Orange <$ char 'o' <|> Just Yellow <$ char 'y' <|> Just Green <$ char 'g' <|> Just Blue <$ char 'b' <|> Just Violet <$ char 'v' <|> Nothing <$ char '?'

type Program = [BarcodeColor]

allPrograms :: [Program]
allPrograms = programs [[]]
  where
    choices = [Red, Orange, Yellow, Green, Blue, Violet]
    programs :: [Program] -> [Program]
    programs xs = newPatterns ++ programs newPatterns
      where
        newPatterns = do
          prefix <- xs
          map (\y -> prefix ++ [y]) choices

matches :: Program -> Barcode -> Bool
matches program barcode = all (uncurry satisfy) $ zip (cycle program) barcode
  where
    satisfy :: BarcodeColor -> Maybe BarcodeColor -> Bool
    satisfy x (Just y) = x == y
    satisfy x Nothing = True

minimalMatchingProgram :: Barcode -> Program
minimalMatchingProgram barcode = fromJust $ find (\p -> p `matches` barcode) allPrograms

part1 :: [Barcode] -> String
part1 = show . sum . map (length . minimalMatchingProgram)

part2 :: [Barcode] -> String
part2 _ = error "Day 4, part 2 not solved yet"

printResults :: [Barcode] -> PuzzleAnswerPair
printResults input = PuzzleAnswerPair (part1 input, part2 input)

solve :: IO (Either String PuzzleAnswerPair)
solve = parse inputParser printResults <$> getProblemInputAsText 4
