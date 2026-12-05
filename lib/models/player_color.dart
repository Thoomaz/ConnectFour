/// Representa as cores dos jogadores no jogo.
enum PlayerColor { red, blue }

extension PlayerColorExtension on PlayerColor {
  /// Nome legível usado na interface.
  String get label {
    switch (this) {
      case PlayerColor.red:
        return 'Você';
      case PlayerColor.blue:
        return 'Máquina';
    }
  }

  /// Indica se este é o jogador humano.
  bool get isHuman => this == PlayerColor.red;
}
