import 'package:flutter_test/flutter_test.dart';
import 'package:connect4/models/cell_state.dart';
import 'package:connect4/models/player_color.dart';
import 'package:connect4/game/connect_four_game.dart';

void main() {
  group('ConnectFourGame', () {
    late ConnectFourGame game;

    setUp(() {
      game = ConnectFourGame();
    });

    test('Initial state: empty board', () {
      for (var row = 0; row < 6; row++) {
        for (var column = 0; column < 7; column++) {
          expect(game.board[row][column], equals(CellState.empty));
        }
      }
    });

    test('Make valid move: places piece in lowest available row', () {
      final result = game.makeMove(0, PlayerColor.red);
      expect(result, isTrue);

      // Should be placed in row 5 (lowest available)
      expect(game.board[5][0], equals(CellState.red));
    });

    test('Make invalid move on full column: returns false', () {
      // Fill column 1 completely
      for (var row = 0; row < 6; row++) {
        game.makeMove(1, PlayerColor.red);
      }

      final result = game.makeMove(1, PlayerColor.blue);
      expect(result, isFalse);
    });

    test('Make invalid move on invalid column: returns false', () {
      final result = game.makeMove(-1, PlayerColor.red);
      expect(result, isFalse);

      final result2 = game.makeMove(7, PlayerColor.red);
      expect(result2, isFalse);
    });

    test('Game over after win: isGameOver true', () {
      // Create horizontal win in row 5
      for (var column = 0; column < 4; column++) {
        game.makeMove(column, PlayerColor.red);
      }

      expect(game.isGameOver, isTrue);
      expect(game.winner, equals(PlayerColor.red));
    });

    test('Horizontal win detection', () {
      // Create horizontal win in row 4
      for (var column = 2; column < 6; column++) {
        game.makeMove(column, PlayerColor.blue);
      }

      expect(game.winner, equals(PlayerColor.blue));
    });

    test('Vertical win detection', () {
      // Create vertical win in column 3
      for (var row = 2; row < 6; row++) {
        game.makeMove(3, PlayerColor.red);
      }

      expect(game.winner, equals(PlayerColor.red));
    });

    test('Diagonal win (descending)', () {
      // Col 0: 1 piece (row 5)
      // Col 1: 2 pieces (rows 5,4)
      // Col 2: 3 pieces (rows 5,4,3)
      // Col 3: 4 pieces (rows 5,4,3,2)
      // All blue -> diagonal (5,0),(4,1),(3,2),(2,3)
      for (var c = 0; c < 4; c++) {
        for (var r = 0; r <= c; r++) {
          game.makeMove(c, PlayerColor.blue);
        }
      }

      expect(game.winner, equals(PlayerColor.blue));
    });

    test('Diagonal win (ascending)', () {
      // Col 3: 1 piece (row 5)
      // Col 2: 2 pieces (rows 5,4)
      // Col 1: 3 pieces (rows 5,4,3)
      // Col 0: 4 pieces (rows 5,4,3,2)
      // All red -> diagonal (5,3),(4,2),(3,1),(2,0)
      for (var c = 0; c < 4; c++) {
        final column = 3 - c;
        for (var r = 0; r <= c; r++) {
          game.makeMove(column, PlayerColor.red);
        }
      }

      expect(game.winner, equals(PlayerColor.red));
    });

    test('Draw game: isDraw true after 42 moves', () {
      // Pattern seq[(row + 2*column) % 4] guarantees no 4-in-a-row in any
      // direction, allowing the whole board to fill without a winner.
      const seq = [
        PlayerColor.red,
        PlayerColor.red,
        PlayerColor.blue,
        PlayerColor.blue,
      ];
      for (var column = 0; column < 7; column++) {
        for (var row = 0; row < 6; row++) {
          final player = seq[(row + 2 * column) % 4];
          game.makeMove(column, player);
        }
      }

      expect(game.isGameOver, isTrue);
      expect(game.isDraw, isTrue);
      expect(game.winner, isNull);
    });

    test('Reset clears board and winner', () {
      // Create a win first
      for (var column = 0; column < 4; column++) {
        game.makeMove(column, PlayerColor.red);
      }

      expect(game.winner, equals(PlayerColor.red));

      // Reset
      game.reset();

      expect(game.winner, isNull);
      expect(game.currentPlayer, equals(PlayerColor.red));

      for (var row = 0; row < 6; row++) {
        for (var column = 0; column < 7; column++) {
          expect(game.board[row][column], equals(CellState.empty));
        }
      }
    });

    test('Turn alternates after valid move', () {
      game.makeMove(0, PlayerColor.red);
      expect(game.currentPlayer, equals(PlayerColor.blue));

      game.makeMove(1, PlayerColor.blue);
      expect(game.currentPlayer, equals(PlayerColor.red));
    });

    test('Turn does not change after invalid move', () {
      game.makeMove(0, PlayerColor.red);
      expect(game.currentPlayer, equals(PlayerColor.blue));

      final result = game.makeMove(7, PlayerColor.red);
      expect(result, isFalse);
      expect(game.currentPlayer, equals(PlayerColor.blue));
    });
  });
}
