import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:connect4/controllers/game_controller.dart';
import 'package:connect4/models/player_color.dart';
import 'package:connect4/theme/game_theme.dart';
import 'package:connect4/widgets/game_board.dart';
import 'package:connect4/widgets/game_header.dart';
import 'package:connect4/widgets/game_over_banner.dart';
import 'package:connect4/widgets/score_board.dart';
import 'package:connect4/widgets/turn_indicator.dart';

/// Tela principal do jogo Lig 4 (Connect 4).
class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  static const double _maxContentWidth = 520;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final colors = context.gameColors;

    return Scaffold(
      backgroundColor: colors.pageBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const GameHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: _maxContentWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _SectionLabel('PLACAR'),
                        const SizedBox(height: 10),
                        ScoreBoard(
                          humanScore: controller.humanScore,
                          cpuScore: controller.cpuScore,
                        ),
                        const SizedBox(height: 14),
                        if (controller.isGameOver)
                          GameOverBanner(
                            message: _gameOverMessage(controller),
                            onPlayAgain: controller.newGame,
                          )
                        else
                          TurnIndicator(
                            isHumanTurn:
                                controller.currentPlayer == PlayerColor.red,
                            isGameOver: false,
                            cpuThinking: controller.cpuThinking,
                          ),
                        const SizedBox(height: 16),
                        GameBoard(
                          board: controller.board,
                          enabled: controller.canHumanPlay,
                          onColumnTap: controller.humanMove,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Alinhe 4 peças para vencer.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: colors.accent,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Divider(color: colors.divider, height: 1),
                        const SizedBox(height: 16),
                        _RestartButton(onPressed: controller.newGame),
                        const SizedBox(height: 4),
                        _ClearScoreButton(onPressed: controller.resetScores),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _gameOverMessage(GameController controller) {
    if (controller.winner == PlayerColor.red) return 'Você venceu!';
    if (controller.winner == PlayerColor.blue) return 'Máquina venceu!';
    return 'Empate!';
  }
}

/// Rótulo de seção com uma linha horizontal, como em "PLACAR ———".
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.gameColors;
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 2.0,
            color: colors.sectionLabel,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Divider(color: colors.divider, height: 1)),
      ],
    );
  }
}

/// Botão secundário "Reiniciar partida".
class _RestartButton extends StatelessWidget {
  const _RestartButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.gameColors;
    return Semantics(
      button: true,
      label: 'Reiniciar partida',
      child: Material(
        color: colors.secondaryButtonBackground,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed,
          child: SizedBox(
            height: 50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.replay,
                  size: 20,
                  color: colors.secondaryButtonForeground,
                ),
                const SizedBox(width: 8),
                Text(
                  'Reiniciar partida',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.secondaryButtonForeground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Botão de texto "Zerar placar".
class _ClearScoreButton extends StatelessWidget {
  const _ClearScoreButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.gameColors;
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: colors.textMuted,
        minimumSize: const Size(double.infinity, 44),
      ),
      child: const Text('Zerar placar'),
    );
  }
}
