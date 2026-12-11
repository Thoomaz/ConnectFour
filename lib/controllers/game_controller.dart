import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:connect4/models/cell_state.dart';
import 'package:connect4/models/player_color.dart';
import 'package:connect4/game/connect_four_game.dart';
import 'package:connect4/game/cpu_player.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Estado central da partida Lig 4: tabuleiro, turno, placar e CPU.
///
/// Toda a lógica de jogo vive em [ConnectFourGame]; este controller apenas
/// orquestra turnos, CPU, placar e persistência, expondo estado para a UI.
class GameController extends ChangeNotifier {
  GameController({
    ConnectFourGame? game,
    CpuPlayer? cpu,
    this.cpuDelay = const Duration(milliseconds: 350),
    this.cpuThinkTime = const Duration(milliseconds: 450),
    bool autoLoadScores = true,
  }) : _game = game ?? ConnectFourGame(),
       _cpu = cpu ?? CpuPlayer() {
    if (autoLoadScores) {
      _loadScores();
    }
  }

  final ConnectFourGame _game;
  final CpuPlayer _cpu;
  final Duration cpuDelay;
  final Duration cpuThinkTime;

  int _humanScore = 0;
  int _cpuScore = 0;

  bool _cpuThinking = false;
  Timer? _cpuTimer;
  bool _disposed = false;
  bool _scoreCounted = false;
  int _generation = 0;
  int _scoresVersion = 0;
  Future<void> _pendingScoreSave = Future<void>.value();

  static const String _humanScoreKey = 'humanScore';
  static const String _cpuScoreKey = 'cpuScore';

  /// Placar de vitórias do humano (vermelho).
  int get humanScore => _humanScore;

  /// Placar de vitórias da CPU (azul).
  int get cpuScore => _cpuScore;

  /// Jogador da vez.
  PlayerColor get currentPlayer => _game.currentPlayer;

  /// Vencedor, se a partida terminou com vitória.
  PlayerColor? get winner => _game.winner;

  /// Indica se a partida terminou (vitória ou empate).
  bool get isGameOver => _game.isGameOver;

  /// Indica se a partida terminou empatada.
  bool get isDraw => _game.isDraw;

  /// Indica se a CPU está processando a jogada.
  bool get cpuThinking => _cpuThinking;

  /// Indica se o humano pode jogar agora.
  bool get canHumanPlay =>
      !_disposed &&
      !_cpuThinking &&
      !_game.isGameOver &&
      _game.currentPlayer == PlayerColor.red;

  /// Cópia do tabuleiro para leitura da UI.
  List<List<CellState>> get board => _game.board;

  /// Carrega o placar persistido ao abrir o aplicativo.
  Future<void> _loadScores() async {
    final version = _scoresVersion;
    try {
      final prefs = await SharedPreferences.getInstance();
      // Um placar zerado enquanto o carregamento estava em andamento vence:
      // não sobrescreve os zeros com valores antigos.
      if (version != _scoresVersion) return;
      _humanScore = prefs.getInt(_humanScoreKey) ?? 0;
      _cpuScore = prefs.getInt(_cpuScoreKey) ?? 0;
      _notify();
    } catch (_) {
      // Persistência indisponível: mantém o placar em memória (ex.: testes).
    }
  }

  /// Persiste o placar localmente.
  ///
  /// As gravações são encadeadas para que uma operação lenta não sobrescreva
  /// um placar mais recente (por exemplo, o zeramento do placar).
  Future<void> _saveScores() {
    final humanScore = _humanScore;
    final cpuScore = _cpuScore;
    final save = _pendingScoreSave.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt(_humanScoreKey, humanScore);
        await prefs.setInt(_cpuScoreKey, cpuScore);
      } catch (_) {
        // Persistência indisponível: ignora sem quebrar a partida.
      }
    });
    _pendingScoreSave = save;
    return save;
  }

  /// Jogada humana na coluna informada (0-based).
  /// Retorna `true` se a jogada foi válida.
  Future<bool> humanMove(int columnZeroBased) async {
    if (!canHumanPlay) return false;

    final madeMove = _game.makeMove(columnZeroBased, PlayerColor.red);
    if (!madeMove) return false;

    _notify();

    if (_game.isGameOver) {
      await _handleGameEnd();
      return true;
    }

    _scheduleCpuMove();
    return true;
  }

  /// Agenda a jogada da CPU após um breve atraso.
  void _scheduleCpuMove() {
    _cpuTimer?.cancel();
    final generation = _generation;
    _cpuTimer = Timer(cpuDelay, () => _cpuMove(generation));
  }

  /// Executa a jogada da CPU para a geração informada.
  ///
  /// [generation] identifica a partida atual; se uma nova partida começou
  /// durante a espera, o callback é ignorado para não atualizar um jogo antigo.
  Future<void> _cpuMove(int generation) async {
    if (_disposed || generation != _generation) return;
    if (_game.isGameOver) return;
    if (_game.currentPlayer != PlayerColor.blue) return;

    _cpuThinking = true;
    _notify();

    await Future<void>.delayed(cpuThinkTime);
    if (_disposed || generation != _generation) return;

    // Revalida o estado, pois a partida pode ter mudado durante a espera.
    if (_game.isGameOver || _game.currentPlayer != PlayerColor.blue) {
      _cpuThinking = false;
      _notify();
      return;
    }

    final column = _cpu.chooseColumn(_game);
    if (column != null) {
      _game.makeMove(column, PlayerColor.blue);
    }

    _cpuThinking = false;
    _notify();

    if (_game.isGameOver) {
      await _handleGameEnd();
    }
  }

  /// Atualiza o placar uma única vez ao término da partida.
  Future<void> _handleGameEnd() async {
    if (_scoreCounted) return;
    _scoreCounted = true;

    if (_game.winner == PlayerColor.red) {
      _humanScore++;
    } else if (_game.winner == PlayerColor.blue) {
      _cpuScore++;
    }
    // Empate não altera o placar.
    await _saveScores();
    _notify();
  }

  /// Inicia uma nova partida: limpa o tabuleiro e o humano começa.
  /// O placar é preservado.
  void newGame() {
    _prepareNewGame();
    _notify();
  }

  /// Inicia uma nova partida e zera o placar de ambos os jogadores.
  ///
  /// O placar zerado é persistido localmente para continuar zerado na próxima
  /// abertura do aplicativo. Timers pendentes da CPU são invalidados.
  Future<void> resetScores() async {
    _prepareNewGame();
    _humanScore = 0;
    _cpuScore = 0;
    _scoresVersion++;
    _notify();
    await _saveScores();
  }

  /// Prepara o estado comum a uma nova partida, preservando o placar.
  void _prepareNewGame() {
    _cpuTimer?.cancel();
    _cpuTimer = null;
    _generation++;
    _game.reset();
    _cpuThinking = false;
    _scoreCounted = false;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _cpuTimer?.cancel();
    _cpuTimer = null;
    super.dispose();
  }
}
