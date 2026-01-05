import 'Board.dart';
import 'Player.dart';
/// Represents the state and logic of a Connect Four game.
/// 
/// This class manages the game state, including players, board,
/// win conditions, and game flow.

class Game{
  final Board _board;
  final Player _humanPlayer;
  final Player _computerPlayer;

  late Player _currentPlayer;
  Player? _winner;

  bool _isGameEnded = false;
  List<List<int>> _winningSequence = [];
  String _gameResult = '';

  Game(this._board, this._humanPlayer, this._computerPlayer){
    _currentPlayer = _humanPlayer; // Human player starts first
  }

  Board get board => _board;
  
  /// Gets the human player.
  Player get humanPlayer => _humanPlayer;

  /// Gets the computer player.
  Player get computerPlayer => _computerPlayer;

  /// Gets the current player.
  Player get currentPlayer => _currentPlayer;

  /// Gets the winner player, if any, Null if draw or ongoing.
  Player? get winner => _winner;
  
  /// Checks if the game has ended.
  bool get isGameEnded => _isGameEnded;

  /// Gets the game result message.
  String get gameResult => _gameResult;

  List<List<int>> get winningSequence => _winningSequence;
  /// Switches to the next player.
  void switchPlayer(){
    if(_currentPlayer == _humanPlayer){
      _currentPlayer = _computerPlayer;
    }else{
      _currentPlayer = _humanPlayer;
    }
  }
  /// Resets the game state to start a new game.
  void reset(){
    _board.initialize();
    _isGameEnded = false;
    _currentPlayer = _humanPlayer;
    _winner = null;
    _gameResult = '';
    _winningSequence.clear();
  }

  /// Gets a list of valid column indices where a token can be dropped.
  /// Returns a list of integers representing valid column indices.
  List<int> getValidMoves() {
    List<int> validMoves = [];
    for (int col = 0; col < _board.width; col++) {
      if (_board.isValidMove(col)) {
        validMoves.add(col);
      }
    }
    return validMoves;
  }

  /// Updates the game state based on data received from the server.
  /// This includes updating the board, current player, and game status.
  void updateFromServerData(Map<String, dynamic> gameData) {
    if (gameData.containsKey('board')) {
      _board.updateFromServerData(gameData['board']);
    }
    
    if (gameData.containsKey('isGameOver') && gameData['isGameOver'] == true) {
      _isGameEnded = true;
      
      if (gameData.containsKey('winner')) {
        var winner = gameData['winner'];

        if (winner == _humanPlayer.token) {
          _gameResult = 'You win!';
          _winner = _humanPlayer;
          
        } else if (winner == _computerPlayer.token) {
          _gameResult = 'Server wins!';
          _winner = _computerPlayer;
        } else {
          _gameResult = 'Game is a draw!';
          _winner = null;
        }
      }
    }
  }
  /// Attempts to make a move for the current player in the specified column.
  /// Returns true if the move was successful, false otherwise.
  bool makeMove(int column) {
    if (_isGameEnded || !_board.isValidMove(column)) {
      return false;
    }
    
    int row = _board.dropToken(column, _currentPlayer.token);
    if (row == -1) return false;
    
    // Check for win condition
    if (_checkWin(row, column, _currentPlayer.token)) {
      _isGameEnded = true;
      _winner = _currentPlayer;
      _gameResult = '${_currentPlayer.name} wins!';
      return true;
    }
    
    // Check for draw
    if (_board.isFull()) {
      _isGameEnded = true;
      _winner = null;
      _gameResult = 'Game is a draw!';
      return true;
    }
    
    // Switch players
    _switchPlayer();
    return true;
  }
  
  /// Switches to the next player.
  void _switchPlayer() {
    _currentPlayer = (_currentPlayer == _humanPlayer) ? _computerPlayer : _humanPlayer;
  }

  bool _checkWin(int row, int column, String token) {
    // Check horizontal, vertical, and diagonal for a win
    return (_checkDirection(row, column, token, 1, 0) || // Horizontal
            _checkDirection(row, column, token, 0, 1) || // Vertical
            _checkDirection(row, column, token, 1, 1) || // Diagonal /
            _checkDirection(row, column, token, 1, -1)); // Diagonal \
  }
  
  /// Checks for four consecutive tokens in a specified direction.
  /// Returns true if a winning sequence is found, false otherwise.
  /// If a winning sequence is found, the sequence positions are stored in _winningSequence.
  
  bool _checkDirection(int row, int column, String token, int deltaRow, int deltaCol) {
    List<List<int>> sequence = [];
    
    // Check in both directions from the starting position
    for (int direction = -1; direction <= 1; direction += 2) {
      int currentRow = row;
      int currentCol = column;
      
      // Move in the specified direction
      while (true) {
        currentRow += direction * deltaRow;
        currentCol += direction * deltaCol;
        
        if (currentRow < 0 || currentRow >= _board.height ||
            currentCol < 0 || currentCol >= _board.width ||
            _board.getToken(currentRow, currentCol) != token) {
          break;
        }
        
        if (direction == -1) {
          sequence.insert(0, [currentRow, currentCol]);
        } else {
          sequence.add([currentRow, currentCol]);
        }
      }
    }
    
    // Add the starting position
    sequence.insert(sequence.length ~/ 2 + (sequence.length % 2), [row, column]);
    
    // Check if we have four or more consecutive tokens
    if (sequence.length >= 4) {

      _winningSequence = sequence.take(4).toList();
      return true;
    }
    
    return false;
  }
}