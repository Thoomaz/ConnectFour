import 'package:material_ui/material_ui.dart';
import 'package:connect4/models/cell_state.dart';
import 'package:connect4/theme/game_theme.dart';

import 'game_disc.dart';

/// Cartão do placar com as vitórias do humano e da CPU.
class ScoreBoard extends StatelessWidget {
  const ScoreBoard({
    super.key,
    required this.humanScore,
    required this.cpuScore,
  });

  final int humanScore;
  final int cpuScore;

  @override
  Widget build(BuildContext context) {
    final colors = context.gameColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.cardBorder, width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ScoreEntry(
              label: 'Você',
              score: humanScore,
              state: CellState.red,
            ),
          ),
          Container(width: 1, height: 44, color: colors.divider),
          Expanded(
            child: _ScoreEntry(
              label: 'Máquina',
              score: cpuScore,
              state: CellState.blue,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreEntry extends StatelessWidget {
  const _ScoreEntry({
    required this.label,
    required this.score,
    required this.state,
  });

  final String label;
  final int score;
  final CellState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.gameColors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GameDisc(state: state, size: 34),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            Text(
              '$score',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                height: 1.0,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
