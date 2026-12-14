module Advent2026.Day05
  ( solve,
  )
where

import Advent.Input (getProblemInputAsText)
import Advent.Parse (Parser, parse)
import Advent.PuzzleAnswerPair (PuzzleAnswerPair (..))
import Advent.CommonParsers (token, natural, symbol)
import Data.Text (pack)
import Data.Set (Set)
import qualified Data.Set as Set
import Numeric (showOct)
import Text.Megaparsec (some, (<|>), try)
import Text.Megaparsec.Char (char)

data CalculatorOperation = Append Int | Multiply Int | Divide Int | Replace Int Int | Octal | Bksp | Noop deriving (Show)

inputParser :: Parser [CalculatorOperation]
inputParser = some . token . bracketed $ op
  where
    bracketed p = char '[' *> p <* char ']'
    append = Append . fromIntegral <$> natural
    multiply = Multiply . fromIntegral <$> (char '*' *> natural)
    divide = Divide . fromIntegral <$> (char '/' *> natural)
    arrow = symbol . pack $ "->"
    replace = Replace <$> (fromIntegral <$> natural) <* arrow <*> (fromIntegral <$> natural)
    octal = Octal <$ (symbol . pack $ "oct")
    bksp = Bksp <$ (symbol . pack $ "bksp")
    op = multiply <|> divide <|> (try replace <|> append) <|> octal <|> bksp

applyOp :: Int -> CalculatorOperation -> Int
applyOp x (Append y) = if x == 0 then y else x * 10 + y
applyOp x (Multiply y) = x * y
applyOp x (Divide y) = x `div` y
applyOp x (Replace y z) = read . concatMap (\c -> if [c] == show y then show z else [c]) . show $ x
applyOp x Octal = read . showOct x $ ""
applyOp x Bksp = x `div` 10
applyOp x Noop = x

applyOpWithClamp :: Int -> CalculatorOperation -> Int
applyOpWithClamp x op = if length (show result) > 4 then x else result
  where
    result = applyOp x op

reachableIn3 :: [CalculatorOperation] -> Set Int
reachableIn3 ops = Set.fromList reachableValues
  where
    step1 x = map (applyOp x) ops
    reachableValues = [0] >>= step1 >>= step1 >>= step1

reachable :: [CalculatorOperation] -> Set Int
reachable ops = go (iterate step $ Set.singleton 0)
  where
    go (x : y : xs) = if x == y then x else go (y : xs)
    step1 x = map (applyOpWithClamp x) ops
    step :: Set Int -> Set Int
    step vals = Set.fromList $ Set.toList vals >>= step1

part1 :: [CalculatorOperation] -> String
part1 ops = show . sum . Set.toList . reachableIn3 $ ops

part2 :: [CalculatorOperation] -> String
part2 ops = show . sum . Set.toList . reachable $ ops

printResults :: [CalculatorOperation] -> PuzzleAnswerPair
printResults input = PuzzleAnswerPair (Just (part1 input), Just (part2 input))

solve :: IO (Either String PuzzleAnswerPair)
solve = parse inputParser printResults <$> getProblemInputAsText 5
