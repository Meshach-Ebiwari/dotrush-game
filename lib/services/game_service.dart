import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import '../models/dot.dart';
import '../models/game_state.dart';
import 'sound_service.dart';
import 'score_service.dart';

class GameService extends ChangeNotifier {
  GameState _gameState;
  final SoundService _soundService = SoundService();
  ScoreService? _scoreService;
  Timer? _gameTimer;
  
  GameState get gameState => _gameState;
  
  // Random background selection
  String _currentBackgroundImage = 'assets/images/bg3.jpg';
  final List<String> _backgroundImages = [
    'assets/images/bg3.jpg',
    'assets/images/bg6.png',
  ];
  
  String get currentBackgroundImage => _currentBackgroundImage;
  
  // Game grid (6x6)
  static const int gridSize = 6;
  List<List<Dot?>> _grid = [];
  
  List<List<Dot?>> get grid => _grid;
  
  // Selected dots chain
  List<Dot> _selectedDots = [];
  List<Dot> get selectedDots => _selectedDots;
  
  // Chain connection state
  bool _isDragging = false;
  DotColor? _currentChainColor;
  
  bool get isDragging => _isDragging;
  DotColor? get currentChainColor => _currentChainColor;
  
  // Game state
  int _score = 0;
  int _timeLeft = 60;
  bool _isGameActive = false;
  
  // Combo system state
  int _comboCount = 0;
  int _comboMultiplier = 1;
  DateTime? _lastChainTime;
  static const int comboTimeWindow = 3000;
  
  // Animation state
  bool _isAnimating = false;
  List<ScorePopup> _scorePopups = [];
  List<ComboIndicator> _comboIndicators = [];
  
  int get score => _score;
  int get timeLeft => _timeLeft;
  bool get isGameActive => _isGameActive;
  bool get isAnimating => _isAnimating;
  List<ScorePopup> get scorePopups => _scorePopups;
  int get comboCount => _comboCount;
  int get comboMultiplier => _comboMultiplier;
  List<ComboIndicator> get comboIndicators => _comboIndicators;

  GameService() : _gameState = GameState(
    grid: [],
    score: 0,
    timeLeft: 60,
  ) {
    _initializeGrid();
    _selectRandomBackground();
    // Update _gameState after grid initialization
    _gameState = GameState(
      grid: _grid,
      score: _score,
      timeLeft: _timeLeft,
    );
  }
  
  // Add method to set ScoreService reference
  void setScoreService(ScoreService scoreService) {
    _scoreService = scoreService;
  }
  
  // Add the missing background selection methods
  void _selectRandomBackground() {
    final random = Random();
    _currentBackgroundImage = _backgroundImages[random.nextInt(_backgroundImages.length)];
  }
  
  void selectNewRandomBackground() {
    _selectRandomBackground();
    notifyListeners();
  }
  
  void _initializeGrid() {
    _grid = List.generate(
      gridSize,
      (row) => List.generate(
        gridSize,
        (col) => Dot(
          row: row,
          col: col,
          color: _generateBetterColorPattern(row, col),
        ),
      ),
    );
    notifyListeners();
  }
  
  DotColor _generateBetterColorPattern(int row, int col) {
    final seed = DateTime.now().millisecondsSinceEpoch;
    final random = (seed + row * 7 + col * 13) % 1000;
    
    // Create guaranteed horizontal lines
    if (row == 1 && col >= 1 && col <= 3) return DotColor.red;     // Horizontal red line
    if (row == 3 && col >= 2 && col <= 4) return DotColor.blue;    // Horizontal blue line
    
    // Create guaranteed vertical lines  
    if (col == 1 && row >= 1 && row <= 3) return DotColor.green;   // Vertical green line
    if (col == 4 && row >= 2 && row <= 4) return DotColor.yellow;  // Vertical yellow line
    
    // Create guaranteed diagonal lines
    if ((row == 0 && col == 0) || (row == 1 && col == 1) || (row == 2 && col == 2)) {
      return DotColor.purple; // Diagonal purple line
    }
    if ((row == 2 && col == 5) || (row == 3 && col == 4) || (row == 4 && col == 3)) {
      return DotColor.orange; // Diagonal orange line
    }
    
    // For remaining positions, create clusters that can form lines
    final clusterPatterns = [
    // Additional horizontal potential
    if (row == 0 && col >= 2 && col <= 4) DotColor.red,
    if (row == 4 && col >= 0 && col <= 2) DotColor.blue,
    
    // Additional vertical potential
    if (col == 0 && row >= 3 && row <= 5) DotColor.green,
    if (col == 5 && row >= 0 && row <= 2) DotColor.yellow,
    ];
    
    for (final color in clusterPatterns) {
      if (color != null) return color;
    }
    
    // For other positions, weighted random with line-formation bias
    final lineColors = [DotColor.red, DotColor.blue, DotColor.green, DotColor.yellow];
    final accentColors = [DotColor.purple, DotColor.orange];
    
    // 70% chance for line-forming colors, 30% for accent colors
    if (random % 10 < 7) {
      return lineColors[random % lineColors.length];
    } else {
      return accentColors[random % accentColors.length];
    }
  }
  
  void startGame() {
    _gameState = GameState( // Now this won't cause an error
      grid: _grid,
      score: 0,
      timeLeft: 60,
      status: GameStatus.playing,
      mode: GameMode.timed,
    );
    _score = 0;
    _timeLeft = 60;
    _isGameActive = true;
    _selectedDots.clear();
    _scorePopups.clear();
    
    // Reset combo system
    _comboCount = 0;
    _comboMultiplier = 1;
    _lastChainTime = null;
    _comboIndicators.clear();
    
    _initializeGrid();
    _startTimer();
    notifyListeners();
  }
  
  void _startTimer() {
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isGameActive && _timeLeft > 0) {
        _timeLeft--;
        _gameState = _gameState.copyWith(timeLeft: _timeLeft);
        notifyListeners();
        
        if (_timeLeft <= 0) {
          endGame();
        }
      }
    });
  }

  Future<void> _applyGravity() async {
    bool hasChanges = true;
    
    while (hasChanges) {
      hasChanges = false;
      
      // Check each column from bottom to top
      for (int col = 0; col < gridSize; col++) {
        for (int row = gridSize - 1; row >= 0; row--) {
          if (_grid[row][col] == null) {
            // Find the next dot above
            for (int aboveRow = row - 1; aboveRow >= 0; aboveRow--) {
              if (_grid[aboveRow][col] != null) {
                // Move dot down
                final dot = _grid[aboveRow][col]!;
                _grid[row][col] = dot.copyWith(
                  row: row,
                  isFalling: true,
                );
                _grid[aboveRow][col] = null;
                hasChanges = true;
                break;
              }
            }
          }
        }
      }
      
      if (hasChanges) {
        notifyListeners();
        await Future.delayed(const Duration(milliseconds: 150));
      }
    }
    
    // Clear falling flags
    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        final dot = _grid[row][col];
        if (dot != null && dot.isFalling) {
          _grid[row][col] = dot.copyWith(isFalling: false);
        }
      }
    }
  }
  
  Future<void> _fillEmptySpaces() async {
    for (int col = 0; col < gridSize; col++) {
      for (int row = 0; row < gridSize; row++) {
        if (_grid[row][col] == null) {
          _grid[row][col] = Dot(
            row: row,
            col: col,
            color: DotColor.values[
              (DateTime.now().millisecondsSinceEpoch + row + col) % DotColor.values.length
            ],
            isFalling: true,
          );
        }
      }
    }
    
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 200));
    
    // Clear falling flags
    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        final dot = _grid[row][col];
        if (dot != null && dot.isFalling) {
          _grid[row][col] = dot.copyWith(isFalling: false);
        }
      }
    }
    notifyListeners();
  }

  void pauseGame() {
    _isGameActive = false;
    _gameTimer?.cancel();
    notifyListeners();
  }
  
  void resumeGame() {
    _isGameActive = true;
    _startTimer();
    notifyListeners();
  }
  
  void endGame() {
    _isGameActive = false;
    _isDragging = false;
    _currentChainColor = null;
    _gameTimer?.cancel();
    
    // Update game state to game over
    _gameState = _gameState.copyWith(status: GameStatus.gameOver);
    
    // Save the final score
    if (_scoreService != null) {
      _scoreService!.saveScore(_score);
    }
    
    notifyListeners();
  }
  
  void endChain() {
    if (_selectedDots.length >= 3) {
      // Complete the chain if it has 3 or more dots
      _completeChain();
    } else {
      // Clear selection if chain is too short
      _clearSelection();
    }
  }

  void _clearSelection() {
    if (_selectedDots.isNotEmpty) {
      // Play chain break sound if selection is cleared
      _soundService.playSound(SoundEffect.chainBreak);
      
      // Reset combo if chain is broken without completion
      if (_isDragging) {
        _comboCount = 0;
        _comboMultiplier = 1;
        _lastChainTime = null;
      }
    }
    for (var dot in _selectedDots) {
      dot.isSelected = false;
    }
    _selectedDots.clear();
    _isDragging = false;
    _currentChainColor = null;
    notifyListeners();
  }

  Future<void> _completeChain() async {
    if (_selectedDots.length < 3) return;
    
    // Play completion sound
    _soundService.playSound(SoundEffect.chainComplete);
    
    // Update combo system
    final now = DateTime.now();
    if (_lastChainTime != null && 
        now.difference(_lastChainTime!).inMilliseconds <= comboTimeWindow) {
      _comboCount++;
      _comboMultiplier = 1 + (_comboCount * 0.5).floor();
      
      // Play combo sound for streaks
      if (_comboCount >= 2) {
        _soundService.playSound(SoundEffect.comboMultiplier);
      }
    } else {
      _comboCount = 1;
      _comboMultiplier = 1;
    }
    _lastChainTime = now;
    
    // Calculate score with combo multiplier
    final baseScore = _calculateChainScore(_selectedDots.length);
    final finalScore = (baseScore * _comboMultiplier).round();
    _score += finalScore;
    
    // Add score popup
    _addScorePopup((_selectedDots.first.row as int).toDouble(), (_selectedDots.first.col as int).toDouble(), finalScore);
    
    // Add combo indicator if combo > 1
    if (_comboCount > 1) {
      _addComboIndicator((_selectedDots.first.row as int).toDouble(), (_selectedDots.first.col as int).toDouble(), _comboMultiplier);
    }
    
    // Mark dots for removal with animation
    _isAnimating = true;
    for (var dot in _selectedDots) {
      final gridDot = _grid[dot.row][dot.col];
      if (gridDot != null) {
        _grid[dot.row][dot.col] = gridDot.copyWith(isRemoving: true);
      }
    }
    
    notifyListeners();
    
    // Wait for removal animation
    await Future.delayed(const Duration(milliseconds: 300));
    
    // Remove dots from grid
    for (var dot in _selectedDots) {
      _grid[dot.row][dot.col] = null;
    }
    
    // Clear selection
    _selectedDots.clear();
    _isDragging = false;
    _currentChainColor = null;
    
    // Apply gravity and fill empty spaces
    await _applyGravity();
    await _fillEmptySpaces();
    
    _isAnimating = false;
    notifyListeners();
  }
  
  int _calculateChainScore(int chainLength) {
    // Base score increases exponentially with chain length
    return (chainLength * chainLength * 10);
  }
  
  void _addScorePopup(double row, double col, int score) {
    _scorePopups.add(ScorePopup(
      row: row,
      col: col,
      score: score,
      timestamp: DateTime.now(),
    ));
    
    // Remove old popups after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      _scorePopups.removeWhere((popup) => 
        DateTime.now().difference(popup.timestamp).inSeconds >= 2);
      notifyListeners();
    });
  }
  
  void _addComboIndicator(double row, double col, int multiplier) {
    _comboIndicators.add(ComboIndicator(
      row: row,
      col: col,
      multiplier: multiplier,
      timestamp: DateTime.now(),
    ));
    
    // Remove old indicators after 1.5 seconds
    Future.delayed(const Duration(milliseconds: 1500), () {
      _comboIndicators.removeWhere((indicator) => 
        DateTime.now().difference(indicator.timestamp).inMilliseconds >= 1500);
      notifyListeners();
    });
  }

  // Add missing chain management methods
  void startChain(int row, int col) {
    final dot = _grid[row][col];
    if (dot == null || _isAnimating) return;
    
    print('DEBUG: Starting chain at ($row, $col) with color: ${dot.color}');
    
    _isDragging = true;
    _currentChainColor = dot.color;
    _selectedDots.clear();
  
    // Add first dot to chain
    _selectedDots.add(dot);
    _grid[row][col] = dot.copyWith(isSelected: true);
  
    _soundService.playSound(SoundEffect.dotSelect);
    notifyListeners();
  }
  
  // Add this helper method
  Dot? getDotAtGridPosition(int row, int col) {
  if (row >= 0 && row < GameService.gridSize && col >= 0 && col < GameService.gridSize) {
    return _grid[row][col];
  }
  return null;
  }
  
  bool continueChain(int row, int col) {
  if (!_isDragging || _currentChainColor == null) return false;
  
  final dot = getDotAtGridPosition(row, col);
  if (dot == null || dot.color != _currentChainColor) return false;
  
  // Don't add the same dot twice
  if (_selectedDots.any((d) => d.row == row && d.col == col)) return false;
  
  // For the first dot after starting, allow any dot of the same color
  if (_selectedDots.length == 1) {
      dot.isSelected = true;
      _selectedDots.add(dot);
      notifyListeners();
      return true;
    }
    
    // For subsequent dots, check if they form a straight line with the chain
    if (_selectedDots.length >= 2) {
      // Check if the new dot continues the straight line pattern
      final firstDot = _selectedDots.first;
      final lastDot = _selectedDots.last;
      
      // Check if new dot is on the same line as the existing chain
      if (_isOnStraightLine(firstDot.row, firstDot.col, row, col)) {
        // Get all dots on the line from first to new position
        final dotsOnLine = _getDotsOnLine(firstDot.row, firstDot.col, row, col);
        
        // Verify all dots on the line are the same color and not blocked
        bool validLine = dotsOnLine.length >= 2 && 
                        dotsOnLine.every((d) => d.color == _currentChainColor);
        
        if (validLine) {
          // Clear current selection and add all dots on the line
          for (final selectedDot in _selectedDots) {
            selectedDot.isSelected = false;
          }
          _selectedDots.clear();
          
          // Add all dots on the line to selection
          for (final lineDot in dotsOnLine) {
            lineDot.isSelected = true;
            _selectedDots.add(lineDot);
          }
          
          notifyListeners();
          return true;
        }
      }
    }
    
    // Fallback: check if it's adjacent to the last selected dot (original behavior)
    final lastDot = _selectedDots.last;
    final distance = (row - lastDot.row).abs() + (col - lastDot.col).abs();
    
    if (distance == 1) {
      dot.isSelected = true;
      _selectedDots.add(dot);
      notifyListeners();
      return true;
    }
    
    return false;
  }

  Dot? getDotAtPosition(double localX, double localY, double gridSize) {
    // Calculate cell size
    final cellSize = gridSize / GameService.gridSize;
    
    // Convert local coordinates to grid indices
    final row = (localY / cellSize).floor();
    final col = (localX / cellSize).floor();
    
    // Check bounds
    if (row >= 0 && row < GameService.gridSize && col >= 0 && col < GameService.gridSize) {
      return _grid[row][col];
    }
    return null;
  }
  
  @override
  void dispose() {
    _gameTimer?.cancel();
    super.dispose();
  }

  // Move this method inside the GameService class
  bool _isOnStraightLine(int startRow, int startCol, int endRow, int endCol) {
    // Check if points form a straight line (horizontal, vertical, or diagonal)
    final rowDiff = endRow - startRow;
    final colDiff = endCol - startCol;
    
    // Horizontal line
    if (rowDiff == 0) return true;
    
    // Vertical line  
    if (colDiff == 0) return true;
    
    // Diagonal line (slope = 1 or -1)
    if (rowDiff.abs() == colDiff.abs()) return true;
    
    return false;
  }

  // Move this method inside the GameService class
  List<Dot> _getDotsOnLine(int startRow, int startCol, int endRow, int endCol) {
    List<Dot> dotsOnLine = [];
    
    final rowDiff = endRow - startRow;
    final colDiff = endCol - startCol;
    final steps = [rowDiff.abs(), colDiff.abs()].reduce((a, b) => a > b ? a : b);
    
    if (steps == 0) {
      final dot = _grid[startRow][startCol];
      if (dot != null) dotsOnLine.add(dot);
      return dotsOnLine;
    }
    
    final rowStep = rowDiff == 0 ? 0 : (rowDiff > 0 ? 1 : -1);
    final colStep = colDiff == 0 ? 0 : (colDiff > 0 ? 1 : -1);
    
    for (int i = 0; i <= steps; i++) {
      final currentRow = startRow + (rowStep * i);
      final currentCol = startCol + (colStep * i);
      
      if (currentRow >= 0 && currentRow < GameService.gridSize && 
          currentCol >= 0 && currentCol < GameService.gridSize) {
        final dot = _grid[currentRow][currentCol];
        if (dot != null && dot.color == _currentChainColor) {
          dotsOnLine.add(dot);
        } else if (dot != null && dot.color != _currentChainColor) {
          // Stop at first different colored dot
          break;
        }
      }
    }
    
    return dotsOnLine;
  }
}

class ScorePopup {
  final double row;
  final double col;
  final int score;
  final DateTime timestamp;
  
  ScorePopup({
    required this.row,
    required this.col,
    required this.score,
    required this.timestamp,
  });
  
  // Add missing getters for animation
  double get startRow => row;
  double get startCol => col;
  
  double get animationProgress {
    final elapsed = DateTime.now().difference(timestamp).inMilliseconds;
    const animationDuration = 2000; // 2 seconds
    return (elapsed / animationDuration).clamp(0.0, 1.0);
  }
  
  bool get isExpired {
    return animationProgress >= 1.0;
  }
}

class ComboIndicator {
  final double row;
  final double col;
  final int multiplier;
  final DateTime timestamp;
  
  ComboIndicator({
    required this.row,
    required this.col,
    required this.multiplier,
    required this.timestamp,
  });
}