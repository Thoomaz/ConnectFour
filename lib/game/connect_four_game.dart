import 'package:connect4/models/cell_state.dart';
import 'package:connect4/models/player_color.dart';

/// Regras puras do jogo Lig 4 (Connect 4).
///
/// Representa o estado do tabuleiro de 6 linhas por 7 colunas.
/// A linha 5 é a inferior; a linha 0 é a superior.
/// Não depende do Flutter; toda a lógica de jogo vive aqui para ser testável.
class ConnectFourGame {
  static const int _rowCount = 6;
  static const int _columnCount = 7;
  static const int _winLength = 4;

  /// Matriz lógica do tabuleiro [linha][coluna].
  final List<List<CellState>> _board = List.generate(
    _rowCount,
    (_) => List.filled(_columnCount, CellState.empty),
  );

  /// Jogador que fará a próxima jogada. Começa com vermelho (humano).
  PlayerColor currentPlayer = PlayerColor.red;

  /// Vencedor da partida, se houver.
  PlayerColor? winner;

  /// Indica se a partida já terminou (vitória ou empate).
  bool get isGameOver => winner != null || isDraw;

  /// Indica se todas as 42 posições estão preenchidas sem vencedor.
  bool get isDraw {
    if (winner != null) return false;
    return _board.every((row) => row.every((cell) => !cell.isEmpty));
  }

  /// Encontra a linha mais baixa disponível na coluna informada.
  /// Retorna `null` se a coluna estiver cheia.
  int? findAvailableRow(int column) {
    if (!_isValidColumn(column)) return null;
    for (var row = _rowCount - 1; row >= 0; row--) {
      if (_board[row][column].isEmpty) return row;
    }
    return null;
  }

  /// Executa uma jogada na coluna para o jogador informado.
  /// Retorna `true` se a jogada foi válida e aplicada.
  /// Retorna `false` se a coluna for inválida, estiver cheia,
  /// ou a partida já tiver terminado.
  bool makeMove(int column, PlayerColor player) {
    if (isGameOver) return false;
    if (!_isValidColumn(column)) return false;

    final row = findAvailableRow(column);
    if (row == null) return false;

    _board[row][column] = cellStateFromPlayer(player);

    if (_checkWinner(row, column, player)) {
      winner = player;
    }

    // Alterna o turno apenas se a partida não terminou.
    if (!isGameOver) {
      currentPlayer = player == PlayerColor.red
          ? PlayerColor.blue
          : PlayerColor.red;
    }

    return true;
  }

  /// Reinicia o tabuleiro, o turno e o vencedor.
  void reset() {
    for (var row = 0; row < _rowCount; row++) {
      for (var column = 0; column < _columnCount; column++) {
        _board[row][column] = CellState.empty;
      }
    }
    currentPlayer = PlayerColor.red;
    winner = null;
  }

  /// Retorna uma cópia imutável do estado do tabuleiro para leitura.
  List<List<CellState>> get board => _board
      .map((row) => List<CellState>.unmodifiable(row))
      .toList(growable: false);

  bool _isValidColumn(int column) => column >= 0 && column < _columnCount;

  /// Verifica se o jogador venceu a partir da posição (row, column).
  bool _checkWinner(int row, int column, PlayerColor player) {
    final directions = const [
      (0, 1), // horizontal
      (1, 0), // vertical
      (1, 1), // diagonal descendente
      (1, -1), // diagonal ascendente
    ];

    for (final direction in directions) {
      final count =
          1 +
          _countConsecutive(row, column, direction.$1, direction.$2, player) +
          _countConsecutive(row, column, -direction.$1, -direction.$2, player);
      if (count >= _winLength) return true;
    }
    return false;
  }

  /// Conta fichas consecutivas na mesma direção a partir da posição inicial,
  /// sem contar a própria posição inicial.
  int _countConsecutive(
    int row,
    int column,
    int rowStep,
    int columnStep,
    PlayerColor player,
  ) {
    var count = 0;
    var currentRow = row + rowStep;
    var currentColumn = column + columnStep;

    while (_isInside(currentRow, currentColumn) &&
        _board[currentRow][currentColumn] == cellStateFromPlayer(player)) {
      count++;
      currentRow += rowStep;
      currentColumn += columnStep;
    }

    return count;
  }

  bool _isInside(int row, int column) =>
      row >= 0 && row < _rowCount && column >= 0 && column < _columnCount;

  /// Cria uma cópia profunda do jogo, incluindo tabuleiro, turno e vencedor.
  /// Útil para simulações de minimax sem afetar o estado real.
  ConnectFourGame clone() {
    final clone = ConnectFourGame();
    clone.currentPlayer = currentPlayer;
    clone.winner = winner;
    for (var row = 0; row < _rowCount; row++) {
      for (var column = 0; column < _columnCount; column++) {
        clone._board[row][column] = _board[row][column];
      }
    }
    return clone;
  }
}
