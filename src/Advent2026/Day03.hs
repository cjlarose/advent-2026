module Advent2026.Day03
  ( solve,
  )
where

import Advent.Input (getProblemInputAsText)
import Advent.Parse (Parser, parse)
import Advent.PuzzleAnswerPair (PuzzleAnswerPair (..))
import Advent.CommonParsers (linesOf)
import Data.Text (Text)
import qualified Data.Set as Set
import Data.Set (Set)
import Text.Megaparsec ((<|>), some)
import Text.Megaparsec.Char (char)

type Coord = (Int, Int)
data Forest = Forest
  { n :: Int
  , m :: Int
  , trees :: Set Coord
  } deriving (Show)

type Grid = [[GridSquare]]
data GridSquare = Dirt | Tree

isTree :: GridSquare -> Bool
isTree Dirt = False
isTree Tree = True

inputParser :: Parser Forest
inputParser = fromRows <$> linesOf row
  where
    square = Dirt <$ char '.' <|> Tree <$ char '#'
    row = some square
    fromRows :: Grid -> Forest
    fromRows rows@(r1:_) = Forest n m coords
      where
        n = length rows
        m = length r1
        fromRow :: (Int, [GridSquare]) -> [(Int, Int)]
        fromRow (i, squares) = map (\(j, _) -> (i, j)) . filter (\(j, p) -> isTree p) . zip [0..] $ squares
        indexedRows :: [(Int, [GridSquare])]
        indexedRows = zip [0..] rows
        coords = Set.fromList $ indexedRows >>= fromRow

squaresOf :: Forest -> [(Coord, Coord, Coord, Coord)]
squaresOf forest = do
  let ts = trees forest
  (i0, j0) <- Set.toList ts
  (_, j1) <- Set.toList . Set.filter (\(i', j') -> i' == i0 && j' > j0) $ ts
  let i1 = i0 + j1 - j0
  _ <- if (i1, j0) `Set.member` ts then [i1] else []
  _ <- if (i1, j1) `Set.member` ts then [j1] else []
  return ((i0, j0), (i0, j1), (i1, j0), (i1, j1))

part1 :: Forest -> String
part1 x = show . length . squaresOf $ x

part2 :: Forest -> String
part2 _ = error "Day 3, part 2 not solved yet"

printResults :: Forest -> PuzzleAnswerPair
printResults input = PuzzleAnswerPair (part1 input, part2 input)

solve :: IO (Either String PuzzleAnswerPair)
solve = parse inputParser printResults <$> getProblemInputAsText 3
