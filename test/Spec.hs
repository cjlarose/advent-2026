import Control.Exception (evaluate)
import qualified Data.ByteString.Lazy as LBS
import System.FilePath ((</>), (<.>), takeBaseName)
import Data.List (sort)
import Data.Maybe (mapMaybe)
import Data.Binary.Put (runPut, putCharUtf8, putStringUtf8)
import System.Directory (doesDirectoryExist)
import Test.Tasty (defaultMain, TestTree, testGroup)
import Test.Tasty.Golden (goldenVsString, findByExtension)

import Advent2026.Solve (solverForProblem)
import Advent.Input (inputsDirectory)
import Advent.PuzzleAnswerPair (PuzzleAnswerPair(..))

resultToBS :: ((String, String) -> String) -> Either String PuzzleAnswerPair -> LBS.ByteString
resultToBS _ (Left err) = runPut $ putStringUtf8 err >> putCharUtf8 '\n'
resultToBS f (Right (PuzzleAnswerPair answers)) = runPut $ (putStringUtf8 . f $ answers) >> putCharUtf8 '\n'

main :: IO ()
main = defaultMain =<< goldenTests

goldenTestForProblemPart :: Int -> IO (Either String PuzzleAnswerPair) -> Int -> TestTree
goldenTestForProblemPart n solver p = goldenVsString testName outputFile action
  where
    testName = "Part " ++ show p
    outputFile = "outputs" </> "day_" ++ show n </> "part_" ++ show p <.> "txt"
    -- Force the whole answer before tasty-golden sees it. A missing golden
    -- file is written lazily, so a part that throws (an unsolved stub)
    -- would otherwise leave an empty golden file behind.
    action = do
      bs <- resultToBS (if p == 1 then fst else snd) <$> solver
      _ <- evaluate (LBS.length bs)
      pure bs

goldenTestForProblem :: Int -> IO (Either String PuzzleAnswerPair) -> TestTree
goldenTestForProblem n solver = testGroup groupName tests
  where
    groupName = "Day " ++ show n
    tests = map (goldenTestForProblemPart n solver) [1, 2]

-- Only days with both a downloaded input and a solver are tested. A missing
-- golden file is created on the first run, so a day without a solver must not
-- get a test, or its error message would be recorded as the expected answer.
goldenTests :: IO TestTree
goldenTests = do
  dir <- inputsDirectory
  hasInputs <- doesDirectoryExist dir
  inputFiles <- if hasInputs then findByExtension [".txt"] dir else pure []
  let problemNumbers = sort . map (read . takeBaseName) $ inputFiles
      solvers = mapMaybe (\n -> (,) n <$> solverForProblem n) problemNumbers
  return . testGroup "Golden Tests" $ map (uncurry goldenTestForProblem) solvers
