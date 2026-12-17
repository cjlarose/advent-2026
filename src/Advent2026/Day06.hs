module Advent2026.Day06
  ( solve,
  )
where

import Advent.Input (getProblemInputAsText)
import Advent.Parse (Parser, parse)
import Advent.PuzzleAnswerPair (PuzzleAnswerPair (..))
import Advent.CommonParsers (linesOf, natural)
import Data.Text (Text)
import qualified Data.Set as Set
import Data.Set (Set)
import qualified Data.Map as Map
import Data.Map (Map, (!))
import Data.List (intersect, (\\))
import Control.Monad (guard)
import Text.Megaparsec (sepBy1)
import Text.Megaparsec.Char (char)

type Edge = (Int, Int)

inputParser :: Parser [Edge]
inputParser = concat <$> linesOf edgeList
  where
    collectEdges :: Int -> [Int] -> [(Int, Int)]
    collectEdges x ys = map (\y -> (x,  y)) ys

    vertexList :: Parser [Int]
    vertexList = sepBy1 (fromIntegral <$> natural) (char ',')

    edgeList :: Parser [(Int, Int)]
    edgeList = collectEdges <$> (fromIntegral <$> natural <* char '-') <*> vertexList

puzzleSideLength :: AdjacencyList -> Int
puzzleSideLength = floor . sqrt . fromIntegral . Map.size

type AdjacencyList = Map Int [Int]

adjacencyList :: [Edge] -> AdjacencyList
adjacencyList = foldl' (\acc (u, v) -> Map.insertWith (++) v [u] . Map.insertWith (++) u [v] $ acc) Map.empty 

verticesWithDegree :: Int -> AdjacencyList -> [Int]
verticesWithDegree n = Map.keys . Map.filter (\edges -> length edges == n)

centerVertex :: [Edge] -> Int
centerVertex edges = go 0 Map.empty 0
  where
    graph = adjacencyList edges
    n = puzzleSideLength graph
    go :: Int -> Map (Int, Int) Int -> Int -> Int
    go 0 _ _ = go 1 (Map.singleton (0, 0) v) v
      where
        (v:_) = verticesWithDegree 2 graph
    go i solved prev = if i == n `div` 2 then corner else go (i + 1) newSolved corner
      where
        placed = Map.elems solved
        (u:v:[]) = filter (\v -> v `notElem` placed) $ graph ! prev
        (corner:[]) = do
          x <- graph ! u
          guard $ x `elem` (graph ! v)
          guard $ x `notElem` placed
          guard $ x /= prev
          return x
        newSolved = Map.insert (i, i) corner . Map.insert (i - 1, i) u . Map.insert (i, i -1) v $ solved

printResults :: [Edge] -> PuzzleAnswerPair
printResults xs = PuzzleAnswerPair (Just . show . centerVertex $ xs, Nothing)

solve :: IO (Either String PuzzleAnswerPair)
solve = parse inputParser printResults <$> getProblemInputAsText 6
