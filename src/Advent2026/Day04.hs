module Advent2026.Day04
  ( solve,
  )
where

import Advent.Input (getProblemInputAsText)
import Advent.Parse (Parser, parse)
import Advent.PuzzleAnswerPair (PuzzleAnswerPair (..))
import Advent.CommonParsers (linesOf)
import Data.Text (Text)
import Data.List (transpose, nub)
import Data.Maybe (catMaybes)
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

splits :: Int -> [a] -> [[a]]
splits n xs = [start] ++ (if length rest <= n then [rest] else splits n rest)
  where
    (start, rest) = splitAt n xs

minimalProgramLength :: Barcode -> Int
minimalProgramLength barcode = tryLen 1
  where
    satisfiable :: Int -> Bool
    satisfiable n = all (null . drop 1 . nub . catMaybes) . transpose . splits n $ barcode

    tryLen :: Int -> Int
    tryLen len = if satisfiable len then len else tryLen (len + 1)

part1 :: [Barcode] -> String
part1 = show . sum . map minimalProgramLength

part2 :: [Barcode] -> String
part2 = show . minimalProgramLength . concat

printResults :: [Barcode] -> PuzzleAnswerPair
printResults input = PuzzleAnswerPair (Just (part1 input), Just (part2 input))

solve :: IO (Either String PuzzleAnswerPair)
solve = parse inputParser printResults <$> getProblemInputAsText 4
