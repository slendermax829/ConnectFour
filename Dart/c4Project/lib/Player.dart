import 'dart:io';
/// Represents a player in the Connect Four game,
class Player{
  String _name;
  String _token;

  Player.humanPlayer() : _name = Player.setName(), _token = 'O'; // Human player with customizable name optional
  Player.humanDefault() : _name = 'Player', _token = 'O'; // Human player with default name
  Player.computerPlayer() : _name = 'Computer', _token = 'X'; // Computer player with fixed name

  String get name => _name;
  String get token => _token;

  /// Prompts the user to enter their name (optional).
  /// If no name is provided, a default name "Player" is used.
  static String setName(){
    var name = '';
    stdout.write('Enter your name: ');
    var input = stdin.readLineSync();

    if (input != null && input.trim().isNotEmpty) {
      name = input.trim();
    }else{
      stdout.write('Invalid name. Using default name "Player".\n');
      name = 'Player';
    }
    return name;
  }

  
}