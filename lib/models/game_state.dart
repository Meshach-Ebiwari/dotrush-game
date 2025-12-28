import 'dot.dart';

enum GameMode {
  endless,
  timed,
}

enum GameStatus {
  idle,
  playing,
  paused,
  gameOver,
}

class GameState {
  final List<List<Dot?>> grid;
  final int score;
  final int moves;
  final int timeLeft; // in seconds, -1 for endless mode
  final GameMode mode;
  final GameStatus status;
  final List<Dot> selectedDots;
  final int combo;
  final int level;
  final int targetScore;
  
  static const int gridSize = 6;
  
  GameState({
    required this.grid,
    this.score = 0,
    this.moves = 0,
    this.timeLeft = -1,
    this.mode = GameMode.endless,
    this.status = GameStatus.idle,
    this.selectedDots = const [],
    this.combo = 0,
    this.level = 1,
    this.targetScore = 1000,
  });
  
  // Create initial game state with empty grid
  factory GameState.initial({GameMode mode = GameMode.endless}) {
    return GameState(
      grid: List.generate(
        gridSize,
        (row) => List.generate(gridSize, (col) => null),
      ),
      mode: mode,
      timeLeft: mode == GameMode.timed ? 60 : -1, // 60 seconds for timed mode
    );
  }
  
  // Create a copy with modified properties
  GameState copyWith({
    List<List<Dot?>>? grid,
    int? score,
    int? moves,
    int? timeLeft,
    GameMode? mode,
    GameStatus? status,
    List<Dot>? selectedDots,
    int? combo,
    int? level,
    int? targetScore,
  }) {
    return GameState(
      grid: grid ?? this.grid.map((row) => List<Dot?>.from(row)).toList(),
      score: score ?? this.score,
      moves: moves ?? this.moves,
      timeLeft: timeLeft ?? this.timeLeft,
      mode: mode ?? this.mode,
      status: status ?? this.status,
      selectedDots: selectedDots ?? List<Dot>.from(this.selectedDots),
      combo: combo ?? this.combo,
      level: level ?? this.level,
      targetScore: targetScore ?? this.targetScore,
    );
  }
  
  // Get dot at specific position
  Dot? getDot(int row, int col) {
    if (row < 0 || row >= gridSize || col < 0 || col >= gridSize) {
      return null;
    }
    return grid[row][col];
  }
  
  // Set dot at specific position
  GameState setDot(int row, int col, Dot? dot) {
    final newGrid = grid.map((row) => List<Dot?>.from(row)).toList();
    newGrid[row][col] = dot;
    return copyWith(grid: newGrid);
  }
  
  // Check if game is over
  bool get isGameOver {
    return status == GameStatus.gameOver ||
           (mode == GameMode.timed && timeLeft <= 0);
  }
  
  // Check if level is completed
  bool get isLevelCompleted {
    return score >= targetScore;
  }
  
  // Get score multiplier based on combo
  int get scoreMultiplier {
    if (combo <= 1) return 1;
    if (combo <= 3) return 2;
    if (combo <= 5) return 3;
    return 4; // Max multiplier
  }
  
  @override
  String toString() {
    return 'GameState(score: $score, moves: $moves, status: $status, combo: $combo)';
  }
}