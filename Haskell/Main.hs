module Main(main,help) where

import System.IO
import System.Random
import Board
import ComputerPlayer as CP
import Text.ParserCombinators.ReadP (choice)

-- Convert player to character representation
playerToName :: Int -> String
playerToName p
  | p == mkPlayer = "Player 1"
  | p == mkOpponent = "Player 2"

-- Read a slot number from user input for a specific player
readSlot :: Board -> Int -> IO Int
readSlot bd p = do
  --putStr $ "Player " ++ [playerToChar p] ++ ", choose a column (1-" ++ show (numSlot bd) ++ "): "
  putStr $ playerToName p ++ ", choose a column (1-" ++ show (numSlot bd) ++ "): "
  hFlush stdout
  input <- getLine
  case reads input of
    [(slot, "")] -> 
      if slot >= 1 && slot <= numSlot bd
        then if isSlotOpen bd (slot - 1)  -- Convert to 0-based index for checking
               then return (slot - 1)     -- Return 0-based index
               else do
                 putStrLn "That column is full! Try another column."
                 readSlot bd p
        else do
          putStrLn $ "Invalid column! Please enter a number between 1 and " ++ show (numSlot bd) ++ "."
          readSlot bd p
    _ -> do
      putStrLn "Invalid input! Please enter a number."
      readSlot bd p

-- Print the current board state
printBoard :: Board -> IO ()
printBoard bd = do
  putStrLn $ boardToString 0 bd
  putStr "  "
  mapM_ (\i -> putStr $ show i ++ " ") [1..numSlot bd]
  putStrLn ""

-- switch current player from game loop
switchPlayer:: Int -> Int
switchPlayer currentPlayer = if currentPlayer == mkPlayer then mkOpponent else mkPlayer

-- Main game loop for human vs human
gameLoop :: Board -> Int -> IO ()
gameLoop bd currentPlayer = do
  printBoard bd
  
  if isFull bd
    then putStrLn "Game Over! It's a tie!"
    else if isWonBy bd mkPlayer
           then do
                putStrLn "Game Over! Player X wins!"
           else if isWonBy bd mkOpponent
                  then putStrLn "Game Over! Player O wins!"
                  else do
                    slot <- readSlot bd currentPlayer
                    let newBoard = dropInSlot bd slot currentPlayer
                    let nextPlayer = switchPlayer currentPlayer
                    gameLoop newBoard nextPlayer -- recursive call with new board and switched player

playAgain :: IO Bool
playAgain = do
    putStrLn "Would you like to play again (y or n)"
    choice <- getLine
    case choice of
        "y" -> return True

        "n" -> return False

        _ -> do
            putStrLn "Invalid Choice"
            playAgain


-- Game loop for human vs computer
gameLoopVsComputer :: Board -> Int -> (Board -> Int -> IO Int) -> IO ()
gameLoopVsComputer bd currentPlayer computerStrategy = do
  printBoard bd
  
  if isFull bd
    then putStrLn "Game Over! It's a tie!"
    else if isWonBy bd mkPlayer
           then putStrLn "Game Over! Player X wins!"
           else if isWonBy bd mkOpponent
                  then putStrLn "Game Over! Computer O wins!"
                  else do
                    slot <- if currentPlayer == mkPlayer 
                            then readSlot bd currentPlayer
                            else do
                              putStrLn "Computer is thinking..."
                              computerStrategy bd currentPlayer
                    let newBoard = dropInSlot bd slot currentPlayer 
                    let nextPlayer = if currentPlayer == mkPlayer then mkOpponent else mkPlayer
                    gameLoopVsComputer newBoard nextPlayer computerStrategy

-- Start a new game
startGame :: IO ()
startGame = do
  putStrLn "Welcome to Connect Four!"
  putStrLn "Choose game mode:"
  putStrLn "1. Player vs Player"
  putStrLn "2. Player vs Computer (Random)"
  putStrLn "3. Player vs Computer (Smart)"
  putStrLn "4. Exit"
  putStr "Enter your choice (1-4): "

  hFlush stdout
  choice <- getLine
  
  let board = mkBoard

  case choice of
    "1" -> do
      putStrLn "Starting Player vs Player game!"
      gameLoop board mkPlayer
    "2" -> do
      putStrLn "Starting Player vs Computer (Random) game!"
      gameLoopVsComputer board mkPlayer CP.getRandomSlot
    "3" -> do
      putStrLn "Starting Player vs Computer (Smart) game!"
      gameLoopVsComputer board mkPlayer CP.getSmartSlot
    "4" -> do
        putStrLn "Bye :-)"
    _ -> do
      putStrLn "Invalid choice! Please try again."
      startGame

descprition :: IO()
descprition = do
  putStrLn "This is the Connect Four game. Choose a game mode and enjoy!"
  putStrLn "Type 'main' with Main.hs as your loaded module\n"

-- Main function
main :: IO ()
main = startGame

--Help/Description function
help :: IO()
help = descprition




