import 'player_color.dart';

/// Estado de cada célula do tabuleiro.
enum CellState { empty, red, blue }

extension CellStateExtension on CellState {
  bool get isEmpty => this == CellState.empty;

  /// Converte o estado para a cor do jogador, ou `null` se vazia.
  PlayerColor? get playerColor {
    switch (this) {
      case CellState.empty:
        return null;
      case CellState.red:
        return PlayerColor.red;
      case CellState.blue:
        return PlayerColor.blue;
    }
  }
}

/// Cria o estado da célula a partir de um jogador.
CellState cellStateFromPlayer(PlayerColor player) {
  switch (player) {
    case PlayerColor.red:
      return CellState.red;
    case PlayerColor.blue:
      return CellState.blue;
  }
}
