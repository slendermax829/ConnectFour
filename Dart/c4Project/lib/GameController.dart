import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'GameView.dart';
import 'Board.dart';
import 'Player.dart';
import 'Game.dart';
import 'RandomStrategy.dart';
import 'SmartStrategy.dart';

/// Controls the flow of the Connect Four game,
/// managing interactions between the view, board, and players
class GameController {
  
  final GameView _view;
  late String _serverUrl;
  late String _baseUrl;
  late String _selectedStrategy;
  late Game _game;
  late Board _board;
  late Player _player;
  late Player _computerPlayer;

  GameController(this._view);

  Future<void> startGame() async {
    // Implementation of game start logic

    try{
      // R1: Allow user to specify server and interact with Web service
      await _setUpServer();

      await _selectStrategy();

      _initializeGame();

      await _playGame();


    } catch (e) {
      // R7: Handle errors appropriately
      print('Error starting game: $e');
    }
  }
  /// Sets up the server connection by prompting the user for the server URL
  /// and verifying the connection.
  Future _setUpServer() async {
    // Implementation of server setup logic
    var defaultUrl = 'https://www.cs.utep.edu/cheon/cs3360/project/c4/info/';

    _serverUrl = _view.promptServer(defaultUrl);

    _baseUrl = _serverUrl.replaceAll('/info/', '/'); // Normalize base URL
    if(!_baseUrl.endsWith('/')) _baseUrl += '/';

    print('Connecting to server at $_serverUrl');

    try{
      var response = await http.get(Uri.parse('$_baseUrl/'));

      print('Response status: ${response.statusCode}');
      if(response.statusCode == 200){
        print('Connected successfully!');
      } else {
        throw HttpException('Server returned status ${response.statusCode}');
      }

    }catch(e){
      print('Error connecting to server: $e');
    }


  }
  /// Selects a strategy for the computer player.
  Future _selectStrategy() async {

     try {
      print('Retrieving available strategies...');
      
      var response = await http.get(Uri.parse(_serverUrl));
      if (response.statusCode != 200) {
        throw HttpException('Failed to get strategies: ${response.statusCode}');
      }
      
      var strategies = _parseStrategies(response.body);
      if (strategies.isEmpty) {
        strategies = ['Random', 'Smart']; // Fallback strategies
        print('Using default strategies');
      }

      _selectedStrategy = _view.promptStrategy(strategies);

    } catch (e) {
      print('Error getting strategies: $e');
      _selectedStrategy = 'Random'; // Fallback
      print('Using default strategy: $_selectedStrategy');
    }
  }
  /// Parses the server response to extract available strategies.
  /// Returns a list of strategy names.
  /// If parsing fails, returns a default list of strategies.
  List<String> _parseStrategies(String responseBody) {
    try {
      var jsonData = json.decode(responseBody);
      
      if (jsonData is Map && jsonData.containsKey('strategies')) {
        return List<String>.from(jsonData['strategies']);
      } else if (jsonData is List) {
        return List<String>.from(jsonData);
      }
    } catch (e) {
      // Try to parse from text if JSON parsing fails
      var lines = responseBody.split('\n');
      var strategies = <String>[];
      
      for (var line in lines) {
        var trimmed = line.trim().toLowerCase();
        if (trimmed.contains('random')) strategies.add('Random');
        if (trimmed.contains('smart')) strategies.add('Smart');
        if (trimmed.contains('minimax')) strategies.add('Minimax');
      }
      
      return strategies.toSet().toList(); // Remove duplicates
    }
    
    return [];
  }
  /// Initializes the game components including the board and players.
  /// Also sets the selected strategy for the computer player.
  void _initializeGame() {
    _board = Board();

    _player = Player.humanPlayer();
    // _player = Player.humanDefault(); // Use default name
    _computerPlayer = Player.computerPlayer();

    _game = Game(_board, _player, _computerPlayer);

    print('Game initialized with strategy: $_selectedStrategy \n');
  }
  /// Manages the main game loop, allowing players to take turns
  /// and handling game sessions until the user decides to exit.
  /// Also manages the interaction between the view and the game model.
  Future<void> _playGame() async {
    // Implementation of game play logic
    bool playAgain = true;

    while (playAgain) {
      await _playSession();

      // Ask user if they want to play again
      bool validInput = false;
      while (!validInput) {
        stdout.write('\nDo you want to play again? (y/n): ');
        var response = stdin.readLineSync();
        
        if (response != null) {
          String input = response.toLowerCase().trim();
          if (input == 'y' || input == 'yes') {
            playAgain = true;
            validInput = true;
          } else if (input == 'n' || input == 'no') {
            playAgain = false;
            validInput = true;
          } else {
            print('Please enter y or n');
          }
        }
      }
    }

    _view.displayExit(); // Done playing

  }
  /// Plays a single session of the game until it ends.
  Future<void> _playSession() async {
    _game.reset();
    
    print('Starting a new game!\n');
    _view.displayBoard(_game);
    
    while (!_game.isGameEnded) {

      if (_game.currentPlayer == _game.humanPlayer) {
        await _handleHumanTurn();
      } else {
        await _handleServerTurn();
      }
      
      _view.displayBoard(_game);
      
      if (_game.isGameEnded) {
        _view.displayGameResult(_game);
      }
    }
  }
  /// Handles the human player's turn by prompting for a move
  /// and updating the game state accordingly.
  Future<void> _handleHumanTurn() async {
    try {
      var validMoves = _game.getValidMoves();
      if (validMoves.isEmpty) {
        _game.updateFromServerData({'isGameOver': true, 'winner': null}); // Draw
        return;
      }
      
      var column = _view.promptMove(validMoves); // humnan move
      
      if (!_game.makeMove(column)) {
        print('Invalid move. Please try again.');
        return;
      }

      print('You played column ${column + 1}');

    } catch (e) {
      
      print('Error during your turn: $e');
    }
  }
  /// Handles the opponent (computer) player's turn by selecting a move
  /// based on the chosen strategy and updating the game state.
  /// Also manages the interaction between the view and the game model.
  Future<void> _handleServerTurn() async {
    // Implementation of server turn logic
    try {
      print('Server is thinking...');

      switch (_selectedStrategy.toLowerCase()) {
        case 'random':
          var column = RandomStrategy.selectMove(_board);
          _game.makeMove(column);
          print('Server played column ${column + 1}');
          break;
        case 'smart':
          var column = SmartStrategy.selectMove(_board);
          _game.makeMove(column);
          print('Server played column ${column + 1}');
          break;
        // Add other strategies here
        default:
          var column = RandomStrategy.selectMove(_board);
          _game.makeMove(column);
          print('Server played column ${column + 1}');
      }


      
    } catch (e) {
      print('Error handling server turn: $e');
    }
  }
}
