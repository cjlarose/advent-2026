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

-- generate all solutions
-- pick a corner (4 total)
--   pick one of the edge pieces (there are two)
--
-- should always be 8 solutions
solutions :: [Edge] -> [Map (Int, Int) Int]
solutions edges = map (solve (0, 2)) seeds
  where
    graph = adjacencyList edges
    n = puzzleSideLength graph
    inBounds (i, j) = i >= 0 && i < n && j >= 0 && j < n
    seeds = do
      corner <- verticesWithDegree 2 graph
      next <- graph ! corner
      return $ Map.fromList [((0, 0), corner), ((0, 1), next)]
    solve :: (Int, Int) -> Map (Int, Int) Int -> Map (Int, Int) Int
    solve (i, j) placed = if (i, j) == (n - 1,  n - 1) then newPlaced else solve nextCoord newPlaced
      where
        adjacents = filter inBounds [(i - 1, j), (i, j - 1)]
        satisfiesDegreeConstraint v = if i == 0 then (if j == n - 1 then hasDegree 2 else hasDegree 3) else True
          where
            hasDegree k = length (graph ! v) == k
        (v:[]) = do
          candidate <- foldl1 intersect . map (\u -> graph ! (placed ! u)) $ adjacents
          guard $ satisfiesDegreeConstraint candidate
          guard $ candidate `notElem` (Map.elems placed)
          return candidate
        newPlaced = Map.insert (i, j) v placed
        nextCoord | j == n - 1 = (i + 1, 0)
                  | otherwise = (i, j + 1)

convertedToCartesian :: Map (Int, Int) Int -> Map (Int, Int) Int
convertedToCartesian solution = Map.fromList . map (\((i, j), v) -> ((j, n - 1 - i), v)) . Map.toList $ solution
  where
    n = floor . sqrt . fromIntegral . Map.size $ solution

translateCartesian :: Map (Int, Int) Int -> Map (Int, Int) Int
translateCartesian solution = translated
  where
    displacement (i, j) (i', j') = (i - i', j - j')
    locationOfVertex1:[] = Map.keys . Map.filter ((==) 1) $ solution
    (dx, dy) = displacement (47, 30) locationOfVertex1
    translate (x, y) = (x + dx, y + dy)
    translated = Map.fromList . map (\(c, v) -> (translate c, v)) . Map.toList $ solution

correctOrientation :: Map (Int, Int) Int -> Bool
correctOrientation solution = all (\(v, coord) -> lookup ! v == coord) expected
  where
    expected = [(1, (47, 30)), (2, (29, 59)), (3, (56, 35))]
    lookup = Map.fromList . map (\(coord, v) -> (v, coord)) . Map.toList $ solution

coordsOf2026 :: [Edge] -> (Int, Int)
coordsOf2026 edges = coord
  where
    correctlyOrientedSolution:[] = do
      solution <- solutions edges
      let converted = convertedToCartesian solution
      let translated = translateCartesian converted
      guard $ correctOrientation translated
      return translated
    (coord,_):[] = Map.toList . Map.filter ((==) 2026) $ correctlyOrientedSolution

showCoord (x, y) = show x ++ "," ++ show y

printResults :: [Edge] -> PuzzleAnswerPair
printResults xs = PuzzleAnswerPair (Just . show . centerVertex $ xs, Just . showCoord . coordsOf2026 $ xs)

solve :: IO (Either String PuzzleAnswerPair)
solve = parse inputParser printResults <$> getProblemInputAsText 6
