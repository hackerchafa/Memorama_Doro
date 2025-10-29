enum Difficulty { easy, normal, hard }

enum ModeType { solo, twoPlayers, trap }

class GameModeModel {
  final ModeType type;
  final Difficulty difficulty;
  final int rows;
  final int cols;
  final Duration? globalTimeLimit; // null when no global limit
  final Duration perTurnLimit; // used for two-player modes

  const GameModeModel({
    required this.type,
    required this.difficulty,
    required this.rows,
    required this.cols,
    this.globalTimeLimit,
    required this.perTurnLimit,
  });

  // factory presets
  static GameModeModel solo(Difficulty d) {
    switch (d) {
      case Difficulty.easy:
        return GameModeModel(type: ModeType.solo, difficulty: d, rows: 2, cols: 4, globalTimeLimit: Duration(seconds: 90), perTurnLimit: Duration.zero);
      case Difficulty.normal:
        return GameModeModel(type: ModeType.solo, difficulty: d, rows: 3, cols: 4, globalTimeLimit: Duration(seconds: 120), perTurnLimit: Duration.zero);
      case Difficulty.hard:
        return GameModeModel(type: ModeType.solo, difficulty: d, rows: 4, cols: 4, globalTimeLimit: Duration(seconds: 180), perTurnLimit: Duration.zero);
    }
  }

  static GameModeModel twoPlayers(Difficulty d) {
    switch (d) {
      case Difficulty.easy:
        return GameModeModel(type: ModeType.twoPlayers, difficulty: d, rows: 2, cols: 4, globalTimeLimit: null, perTurnLimit: Duration(seconds: 10));
      case Difficulty.normal:
        return GameModeModel(type: ModeType.twoPlayers, difficulty: d, rows: 3, cols: 4, globalTimeLimit: null, perTurnLimit: Duration(seconds: 10));
      case Difficulty.hard:
        return GameModeModel(type: ModeType.twoPlayers, difficulty: d, rows: 4, cols: 4, globalTimeLimit: null, perTurnLimit: Duration(seconds: 10));
    }
  }

  static GameModeModel trap(Difficulty d) {
    // Trap modes reuse solo config but type is trap
    final base = GameModeModel.solo(d);
    return GameModeModel(type: ModeType.trap, difficulty: d, rows: base.rows, cols: base.cols, globalTimeLimit: base.globalTimeLimit, perTurnLimit: Duration.zero);
  }
}
