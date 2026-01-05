import '../lib/GameController.dart';
import '../lib/GameView.dart';
/// Main entry point for the Connect Four application.
/// 
/// This program implements a console-based Connect Four game.
void main() async {
  // Creates a new game
  
  var gameView = GameView();
  var gameController = GameController(gameView); // Pass the view to the controller

  await gameController.startGame(); // Start the game

}