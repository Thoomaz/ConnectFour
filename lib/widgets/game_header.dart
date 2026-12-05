import 'package:material_ui/material_ui.dart';
import 'package:connect4/theme/game_theme.dart';

/// Cabeçalho do aplicativo com rótulo, título e os quatro discos decorativos.
class GameHeader extends StatelessWidget {
  const GameHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.gameColors;

    return Container(
      width: double.infinity,
      color: colors.headerBackground,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SOLO / VS. MÁQUINA',
                      style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 2.0,
                        fontWeight: FontWeight.w600,
                        color: colors.headerLabel,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Connect 4',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: colors.title,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
              const _DiscCluster(),
            ],
          ),
        ],
      ),
    );
  }
}

/// Agrupamento decorativo de quatro discos (vermelho/azul) do cabeçalho.
class _DiscCluster extends StatelessWidget {
  const _DiscCluster();

  @override
  Widget build(BuildContext context) {
    final colors = context.gameColors;

    Widget dot(Color color) => Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              dot(colors.redDisc),
              const SizedBox(width: 6),
              dot(colors.blueDisc),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              dot(colors.blueDisc),
              const SizedBox(width: 6),
              dot(colors.redDisc),
            ],
          ),
        ],
      ),
    );
  }
}
