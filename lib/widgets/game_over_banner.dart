import 'package:material_ui/material_ui.dart';
import 'package:connect4/theme/game_theme.dart';

/// Banner exibido ao término da partida com a mensagem e ação de nova partida.
class GameOverBanner extends StatelessWidget {
  const GameOverBanner({
    super.key,
    required this.message,
    required this.onPlayAgain,
  });

  final String message;
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context) {
    final colors = context.gameColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.accent, width: 1.5),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onPlayAgain,
            style: FilledButton.styleFrom(
              backgroundColor: colors.accent,
              foregroundColor: colors.headerBackground,
              minimumSize: const Size(double.infinity, 44),
            ),
            icon: const Icon(Icons.replay, size: 20),
            label: const Text('Nova partida'),
          ),
        ],
      ),
    );
  }
}
