import 'package:material_ui/material_ui.dart';
import 'package:connect4/theme/game_theme.dart';

/// Cartão que indica de quem é o turno, com um selo de status à direita.
class TurnIndicator extends StatelessWidget {
  const TurnIndicator({
    super.key,
    required this.isHumanTurn,
    required this.isGameOver,
    required this.cpuThinking,
  });

  final bool isHumanTurn;
  final bool isGameOver;
  final bool cpuThinking;

  @override
  Widget build(BuildContext context) {
    final colors = context.gameColors;

    final String title;
    final String subtitle;
    final String badge;
    final Color dotColor;

    if (isGameOver) {
      title = 'Partida encerrada';
      subtitle = 'Inicie uma nova partida para jogar novamente.';
      badge = 'FIM';
      dotColor = colors.textMuted;
    } else if (isHumanTurn) {
      title = 'Sua vez';
      subtitle = 'Toque em uma coluna para jogar.';
      badge = 'INÍCIO';
      dotColor = colors.redDisc;
    } else {
      title = cpuThinking ? 'Máquina pensando' : 'Vez da máquina';
      subtitle = 'Aguarde a jogada da máquina.';
      badge = 'VEZ';
      dotColor = colors.blueDisc;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.cardBorder.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: colors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: colors.accent.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              badge,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
                color: colors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
