module Advent.Input
  ( getProblemInputAsText,
    inputsDirectory,
    withSuccessfulParse,
  )
where

import Advent.Parse (Parser)
import Advent.PuzzleAnswerPair (PuzzleAnswerPair)
import Data.Text (Text)
import qualified Data.Text.IO (readFile)
import System.Directory (XdgDirectory (XdgCache), getXdgDirectory)
import System.Environment (lookupEnv)
import System.FilePath ((<.>), (</>))
import Text.Megaparsec (parse)

-- | Where downloaded puzzle inputs live, shared by every checkout of the
-- repo: @$ADVENT_INPUTS_DIR@ if set, otherwise
-- @$XDG_CACHE_HOME/advent-of-code/2026@. Keep in sync with
-- bin/download_input.sh.
inputsDirectory :: IO FilePath
inputsDirectory = do
  override <- lookupEnv "ADVENT_INPUTS_DIR"
  case override of
    Just dir | not (null dir) -> pure dir
    _ -> getXdgDirectory XdgCache ("advent-of-code" </> "2026")

getProblemInputAsText :: Int -> IO Text
getProblemInputAsText problemNumber = do
  dir <- inputsDirectory
  Data.Text.IO.readFile (dir </> show problemNumber <.> "txt")

withSuccessfulParse :: Parser a -> (a -> PuzzleAnswerPair) -> Text -> Either String PuzzleAnswerPair
withSuccessfulParse p f x = either (Left . show) (Right . f) $ parse p "" x
