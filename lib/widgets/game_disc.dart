import 'package:material_ui/material_ui.dart';
import 'package:connect4/models/cell_state.dart';
import 'package:connect4/theme/game_theme.dart';

/// Disco circular usado tanto no tabuleiro quanto nos indicadores.
///
/// Desenha uma célula vazia ou uma ficha vermelha/azul com um anel interno,
/// seguindo o visual das referências.
class GameDisc extends StatelessWidget {
  const GameDisc({
    super.key,
    required this.state,
    this.size,
    this.showRing = true,
  });

  final CellState state;
  final double? size;
  final bool showRing;

  @override
  Widget build(BuildContext context) {
    final colors = context.gameColors;

    final Color fill;
    final Color? inner;
    switch (state) {
      case CellState.empty:
        fill = colors.emptyCell;
        inner = null;
      case CellState.red:
        fill = colors.redDisc;
        inner = colors.redDiscInner;
      case CellState.blue:
        fill = colors.blueDisc;
        inner = colors.blueDiscInner;
    }

    final disc = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
      child: (inner != null && showRing)
          ? Padding(
              padding: const EdgeInsets.all(5),
              child: Container(
                decoration: BoxDecoration(
                  color: inner,
                  shape: BoxShape.circle,
                  border: Border.all(color: fill, width: 3),
                ),
              ),
            )
          : null,
    );

    return disc;
  }
}
