import 'package:material_ui/material_ui.dart';
import 'package:connect4/models/cell_state.dart';
import 'package:connect4/theme/game_theme.dart';

import 'game_disc.dart';

/// Tabuleiro 7x6 responsivo com numeração das colunas e área de toque.
class GameBoard extends StatelessWidget {
  const GameBoard({
    super.key,
    required this.board,
    required this.onColumnTap,
    required this.enabled,
  });

  /// Matriz [linha][coluna]; a linha 0 é o topo.
  final List<List<CellState>> board;
  final ValueChanged<int> onColumnTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.gameColors;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: colors.boardBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ColumnNumbers(enabled: enabled),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(7, (column) {
              return Expanded(
                child: Semantics(
                  button: enabled,
                  label: 'Coluna ${column + 1}',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: enabled ? () => onColumnTap(column) : null,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(6, (row) {
                        return AspectRatio(
                          aspectRatio: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: GameDisc(state: board[row][column]),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _ColumnNumbers extends StatelessWidget {
  const _ColumnNumbers({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.gameColors;

    return Row(
      children: List.generate(7, (column) {
        return Expanded(
          child: Center(
            child: Text(
              '${column + 1}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: colors.sectionLabel,
              ),
            ),
          ),
        );
      }),
    );
  }
}
