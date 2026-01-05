import 'Board.dart';

/// Smart strategy implementation for Connect Four using strategic heuristics
/// and lookahead to make intelligent moves.
class SmartStrategy {

  /// Selects the best move using strategic evaluation.
  static int selectMove(Board board) {
    // Priority 1: Check for immediate winning moves
    for (int col = 0; col < board.width; col++) {
      if (board.isValidMove(col)) {
        if (_canWinWithMove(board, col, 'X')) {
          return col;
        }
      }
    }

    // Priority 2: Block opponent's winning moves
    for (int col = 0; col < board.width; col++) {
      if (board.isValidMove(col)) {
        if (_canWinWithMove(board, col, 'O')) {
          return col;
        }
      }
    }

    // Priority 3: Look for moves that create multiple threats
    int bestMove = _findBestStrategicMove(board);
    if (bestMove != -1) {
      return bestMove;
    }

    // Priority 4: Prefer center columns
    List<int> centerPreference = [3, 2, 4, 1, 5, 0, 6];
    for (int col in centerPreference) {
      if (col < board.width && board.isValidMove(col)) {
        return col;
      }
    }

    // Fallback: Return first valid move
    for (int col = 0; col < board.width; col++) {
      if (board.isValidMove(col)) {
        return col;
      }
    }

    return -1; // No valid moves
  }

  /// Checks if placing a token in the specified column would result in a win.
  static bool _canWinWithMove(Board board, int column, String token) {
    if (!board.isValidMove(column)) return false;

    // Find where the token would land
    int row = _getDropRow(board, column);
    if (row == -1) return false;

    // Check if this position would create four in a row
    return _wouldCreateFourInARow(board, row, column, token);
  }

  /// Finds the row where a token would land in the given column.
  static int _getDropRow(Board board, int column) {
    for (int row = board.height - 1; row >= 0; row--) {
      if (board.getToken(row, column) == '.') {
        return row;
      }
    }
    return -1; // Column is full
  }

  /// Checks if placing a token at the given position would create four in a row.
  static bool _wouldCreateFourInARow(Board board, int row, int column, String token) {
    // Check all four directions: horizontal, vertical, diagonal /, diagonal \
    List<List<int>> directions = [
      [0, 1],   // Horizontal
      [1, 0],   // Vertical
      [1, 1],   // Diagonal R
      [1, -1]   // Diagonal L
    ];

    for (List<int> direction in directions) {
      int deltaRow = direction[0];
      int deltaCol = direction[1];
      
      int count = 1; // Count the token we're about to place
      
      // Count in positive direction
      count += _countTokensInDirection(board, row, column, deltaRow, deltaCol, token);
      
      // Count in negative direction
      count += _countTokensInDirection(board, row, column, -deltaRow, -deltaCol, token);
      
      if (count >= 4) {
        return true;
      }
    }
    
    return false;
  }

  /// Counts consecutive tokens in a specific direction from a starting position.
  static int _countTokensInDirection(Board board, int startRow, int startCol, 
                                   int deltaRow, int deltaCol, String token) {
    int count = 0;
    int row = startRow + deltaRow;
    int col = startCol + deltaCol;

    while (row >= 0 && row < board.height && 
           col >= 0 && col < board.width && 
           board.getToken(row, col) == token) {
      count++;
      row += deltaRow;
      col += deltaCol;
    }

    return count;
  }

  /// Finds the best strategic move by evaluating all possible moves.
  static int _findBestStrategicMove(Board board) {
    int bestScore = -1000;
    int bestMove = -1;

    for (int col = 0; col < board.width; col++) {
      if (board.isValidMove(col)) {
        int score = _evaluateMove(board, col);
        if (score > bestScore) {
          bestScore = score;
          bestMove = col;
        }
      }
    }

    return bestMove;
  }

  /// Evaluates the strategic value of a move.
  static int _evaluateMove(Board board, int column) {
    int row = _getDropRow(board, column);
    if (row == -1) return -1000; // Invalid move

    int score = 0;

    // Prefer center columns
    int centerDistance = (board.width ~/ 2 - column).abs();
    score += (board.width - centerDistance) * 2;

    // Evaluate potential for creating threats
    score += _evaluatePotentialThreats(board, row, column, 'X') * 10;
    
    // Penalize moves that give opponent opportunities
    score -= _evaluatePotentialThreats(board, row, column, 'O') * 5;

    // Avoid moves that allow opponent to win on next turn
    if (_wouldAllowOpponentWin(board, row, column)) {
      score -= 500;
    }

    return score;
  }

  /// Evaluates potential threats that could be created by a move.
  static int _evaluatePotentialThreats(Board board, int row, int column, String token) {
    int threats = 0;
    
    List<List<int>> directions = [
      [0, 1], [1, 0], [1, 1], [1, -1]
    ];

    for (List<int> direction in directions) {
      int deltaRow = direction[0];
      int deltaCol = direction[1];
      
      int count = 1; // The token we would place
      count += _countTokensInDirection(board, row, column, deltaRow, deltaCol, token);
      count += _countTokensInDirection(board, row, column, -deltaRow, -deltaCol, token);
      
      if (count == 3) threats += 2; // Three in a row is a strong threat
      else if (count == 2) threats += 1; // Two in a row is a mild threat
    }

    return threats;
  }

  /// Checks if a move would allow the opponent to win on their next turn.
  static bool _wouldAllowOpponentWin(Board board, int row, int column) {
    // Check if placing our token here would give opponent a winning position above
    if (row > 0) {
      return _wouldCreateFourInARow(board, row - 1, column, 'O');
    }
    return false;
  }
}