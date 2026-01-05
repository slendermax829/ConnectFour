import 'Board.dart';
/// Implements a random move selection strategy for the computer player.
/// This strategy selects a valid column at random for the computer's move.
/// The random strategy does not consider the game state or opponent's moves.
class RandomStrategy {

  static int selectMove(Board board) {
    var validMoves = <int>[];
    for (int col = 0; col < board.width; col++) {
      if (board.isValidMove(col)) {
        validMoves.add(col);
      }
    }
    validMoves.shuffle();
    return validMoves.isNotEmpty ? validMoves.first : -1; // ternary operator
  }

}