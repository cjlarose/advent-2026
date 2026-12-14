module Advent.PuzzleAnswerPair
  ( PuzzleAnswerPair (..),
  )
where

-- | The answers to a day's two parts. A part that isn't solved yet is
-- 'Nothing'; the golden tests report it as not solved rather than failed,
-- as long as it has no expected answer recorded.
newtype PuzzleAnswerPair = PuzzleAnswerPair (Maybe String, Maybe String)
