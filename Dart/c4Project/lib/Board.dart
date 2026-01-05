/// Represents the Connect Four game board and provides methods to manipulate it.
/// The board is a grid where players drop their tokens into columns.
class Board{
  final int _width = 7;
  final int _height = 6;

  List<List<String>> _grid = []; // 2D list to represent the board

  Board(){
    initialize();
  }

  int get width => _width;
  int get height => _height;

  List<List<String>> get rows => _grid; // grid[row][column]

  /// Initializes the board to an empty state.
  void initialize() {
    _grid = List.generate(_height, (_) => List.filled(_width, '.'));
  }
  /// Checks if the board is full (no more valid moves).
  /// Returns true if the board is full, false otherwise.
  bool isFull() {
    for (int col = 0; col < _width; col++) {
      if (_grid[0][col] == '.') { 
        return false;
      } 
    }
    return true;
  }
  /// Checks if a move in the specified column is valid (i.e., the column is not full).
  bool isValidMove(int column) {
    if (column < 0 || column >= _width){
    return false;
    }

    return _grid[0][column] == '.';
  }
  /// Gets the token at the specified row and column.
  String getToken(int row, int column) {
    if (row < 0 || row >= _height || column < 0 || column >= _width) { // Out of bounds
      return '.';
    }
    return _grid[row][column];
  }
  /// Drops a token into the specified column.
  /// Returns the row index where the token lands, or -1 if the move is invalid
  int dropToken(int column, String token) {
    if (!isValidMove(column)) return -1;
    
    for (int row = _height - 1; row >= 0; row--) {
      if (_grid[row][column] == '.') {
        _grid[row][column] = token;
        return row;
      }
    }
    return -1;
  }
  /// Updates the board state from data received from the server.
  void updateFromServerData(dynamic boardData) {
    
    if (boardData is List) {
      for (int row = 0; row < _height && row < boardData.length; row++) {
        if (boardData[row] is List) {
          for (int col = 0; col < _width && col < boardData[row].length; col++) {
            _grid[row][col] = boardData[row][col].toString();
          }
        }
      }
    }
  }

}