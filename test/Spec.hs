import Control.Exception (evaluate)
import qualified Data.ByteString as BS
import qualified Data.ByteString.Lazy as LBS
import System.FilePath ((</>), (<.>), takeBaseName, takeDirectory)
import Data.List (sort)
import Data.Maybe (mapMaybe)
import Data.Proxy (Proxy (..))
import Data.Tagged (Tagged (..))
import Data.Binary.Put (runPut, putCharUtf8, putStringUtf8)
import System.Directory (createDirectoryIfMissing, doesDirectoryExist, doesFileExist)
import Test.Tasty (defaultMain, TestTree, testGroup)
import Test.Tasty.Golden (findByExtension)
import Test.Tasty.Options (IsOption (..), OptionDescription (..), lookupOption, mkFlagCLParser, safeReadBool)
import Test.Tasty.Providers (IsTest (..), singleTest, testFailed, testPassed)
import Test.Tasty.Runners (Result (..))

import Advent2026.Solve (solverForProblem)
import Advent.Input (inputsDirectory)
import Advent.PuzzleAnswerPair (PuzzleAnswerPair(..))

answerToBS :: ((Maybe String, Maybe String) -> Maybe String) -> Either String PuzzleAnswerPair -> Answer
answerToBS _ (Left err) = Answer . runPut $ putStringUtf8 err >> putCharUtf8 '\n'
answerToBS f (Right (PuzzleAnswerPair answers)) =
  maybe NotSolved (\a -> Answer . runPut $ putStringUtf8 a >> putCharUtf8 '\n') (f answers)

main :: IO ()
main = defaultMain =<< goldenTests

-- | A part's answer, or NotSolved for a part that is still a stub.
data Answer = Answer LBS.ByteString | NotSolved

-- | Compares one part's answer against its golden file. This stands in for
-- tasty-golden's goldenVsString, which can only pass or fail, so it has no
-- way to report a part as not solved yet.
data AnswerTest = AnswerTest FilePath (IO Answer)

-- | --accept: re-record the golden files of parts whose answer changed.
newtype AcceptAnswers = AcceptAnswers Bool

instance IsOption AcceptAnswers where
  defaultValue = AcceptAnswers False
  parseValue = fmap AcceptAnswers . safeReadBool
  optionName = Tagged "accept"
  optionHelp = Tagged "Record the current answers as the expected ones"
  optionCLParser = mkFlagCLParser mempty (AcceptAnswers True)

instance IsTest AnswerTest where
  testOptions = Tagged [Option (Proxy :: Proxy AcceptAnswers)]
  run opts (AnswerTest goldenFile getAnswer) _ = do
    answer <- getAnswer
    expected <- readGolden
    case (answer, expected) of
      (NotSolved, Nothing) ->
        pure (testPassed "") {resultShortDescription = "NOT SOLVED YET"}
      (NotSolved, Just _) ->
        pure . testFailed $ "Not solved, but " ++ goldenFile ++ " has an expected answer"
      (Answer actual, Nothing) -> do
        writeGolden actual
        pure $ testPassed ("Recorded the answer in " ++ goldenFile)
      (Answer actual, Just golden)
        | actual == golden -> pure $ testPassed ""
        | accept -> do
            writeGolden actual
            pure $ testPassed ("Accepted the new answer in " ++ goldenFile)
        | otherwise ->
            pure . testFailed $
              "Expected (" ++ goldenFile ++ "):\n" ++ show golden ++ "\nGot:\n" ++ show actual
    where
      AcceptAnswers accept = lookupOption opts
      -- Read strictly, so the file is closed before it might be rewritten
      readGolden = do
        exists <- doesFileExist goldenFile
        if exists then Just . LBS.fromStrict <$> BS.readFile goldenFile else pure Nothing
      writeGolden bs = do
        createDirectoryIfMissing True (takeDirectory goldenFile)
        LBS.writeFile goldenFile bs

goldenTestForProblemPart :: Int -> IO (Either String PuzzleAnswerPair) -> Int -> TestTree
goldenTestForProblemPart n solver p = singleTest testName (AnswerTest outputFile action)
  where
    testName = "Part " ++ show p
    outputFile = "outputs" </> "day_" ++ show n </> "part_" ++ show p <.> "txt"
    -- Force the whole answer, so a part that throws (one still being
    -- written) fails here rather than partway through writing a file.
    action = do
      answer <- answerToBS (if p == 1 then fst else snd) <$> solver
      case answer of
        Answer bs -> Answer bs <$ evaluate (LBS.length bs)
        NotSolved -> pure NotSolved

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
