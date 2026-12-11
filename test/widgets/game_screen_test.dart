import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connect4/controllers/game_controller.dart';
import 'package:connect4/game/connect_four_game.dart';
import 'package:connect4/game/cpu_player.dart';
import 'package:connect4/models/cell_state.dart';
import 'package:connect4/models/player_color.dart';
import 'package:connect4/screens/game_screen.dart';
import 'package:connect4/theme/game_theme.dart';
import 'package:connect4/widgets/game_board.dart';
import 'package:connect4/widgets/score_board.dart';

/// CPU que sempre joga em uma coluna fixa (ou nula).
class _StubCpu extends CpuPlayer {
  _StubCpu(this.column);
  final int? column;

  @override
  int? chooseColumn(ConnectFourGame game) => column;
}

Future<void> _pumpScreen(WidgetTester tester, GameController controller) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<GameController>.value(
      value: controller,
      child: MaterialApp(theme: AppTheme.light(), home: const GameScreen()),
    ),
  );
  await tester.pump();
}

/// Toca na coluna informada (0-based) do tabuleiro.
Future<void> _tapColumn(WidgetTester tester, int column) async {
  final rect = tester.getRect(find.byType(GameBoard));
  final innerLeft = rect.left + 12;
  final innerWidth = rect.width - 24;
  final x = innerLeft + innerWidth * (column + 0.5) / 7;
  final y = rect.bottom - 40;
  await tester.tapAt(Offset(x, y));
  await tester.pump();
}

/// Constrói um jogo onde o vermelho tem 3 em linha e é a vez do humano.
ConnectFourGame _humanNearWin() {
  final game = ConnectFourGame();
  game.makeMove(0, PlayerColor.red);
  game.makeMove(6, PlayerColor.blue);
  game.makeMove(1, PlayerColor.red);
  game.makeMove(6, PlayerColor.blue);
  game.makeMove(2, PlayerColor.red);
  game.makeMove(6, PlayerColor.blue);
  return game;
}

/// Constrói um jogo completamente preenchido e empatado.
ConnectFourGame _fullDraw() {
  final game = ConnectFourGame();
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
  return game;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  void usePhoneSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(400, 940);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('renderiza cabeçalho e placar inicial zerado', (tester) async {
    usePhoneSize(tester);
    final controller = GameController(autoLoadScores: false);
    await _pumpScreen(tester, controller);

    expect(find.text('SOLO / VS. MÁQUINA'), findsOneWidget);
    expect(find.text('Connect 4'), findsOneWidget);
    expect(find.text('Você'), findsOneWidget);
    expect(find.text('Máquina'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(ScoreBoard), matching: find.text('0')),
      findsNWidgets(2),
    );
    expect(find.text('Sua vez'), findsOneWidget);

    controller.dispose();
  });

  testWidgets('primeira jogada humana muda o indicador de turno', (
    tester,
  ) async {
    usePhoneSize(tester);
    final controller = GameController(
      cpu: _StubCpu(6),
      // Evita que a CPU jogue durante o teste.
      cpuDelay: const Duration(minutes: 5),
      autoLoadScores: false,
    );
    await _pumpScreen(tester, controller);

    await _tapColumn(tester, 0);

    expect(find.text('Vez da máquina'), findsOneWidget);
    expect(find.text('Sua vez'), findsNothing);

    controller.dispose();
  });

  testWidgets('botão Zerar placar reinicia e zera o placar', (tester) async {
    usePhoneSize(tester);
    final controller = GameController(
      game: _humanNearWin(),
      cpu: _StubCpu(5),
      autoLoadScores: false,
    );
    await _pumpScreen(tester, controller);

    // Vitória para gerar placar = 1.
    await _tapColumn(tester, 3);
    await tester.pump();
    expect(controller.humanScore, 1);

    expect(find.text('Sair da partida'), findsNothing);
    await tester.tap(find.text('Zerar placar'));
    await tester.pump();

    expect(controller.currentPlayer, PlayerColor.red);
    expect(controller.humanScore, 0);
    expect(controller.cpuScore, 0);
    expect(controller.isGameOver, isFalse);
    for (var row = 0; row < 6; row++) {
      for (var column = 0; column < 7; column++) {
        expect(controller.board[row][column], CellState.empty);
      }
    }
    expect(
      find.descendant(of: find.byType(ScoreBoard), matching: find.text('0')),
      findsNWidgets(2),
    );

    controller.dispose();
  });

  testWidgets(
    'vitória exibe o vencedor correto e nova partida preserva placar',
    (tester) async {
      usePhoneSize(tester);
      final controller = GameController(
        game: _humanNearWin(),
        cpu: _StubCpu(5),
        autoLoadScores: false,
      );
      await _pumpScreen(tester, controller);

      await _tapColumn(tester, 3);
      await tester.pump();

      expect(find.text('Você venceu!'), findsOneWidget);

      // Reiniciar partida zera o tabuleiro, mas mantém o placar.
      await tester.tap(find.text('Reiniciar partida'));
      await tester.pump();

      expect(find.text('Você venceu!'), findsNothing);
      expect(find.text('Sua vez'), findsOneWidget);
      expect(controller.humanScore, 1);
      expect(
        find.descendant(of: find.byType(ScoreBoard), matching: find.text('1')),
        findsOneWidget,
      );
      for (var row = 0; row < 6; row++) {
        for (var column = 0; column < 7; column++) {
          expect(controller.board[row][column], CellState.empty);
        }
      }

      controller.dispose();
    },
  );

  testWidgets('empate exibe a mensagem correta', (tester) async {
    usePhoneSize(tester);
    final controller = GameController(
      game: _fullDraw(),
      cpu: _StubCpu(5),
      autoLoadScores: false,
    );
    await _pumpScreen(tester, controller);

    expect(find.text('Empate!'), findsOneWidget);
    expect(controller.isDraw, isTrue);

    controller.dispose();
  });
}
