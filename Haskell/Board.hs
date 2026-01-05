module Board where

-- Data types for representing the game

type Board = [[String]] -- 2D list representing the board state

mkPlayer :: Int
mkPlayer = 1

mkOpponent :: Int
mkOpponent = 2

rows :: Int
rows = 6

cols :: Int
cols = 7

-- Board creation function
-- mkBoard m n creates an empty m x n board
-- where m is the number of columns and n is the number of rows

mkBoard :: Board
mkBoard 
  | cols <= 0 || rows <= 0 = error "Board dimensions must be positive"
  | otherwise = replicate rows (replicate cols ".")

dropInSlot :: Board -> Int -> Int -> Board
dropInSlot board slot player
  | board == [] = error "Board cannot be empty"
  | slot < 0 || slot >= length (head board) = error "Invalid slot"
  | otherwise = reverse (dropInSlot' (reverse board) slot player)
  where
    dropInSlot' [] _ _ = error "Column is full"
    dropInSlot' (row:rows) s p
      | row !! s == "." = (take s row ++ [show p] ++ drop (s + 1) row) : rows
      | otherwise = row : dropInSlot' rows s p

isSlotOpen:: Board -> Int -> Bool
isSlotOpen bd i
    | bd == [] = error "Board cannot be empty"
    | i < 0 || i >= length (head bd) = error "Invalid slot" -- check for valid slot index
    | otherwise = any (\row -> row !! i == ".") bd

numSlot:: Board -> Int
numSlot bd
    | bd == [] = error "Board cannot be empty"
    | otherwise = length (head bd)

isFull:: Board -> Bool
isFull bd
    | bd == [] = error "Board cannot be empty"
    | otherwise = all (notElem ".") bd

-- Check if the game is won by player p
-- Considers wrap-around for horizontal and vertical checks
isWonBy :: Board -> Int -> Bool
isWonBy bd p
  | bd == [] = error "Board cannot be empty"
  | otherwise = hasHorizontalWin bd p || hasVerticalWin bd p || hasDiagonalWin bd p

-- Check for horizontal wins (with wrap-around)
hasHorizontalWin :: Board -> Int -> Bool
hasHorizontalWin bd p = any (hasHorizontalWinInRow p) bd

hasHorizontalWinInRow :: Int -> [String] -> Bool
hasHorizontalWinInRow p row = checkConsecutive (show p) (row ++ row) 4 -- wrap-around by doubling

-- Check for vertical wins (with wrap-around)
hasVerticalWin :: Board -> Int -> Bool
hasVerticalWin bd p = any (hasVerticalWinInCol bd p) [0..numCols-1]
  where numCols = length (head bd)

hasVerticalWinInCol :: Board -> Int -> Int -> Bool
hasVerticalWinInCol bd p col = checkConsecutive (show p) (colValues ++ colValues) 4 -- wrap-around by doubling
  where colValues = map (!! col) bd

-- Check for diagonal wins (both directions)
hasDiagonalWin :: Board -> Int -> Bool
hasDiagonalWin bd p = hasDiagonalWinTLBR bd p || hasDiagonalWinTRBL bd p

-- Check top-left to bottom-right diagonals
hasDiagonalWinTLBR :: Board -> Int -> Bool
hasDiagonalWinTLBR bd p = any (checkDiagonal bd p 1 1) startPositions
  where
    rows = length bd
    cols = length (head bd)
    startPositions = [(r, c) | r <- [0..rows-1], c <- [0..cols-1]]

-- Check top-right to bottom-left diagonals
hasDiagonalWinTRBL :: Board -> Int -> Bool
hasDiagonalWinTRBL bd p = any (checkDiagonal bd p 1 (-1)) startPositions
  where
    rows = length bd
    cols = length (head bd)
    startPositions = [(r, c) | r <- [0..rows-1], c <- [0..cols-1]]

-- Check for 4 consecutive pieces in a diagonal starting from (row, col)
checkDiagonal :: Board -> Int -> Int -> Int -> (Int, Int) -> Bool
checkDiagonal bd p rowDir colDir (startRow, startCol) = 
  checkConsecutive (show p) diagonalValues 4
  where
    rows = length bd
    cols = length (head bd)
    diagonalValues = [bd !! ((startRow + i * rowDir) `mod` rows) !! ((startCol + i * colDir) `mod` cols) | i <- [0..max rows cols - 1]]

-- Helper function to check for n consecutive occurrences of a value in a list
checkConsecutive :: Eq a => a -> [a] -> Int -> Bool
checkConsecutive _ [] _ = False
checkConsecutive target xs n
  | length xs < n = False
  | take n xs == replicate n target = True
  | otherwise = checkConsecutive target (tail xs) n

boardToString :: Int -> Board -> String
boardToString playerChar bd
    | bd == [] = error "Board cannot be empty"
    | otherwise = unlines (map (concatMap replaceChar) bd)
  where
    replaceChar c
      | c == show mkPlayer = "X"
      | c == show mkOpponent = "O"
      | otherwise = "."
