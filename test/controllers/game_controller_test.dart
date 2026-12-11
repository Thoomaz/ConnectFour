import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connect4/controllers/game_controller.dart';
import 'package:connect4/game/connect_four_game.dart';
import 'package:connect4/game/cpu_player.dart';
import 'package:connect4/models/cell_state.dart';
import 'package:connect4/models/player_color.dart';

/// CPU determinística para testes: sempre joga na coluna informada.
class _StubCpu extends CpuPlayer {
  _StubCpu(this.column);

  final int? column;

  @override
  int? chooseColumn(ConnectFourGame game) => column;
}

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 40));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('GameController', () {
    test('inicia com placar zerado e turno do humano', () {
      final controller = GameController(autoLoadScores: false);
      expect(controller.humanScore, 0);
      expect(controller.cpuScore, 0);
      expect(controller.currentPlayer, PlayerColor.red);
      expect(controller.canHumanPlay, isTrue);
      controller.dispose();
    });

    test('jogada válida do humano alterna o turno para a CPU', () async {
      final controller = GameController(
        cpu: _StubCpu(6),
        cpuDelay: Duration.zero,
        cpuThinkTime: Duration.zero,
        autoLoadScores: false,
      );

      final ok = await controller.humanMove(0);
      expect(ok, isTrue);
      // Imediatamente após a jogada, é a vez da máquina.
      expect(controller.currentPlayer, PlayerColor.blue);
      controller.dispose();
      await _settle();
    });

    test('jogada inválida não altera o turno', () async {
      final controller = GameController(autoLoadScores: false);
      final ok = await controller.humanMove(99);
      expect(ok, isFalse);
      expect(controller.currentPlayer, PlayerColor.red);
      controller.dispose();
    });

    test(
      'vitória humana incrementa o placar e não aceita novas jogadas',
      () async {
        // Board onde o vermelho tem 3 em linha e é a vez do humano.
        final game = ConnectFourGame();
        game.makeMove(0, PlayerColor.red);
        game.makeMove(6, PlayerColor.blue);
        game.makeMove(1, PlayerColor.red);
        game.makeMove(6, PlayerColor.blue);
        game.makeMove(2, PlayerColor.red);
        game.makeMove(6, PlayerColor.blue);

        final controller = GameController(
          game: game,
          cpu: _StubCpu(5),
          cpuDelay: Duration.zero,
          cpuThinkTime: Duration.zero,
          autoLoadScores: false,
        );

        final ok = await controller.humanMove(3);
        expect(ok, isTrue);
        expect(controller.winner, PlayerColor.red);
        expect(controller.isGameOver, isTrue);
        expect(controller.humanScore, 1);
        expect(controller.cpuScore, 0);

        // Nova jogada é rejeitada após o fim.
        final after = await controller.humanMove(4);
        expect(after, isFalse);
        expect(controller.humanScore, 1);

        controller.dispose();
        await _settle();
      },
    );

    test('CPU vence e incrementa o placar da máquina', () async {
      // Vermelho joga sem bloquear e sem vencer; azul tem 3 em linha.
      final game = ConnectFourGame();
      game.makeMove(0, PlayerColor.blue);
      game.makeMove(5, PlayerColor.red);
      game.makeMove(1, PlayerColor.blue);
      game.makeMove(6, PlayerColor.red);
      game.makeMove(2, PlayerColor.blue);
      // Agora é a vez do vermelho; azul tem 3 em linha (0,1,2).

      final controller = GameController(
        game: game,
        cpuDelay: Duration.zero,
        cpuThinkTime: Duration.zero,
        autoLoadScores: false,
      );

      await controller.humanMove(4);
      await _settle();

      expect(controller.winner, PlayerColor.blue);
      expect(controller.cpuScore, 1);
      expect(controller.humanScore, 0);

      controller.dispose();
    });

    test('newGame limpa o tabuleiro sem zerar o placar', () async {
      final game = ConnectFourGame();
      game.makeMove(0, PlayerColor.red);
      game.makeMove(6, PlayerColor.blue);
      game.makeMove(1, PlayerColor.red);
      game.makeMove(6, PlayerColor.blue);
      game.makeMove(2, PlayerColor.red);
      game.makeMove(6, PlayerColor.blue);

      final controller = GameController(
        game: game,
        cpu: _StubCpu(5),
        cpuDelay: Duration.zero,
        cpuThinkTime: Duration.zero,
        autoLoadScores: false,
      );

      await controller.humanMove(3); // vitória humana -> placar 1
      expect(controller.humanScore, 1);

      controller.newGame();

      expect(controller.humanScore, 1, reason: 'placar preservado');
      expect(controller.cpuScore, 0);
      expect(controller.currentPlayer, PlayerColor.red);
      expect(controller.isGameOver, isFalse);
      for (var row = 0; row < 6; row++) {
        for (var column = 0; column < 7; column++) {
          expect(controller.board[row][column].isEmpty, isTrue);
        }
      }

      controller.dispose();
      await _settle();
    });

    test('resetScores zera o placar, reinicia e persiste os zeros', () async {
      final game = ConnectFourGame();
      game.makeMove(0, PlayerColor.red);
      game.makeMove(6, PlayerColor.blue);
      game.makeMove(1, PlayerColor.red);
      game.makeMove(6, PlayerColor.blue);
      game.makeMove(2, PlayerColor.red);
      game.makeMove(6, PlayerColor.blue);

      final controller = GameController(
        game: game,
        cpu: _StubCpu(5),
        cpuDelay: Duration.zero,
        cpuThinkTime: Duration.zero,
        autoLoadScores: false,
      );

      await controller.humanMove(3); // vitória humana -> placar 1
      expect(controller.humanScore, 1);

      await controller.resetScores();

      expect(controller.humanScore, 0);
      expect(controller.cpuScore, 0);
      expect(controller.currentPlayer, PlayerColor.red);
      expect(controller.isGameOver, isFalse);
      for (var row = 0; row < 6; row++) {
        for (var column = 0; column < 7; column++) {
          expect(controller.board[row][column].isEmpty, isTrue);
        }
      }

      // Um novo controller restaura o placar persistido, que deve estar zerado.
      controller.dispose();
      final reloaded = GameController();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(reloaded.humanScore, 0);
      expect(reloaded.cpuScore, 0);
      reloaded.dispose();
    });

    test('resetScores invalida callback pendente da CPU', () async {
      final controller = GameController(
        cpu: _StubCpu(0),
        cpuDelay: const Duration(milliseconds: 20),
        cpuThinkTime: Duration.zero,
        autoLoadScores: false,
      );

      await controller.humanMove(0);
      expect(controller.currentPlayer, PlayerColor.blue);

      await controller.resetScores();
      await Future<void>.delayed(const Duration(milliseconds: 80));

      expect(controller.currentPlayer, PlayerColor.red);
      expect(controller.cpuThinking, isFalse);
      for (var row = 0; row < 6; row++) {
        for (var column = 0; column < 7; column++) {
          expect(controller.board[row][column].isEmpty, isTrue);
        }
      }

      controller.dispose();
    });

    test('placar é restaurado da persistência', () async {
      SharedPreferences.setMockInitialValues({'humanScore': 3, 'cpuScore': 2});

      final controller = GameController();
      // Aguarda o carregamento assíncrono.
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(controller.humanScore, 3);
      expect(controller.cpuScore, 2);
      controller.dispose();
    });
  });
}
