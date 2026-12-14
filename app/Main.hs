module Main where

import System.Environment (getArgs)
import System.IO (hPutStrLn, stderr)
import System.Exit (exitFailure)

import Advent2026.Solve (solverForProblem)
import Advent.PuzzleAnswerPair (PuzzleAnswerPair(..))

main :: IO ()
main = do
  args <- getArgs
  case args of
    [arg] -> do
      let n = read arg
      case solverForProblem n of
        Nothing -> hPutStrLn stderr ("Unknown problem " ++ show n) >> exitFailure
        Just solve -> do
          result <- solve
          case result of
            Left err -> hPutStrLn stderr err >> exitFailure
            Right (PuzzleAnswerPair (part1, part2)) -> do
              -- An unsolved part is reported on stderr, so stdout holds only answers
              printPart 1 part1
              printPart 2 part2
    _ -> hPutStrLn stderr "Usage: advent2026-exe problem-number" >> exitFailure

printPart :: Int -> Maybe String -> IO ()
printPart _ (Just answer) = putStrLn answer
printPart p Nothing = hPutStrLn stderr ("Part " ++ show p ++ " not solved yet")
