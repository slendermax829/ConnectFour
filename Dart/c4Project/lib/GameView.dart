import 'Game.dart';
import 'dart:io';

/// Handles all user interactions for the Connect Four game.
class GameView{
  /// Prompts the user for the server URL, providing a default option.
  /// Returns the entered URL or the default if none is provided.
  String promptServer(String defaultUrl){
    print('Welcome to Connect 4!');
    print('Please enter the server URL (default: $defaultUrl): \n');

    var inputUrl = stdin.readLineSync();

    if(inputUrl == null || inputUrl.trim().isEmpty){
      inputUrl = defaultUrl;
    }

    return inputUrl.trim();
  }
  /// Prompts the user to select a strategy from a list.
  /// Returns the selected strategy as a string.
  String promptStrategy(List<String> strategies){
    print('Available strategies:');
    for (var i = 0; i < strategies.length; i++) {
      print('${i + 1}. ${strategies[i]}');
    }

    while (true) {
      print('Select a strategy (1-${strategies.length}): ');
      var input = stdin.readLineSync();

      if (input != null && input.trim().isNotEmpty) {
        try {
          var choice = int.parse(input.trim());
          if (choice >= 1 && choice <= strategies.length) {
            return strategies[choice - 1];
          } else {
            print('Invalid choice. Please enter a number between 1 and ${strategies.length}.');
          }
        } catch (e) {
          print('Invalid input. Please enter a number.');
        }
      }
    }
  }
  /// Displays the current state of the game board.
  /// The board is represented with rows and columns, where empty cells are shown as '.'.
  /// Each player's pieces are represented by their initials (e.g., 'X' and 'O').
  void displayBoard(Game game){
    var gameBoard = game.board;

    for (var row in gameBoard.rows) {
      var line = row.map((cell) => cell.isEmpty ? '.' : cell).join(' '); // Replace empty with '.'
      print(line);
    }

    for (var i = 1; i <= gameBoard.width; i++) {
      stdout.write('$i '); // Column numbers
    }
  }
  /// Prompts the user to enter a move by selecting a valid column.
  /// Returns the selected column index (0-based).
  int promptMove(List<int> validColumns) {
    var validColumnsDisplay = validColumns.map((col) => col + 1).toList();
    
    while (true) {
      print('\nYour turn!');
      print('Valid columns: ${validColumnsDisplay.join(', ')}');
      print('Enter column number (1-${validColumns.length}): ');
      
      var input = stdin.readLineSync();
      if (input != null && input.trim().isNotEmpty) {
        try {
          var column = int.parse(input.trim()) - 1; // Convert to 0-based
          if (validColumns.contains(column)) {
            return column;
          } else {
            print('Invalid column. Choose from: ${validColumnsDisplay.join(', ')}');
          }
        } catch (e) {
          print('Invalid input. Please enter a number.');
        }
      }
    }
  }
  /// Displays the result of the game, indicating the winner or if it's a draw.
  /// Also highlights the winning sequence if applicable.
  void displayGameResult(Game game) {
    if (game.winner != null) {
      print('\nGame Over! The winner is: ${game.winner!.name}');
      // Highlight winning sequence
      if (game.winningSequence.isNotEmpty) {
        print('Winning sequence positions: ${game.winningSequence}');
      }
    } else {
      print('\nGame Over! It\'s a draw!');
    }
  }
  /// Displays an exit message when the game ends.
  void displayExit(){
    print('\nThank you for playing Connect 4!');
  }
}