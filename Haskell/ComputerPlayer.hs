module ComputerPlayer where

import Board
import System.Random -- For random slot selection

-- Get a random valid slot for the computer player
getRandomSlot :: Board -> Int -> IO Int
getRandomSlot bd _ = do
  let openSlots = [i | i <- [0..numSlot bd - 1], isSlotOpen bd i]
  if null openSlots
    then error "No open slots available"
    else do
      randomIndex <- randomRIO (0, length openSlots - 1)
      return (openSlots !! randomIndex)

-- Get a smart slot for the computer player (basic strategy)
getSmartSlot :: Board -> Int -> IO Int
getSmartSlot bd player = do
  let opponent = if player == mkPlayer then mkOpponent else mkPlayer
  
  -- First, try to win
  case findWinningMove bd player of
    Just slot -> return slot
    Nothing -> 
      -- Then, try to block opponent from winning
      case findWinningMove bd opponent of
        Just slot -> return slot
        Nothing -> 
          -- Otherwise, make a random move
          getRandomSlot bd player

-- Find a winning move for the given player
findWinningMove :: Board -> Int -> Maybe Int
findWinningMove bd player = 
  let openSlots = [i | i <- [0..numSlot bd - 1], isSlotOpen bd i]
  in findWinningMove' bd player openSlots

findWinningMove' :: Board -> Int -> [Int] -> Maybe Int
findWinningMove' _ _ [] = Nothing
findWinningMove' bd player (slot:slots) =
  let testBoard = dropInSlot bd slot player
  in if isWonBy testBoard player
     then Just slot
     else findWinningMove' bd player slots

-- Simple computer move (for backwards compatibility)
makeCPMove :: Board -> IO Int
makeCPMove bd = getRandomSlot bd mkOpponent