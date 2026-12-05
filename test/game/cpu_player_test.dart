import 'package:flutter_test/flutter_test.dart';
import 'package:connect4/models/player_color.dart';
import 'package:connect4/game/connect_four_game.dart';
import 'package:connect4/game/cpu_player.dart';

void main() {
  group('CpuPlayer', () {
    late CpuPlayer cpu;

    setUp(() {
      cpu = CpuPlayer();
    });

    test('CPU wins immediately when possible', () {
      final game = ConnectFourGame();
      // Blue has three in a row on bottom (cols 0,1,2); CPU should win at col 3.
      game.makeMove(0, PlayerColor.blue);
      game.makeMove(0, PlayerColor.red);
      game.makeMove(1, PlayerColor.blue);
      game.makeMove(1, PlayerColor.red);
      game.makeMove(2, PlayerColor.blue);
      game.makeMove(2, PlayerColor.red);

      final column = cpu.chooseColumn(game);
      expect(column, equals(3));
    });

    test('CPU blocks immediate human win', () {
      final game = ConnectFourGame();
      // Red (human) has three in a row on bottom (cols 0,1,2).
      // CPU must block at column 3.
      game.makeMove(0, PlayerColor.red);
      game.makeMove(0, PlayerColor.blue);
      game.makeMove(1, PlayerColor.red);
      game.makeMove(1, PlayerColor.blue);
      game.makeMove(2, PlayerColor.red);
      game.makeMove(2, PlayerColor.blue);

      final column = cpu.chooseColumn(game);
      expect(column, equals(3));
    });

    test('CPU only chooses a non-full column', () {
      final game = ConnectFourGame();
      // Fill column 3 completely with alternating colors (avoiding a win).
      final players = [
        PlayerColor.red,
        PlayerColor.blue,
        PlayerColor.blue,
        PlayerColor.red,
        PlayerColor.red,
        PlayerColor.blue,
      ];
      for (final p in players) {
        game.makeMove(3, p);
      }

      final column = cpu.chooseColumn(game);
      expect(column, isNotNull);
      expect(game.findAvailableRow(column!), isNotNull);
    });

    test('CPU prefers center column on empty board', () {
      final game = ConnectFourGame();
      final column = cpu.chooseColumn(game);
      // On an empty board the CPU should pick a valid central column.
      expect(column, isNotNull);
      final chosen = column!;
      expect(chosen, greaterThanOrEqualTo(2));
      expect(chosen, lessThanOrEqualTo(4));
    });

    test('CPU returns null when board is full', () {
      final game = ConnectFourGame();
      // Fill the whole board with a draw pattern.
      const seq = [
        PlayerColor.red,
        PlayerColor.red,
        PlayerColor.blue,
        PlayerColor.blue,
      ];
      for (var column = 0; column < 7; column++) {
        for (var row = 0; row < 6; row++) {
          game.makeMove(column, seq[(row + 2 * column) % 4]);
        }
      }

      final column = cpu.chooseColumn(game);
      expect(column, isNull);
    });
  });
}
