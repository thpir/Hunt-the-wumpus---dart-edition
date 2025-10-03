import 'dart:io';
import 'dart:math';

import 'package:hunt_the_wumpus/artwork.dart';
import 'package:hunt_the_wumpus/maze.dart';

enum Action { shoot, move }

class Game {
  Map<String, dynamic> _maze = defaultMaze;
  final Map<String, String> _surroundingsDescription = {
    "wumpus": "A terrible stench (Wumpus nearby).",
    "pit": "A cold draft (Pit nearby).",
    "bat": "The flapping of wings (Bat nearby).",
  };
  int _arrowsAmount = 5;
  Action? _chosenAction;
  bool _gameOver = false;

  void gameLoop() {
    while (true) {
      _startGame();
      _initiateGame();
      while (!_gameOver) {
        _checkSurroundings();
        _askUserForAction();
        _askUserToChooseRoom();
      }
    }
  }

  void _startGame() {
    print(wumpusArt);
    stdout.write('>>>>>> Press enter to start <<<<<<');
    stdin.readLineSync();
    _gameOver = false;
  }

  void _initiateGame() {
    _maze = Map<String, dynamic>.from(defaultMaze.map(
      (key, value) => MapEntry(key, Map<String, dynamic>.from(value))
    ));
    _arrowsAmount = 5;
    _chosenAction = null;
    print("###### Welcome to Hunt the Wumpus! ######");
    print("You have $_arrowsAmount arrows.");
    _addGameElementAtRandomLocation("wumpus");
    _addGameElementAtRandomLocation("pit");
    _addGameElementAtRandomLocation("pit");
    _addGameElementAtRandomLocation("bat");
    _addGameElementAtRandomLocation("bat");
  }

  void _addGameElementAtRandomLocation(String element) {
    List<String> emptyRooms = _getEmptyRooms();
    if (emptyRooms.isNotEmpty) {
      String randomRoom = emptyRooms[Random().nextInt(emptyRooms.length)];
      _maze[randomRoom]!["roomContent"] = element;
    }
  }

  List<String> _getEmptyRooms() {
    return _maze.entries
        .where((room) => room.value["roomContent"] == "empty")
        .map((room) => room.key)
        .toList();
  }

  void _checkSurroundings() {
    List<String> roomsAroundHunter =
        _maze[_getHunterLocation()]!["connectedRooms"];
    List<String> gameElementsAroundHunter = roomsAroundHunter
        .map((roomNumber) => _maze[roomNumber]!["roomContent"] as String)
        .where((roomContent) => roomContent != "empty")
        .toList();

    if (gameElementsAroundHunter.isEmpty) {
      print(
        "You find yourself in room ${_getHunterLocation()}. You notice nothing out of the ordinary.",
      );
    } else {
      gameElementsAroundHunter.shuffle();
      print(
        "You find yourself in room ${_getHunterLocation()}. Something tingles your senses... ${gameElementsAroundHunter.map((element) => _surroundingsDescription[element]).join(', ')}",
      );
    }
  }

  String _getHunterLocation() {
    return _maze.entries
        .firstWhere((room) => room.value["roomContent"] == "hunter")
        .key;
  }

  void _askUserForAction() {
    stdout.write('What do you do? (type: shoot or move): ');
    String? action = stdin.readLineSync()?.trim().toLowerCase();
    while (action == null || (action != 'shoot' && action != 'move')) {
      stdout.write('Invalid action. Please type "shoot" or "move": ');
      action = stdin.readLineSync()?.trim().toLowerCase();
    }
    _chosenAction = action == 'shoot' ? Action.shoot : Action.move;
  }

  void _askUserToChooseRoom() {
    stdout.write(
      'To what room? (type: ${(_maze[_getHunterLocation()]!["connectedRooms"] as List<String>).join(", ")}): ',
    );
    String? room = stdin.readLineSync()?.trim().toLowerCase();
    while (room == null ||
        !(_maze[_getHunterLocation()]!["connectedRooms"] as List<String>)
            .contains(room)) {
      stdout.write('Invalid room. Please type a valid room: ');
      room = stdin.readLineSync()?.trim().toLowerCase();
    }
    _processUserInput(room);
  }

  void _processUserInput(String room) {
    if (_chosenAction == Action.shoot) {
      _shootArrow(room);
    } else {
      _moveHunter(room);
    }
  }

  void _shootArrow(String room) {
    _arrowsAmount--;
    if (_maze[room]!["roomContent"] == "wumpus") {
      _endGame("You have killed the horrendous Wumpus! You've won!");
    } else {
      if (_arrowsAmount <= 0) {
        _endGame(
          "You ran out of arrows in the most dangerous place on earth... You lost!",
        );
      } else {
        print(
          "You missed! The Wumpus now will surely relocate to a safer place... ",
        );
        _moveWumpus();
      }
    }
  }

  void _endGame(String message) {
    print(message);
    _gameOver = true;
  }

  void _moveWumpus() {
    List<String> emptyRooms = _getEmptyRooms();
    String newRoom = emptyRooms[Random().nextInt(emptyRooms.length)];
    String oldRoom = _getWumpusLocation();
    _maze[oldRoom]!["roomContent"] = "empty";
    _maze[newRoom]!["roomContent"] = "wumpus";
  }

  String _getWumpusLocation() {
    return _maze.entries
        .firstWhere((room) => room.value["roomContent"] == "wumpus")
        .key;
  }

  void _moveHunter(String room) {
    String roomContent = _maze[room]!["roomContent"];
    switch (roomContent) {
      case "pit":
        _endGame("You accidentally stumbled into a bottomless pit... You lost!");
        break;
      case "wumpus":
        _endGame("You got torn to pieces by the horrendous Wumpus... You lost!");
        break;
      case "bat":
        _transportHunterToRandomEmptyRoom();
        break;
      default:
        print("You cautiously move to the next room...");
        String oldRoom = _getHunterLocation();
        _maze[oldRoom]!["roomContent"] = "empty";
        _maze[room]!["roomContent"] = "hunter";
    }
  }

  void _transportHunterToRandomEmptyRoom() {
    List<String> emptyRooms = _getEmptyRooms();
    String newRoom = emptyRooms[Random().nextInt(emptyRooms.length)];
    String oldRoom = _getHunterLocation();
    _maze[oldRoom]!["roomContent"] = "empty";
    _maze[newRoom]!["roomContent"] = "hunter";
    print("You got caught by a giant bat and transported to a random room...");
  }
}
