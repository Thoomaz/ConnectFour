import 'package:connect4/models/cell_state.dart';
import 'package:connect4/models/player_color.dart';
import 'package:connect4/game/connect_four_game.dart';

/// Inteligência artificial da CPU para o Lig 4.
///
/// A CPU (azul) escolhe uma coluna válida seguindo esta ordem de prioridade:
/// 1. Vencer imediatamente, quando houver oportunidade.
/// 2. Bloquear uma vitória imediata do humano (vermelho).
/// 3. Preferir colunas centrais e jogadas que criem ameaças futuras.
///
/// Toda a validação usa a mesma API do jogo (`ConnectFourGame`).
class CpuPlayer {
  /// Profundidade máxima do minimax. Valores maiores tornam a CPU mais forte
  /// mas mais lenta. 4 é um bom equilíbrio para este tabuleiro 7x6.
  static const int _maxDepth = 4;

  /// Coluna preferida (central) como desempate.
  static const int _centerColumn = 3;

  /// Escolhe a melhor coluna para a CPU jogar.
  ///
  /// Retorna `null` se não houver coluna válida (tabuleiro cheio).
  int? chooseColumn(ConnectFourGame game) {
    final bestMove = _bestMove(game, _maxDepth, true);
    final column = bestMove?.$2;
    if (column == null || column < 0) return null;
    return column;
  }

  /// Executa minimax com alfa-beta e retorna [pontuação, coluna].
  /// [maximizing] indica se é a vez da CPU (azul) na simulação.
  (int, int)? _bestMove(
    ConnectFourGame game,
    int depth,
    bool maximizing, {
    int alpha = _minScore,
    int beta = _maxScore,
  }) {
    if (game.isGameOver || depth == 0) {
      return (_evaluate(game), -1);
    }

    int bestScore = maximizing ? _minScore : _maxScore;
    int bestColumn = -1;

    for (var column = 0; column < _columnCount; column++) {
      final row = game.findAvailableRow(column);
      if (row == null) continue;

      // Simula a jogada em um clone para não afetar o jogo real.
      final player = maximizing ? PlayerColor.blue : PlayerColor.red;
      final simulated = game.clone();
      final madeMove = simulated.makeMove(column, player);

      if (!madeMove) continue;

      final score =
          _bestMove(
            simulated,
            depth - 1,
            !maximizing,
            alpha: alpha,
            beta: beta,
          )?.$1 ??
          0;

      if (maximizing) {
        if (score > bestScore) {
          bestScore = score;
          bestColumn = column;
        }
        alpha = alpha > score ? alpha : score;
      } else {
        if (score < bestScore) {
          bestScore = score;
          bestColumn = column;
        }
        beta = beta < score ? beta : score;
      }

      if (beta <= alpha) break;
    }

    return (bestScore, bestColumn);
  }

  /// Avaliação heurística do tabuleiro a favor da CPU (azul).
  int _evaluate(ConnectFourGame game) {
    if (game.winner == PlayerColor.blue) return _maxScore;
    if (game.winner == PlayerColor.red) return _minScore;
    if (game.isDraw) return 0;

    var score = 0;

    // Centro: preferir colunas centrais.
    final centerColumn = _centerColumn;
    var centerCount = 0;
    for (var row = 0; row < _rowCount; row++) {
      if (game.board[row][centerColumn] == CellState.blue) {
        centerCount++;
      }
    }
    score += centerCount * 3;

    // Janelas de 4 células: avaliar ameaças e oportunidades.
    for (var row = 0; row < _rowCount; row++) {
      for (var column = 0; column < _columnCount; column++) {
        for (final dir in _directions) {
          final window = _window(game, row, column, dir.$1, dir.$2);
          if (window != null) {
            score += _scoreWindow(window);
          }
        }
      }
    }

    return score;
  }

  /// Retorna as 4 células da janela começando em (row, column) na direção dada,
  /// ou `null` se a janela sair dos limites.
  List<CellState>? _window(
    ConnectFourGame game,
    int row,
    int column,
    int rowStep,
    int columnStep,
  ) {
    final cells = <CellState>[];
    var r = row;
    var c = column;
    for (var i = 0; i < 4; i++) {
      if (!_isInside(game, r, c)) return null;
      cells.add(game.board[r][c]);
      r += rowStep;
      c += columnStep;
    }
    return cells;
  }

  int _scoreWindow(List<CellState> window) {
    var score = 0;
    final blue = window.where((c) => c == CellState.blue).length;
    final red = window.where((c) => c == CellState.red).length;
    final empty = window.where((c) => c == CellState.empty).length;

    if (blue == 4) {
      score += 100;
    } else if (blue == 3 && empty == 1) {
      score += 50;
    } else if (blue == 2 && empty == 2) {
      score += 10;
    }

    if (red == 4) {
      score -= 100;
    } else if (red == 3 && empty == 1) {
      score -= 80; // Bloqueio é prioritário sobre ataque próprio.
    } else if (red == 2 && empty == 2) {
      score -= 10;
    }

    return score;
  }

  bool _isInside(ConnectFourGame game, int row, int column) {
    return row >= 0 && row < _rowCount && column >= 0 && column < _columnCount;
  }

  static const int _minScore = -100000;
  static const int _maxScore = 100000;

  static const List<(int, int)> _directions = [
    (0, 1), // horizontal
    (1, 0), // vertical
    (1, 1), // diagonal descendente
    (1, -1), // diagonal ascendente
  ];

  static int get _rowCount => 6;
  static int get _columnCount => 7;
}
