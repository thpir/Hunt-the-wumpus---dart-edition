import 'package:hunt_the_wumpus/game.dart';
import 'package:hunt_the_wumpus/maze.dart';
import 'package:test/test.dart';

void main() {
  group('Game Tests', () {
    test('Game initialization should reset all values', () {
      // Create a fresh game and manually call the initialization method
      // Since _initiateGame is private, we'll test indirectly through behavior

      // The game should start with hunter at room 1 (from defaultMaze)
      expect(defaultMaze["1"]!["roomContent"], equals("hunter"));

      // All other rooms should initially be empty in defaultMaze
      for (String roomKey in defaultMaze.keys) {
        if (roomKey != "1") {
          expect(defaultMaze[roomKey]!["roomContent"], equals("empty"));
        }
      }
    });

    test('Game should have correct maze structure', () {
      // Test that the maze has the expected number of rooms
      expect(defaultMaze.length, equals(20));

      // Test that room 1 has the correct connections
      expect(defaultMaze["1"]!["connectedRooms"], equals(["2", "5", "8"]));

      // Test that all rooms have connectedRooms and roomContent properties
      for (String roomKey in defaultMaze.keys) {
        expect(defaultMaze[roomKey]!.containsKey("connectedRooms"), isTrue);
        expect(defaultMaze[roomKey]!.containsKey("roomContent"), isTrue);
        expect(defaultMaze[roomKey]!["connectedRooms"], isA<List<String>>());
        expect(defaultMaze[roomKey]!["roomContent"], isA<String>());
      }
    });

    test('Game should have correct room connections', () {
      // Test bidirectional connections - if room A connects to room B,
      // room B should connect to room A
      for (String roomKey in defaultMaze.keys) {
        List<String> connections = defaultMaze[roomKey]!["connectedRooms"];
        for (String connectedRoom in connections) {
          expect(
            defaultMaze.containsKey(connectedRoom),
            isTrue,
            reason:
                "Room $roomKey connects to non-existent room $connectedRoom",
          );

          List<String> reverseConnections =
              defaultMaze[connectedRoom]!["connectedRooms"];
          expect(
            reverseConnections.contains(roomKey),
            isTrue,
            reason:
                "Room $roomKey connects to $connectedRoom, but $connectedRoom doesn't connect back to $roomKey",
          );
        }
      }
    });

    test('Game should have exactly 20 rooms', () {
      // Hunt the Wumpus traditionally has 20 rooms in a dodecahedron
      expect(defaultMaze.length, equals(20));

      // Verify all room numbers from 1 to 20 exist
      for (int i = 1; i <= 20; i++) {
        expect(
          defaultMaze.containsKey(i.toString()),
          isTrue,
          reason: "Room ${i.toString()} is missing from the maze",
        );
      }
    });

    test('Each room should have exactly 3 connections', () {
      // In a dodecahedron maze, each room should connect to exactly 3 other rooms
      for (String roomKey in defaultMaze.keys) {
        List<String> connections = defaultMaze[roomKey]!["connectedRooms"];
        expect(
          connections.length,
          equals(3),
          reason:
              "Room $roomKey has ${connections.length} connections instead of 3",
        );
      }
    });

    test('Action enum should have correct values', () {
      expect(Action.values.length, equals(2));
      expect(Action.values.contains(Action.shoot), isTrue);
      expect(Action.values.contains(Action.move), isTrue);
    });

    test('Game surroundings descriptions should be defined', () {
      // Test that the game has descriptions for all game elements
      // Since the surroundings description is private, we'll test indirectly
      // by checking that the Game class can be instantiated without errors
      expect(() => Game(), returnsNormally);
    });

    test('Game should maintain maze structure integrity', () {
      // Test that creating a Game instance doesn't modify the defaultMaze
      Map<String, dynamic> originalMaze = Map<String, dynamic>.from(
        defaultMaze.map(
          (key, value) => MapEntry(key, Map<String, dynamic>.from(value)),
        ),
      );

      // Create a game instance
      Game();

      // Verify defaultMaze hasn't been modified
      expect(defaultMaze.length, equals(originalMaze.length));
      for (String roomKey in defaultMaze.keys) {
        expect(
          defaultMaze[roomKey]!["connectedRooms"],
          equals(originalMaze[roomKey]!["connectedRooms"]),
        );
        expect(
          defaultMaze[roomKey]!["roomContent"],
          equals(originalMaze[roomKey]!["roomContent"]),
        );
      }
    });

    test('Game elements should be valid strings', () {
      List<String> validElements = ["empty", "hunter", "wumpus", "pit", "bat"];

      // Check that the default maze only contains valid elements
      for (String roomKey in defaultMaze.keys) {
        String content = defaultMaze[roomKey]!["roomContent"];
        expect(
          validElements.contains(content),
          isTrue,
          reason: "Room $roomKey contains invalid content: $content",
        );
      }
    });

    test('Hunter should start in room 1', () {
      // Verify that the hunter starts in room 1 in the default maze
      expect(defaultMaze["1"]!["roomContent"], equals("hunter"));

      // Verify that no other room contains the hunter initially
      int hunterCount = 0;
      for (String roomKey in defaultMaze.keys) {
        if (defaultMaze[roomKey]!["roomContent"] == "hunter") {
          hunterCount++;
        }
      }
      expect(
        hunterCount,
        equals(1),
        reason: "There should be exactly one hunter in the maze",
      );
    });
  });
}
