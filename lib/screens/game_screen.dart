import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/game_service.dart';
import '../utils/app_theme.dart';
import '../models/dot.dart';
import '../models/game_state.dart';
import '../widgets/animated_dot.dart';
import '../widgets/score_popup.dart';
import '../widgets/particle_manager.dart';
import '../services/sound_service.dart';
import '../widgets/game_over_dialog.dart';


class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  // Add these fields to track the last selected position
  int? _lastSelectedRow;
  int? _lastSelectedCol;
  
  // Add a GlobalKey for the GridView
  final GlobalKey _gridKey = GlobalKey();
  
  @override
  void initState() {
    super.initState();
    // Initialize sound service
    SoundService().initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameService>(
      builder: (context, gameService, child) {
        // Show game over dialog when game ends
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (gameService.gameState.status == GameStatus.gameOver) {
            _showGameOverDialog(context, gameService);
          }
        });
        
        return Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Column(
              children: [
                // App Bar content
                Container(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      Text(
                        'Score: ${gameService.score}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              offset: Offset(1, 1),
                              blurRadius: 3,
                              color: Colors.black54,
                            ),
                          ],
                        ),
                      ),
                      if (gameService.timeLeft > 0)
                        Text(
                          'Time: ${gameService.timeLeft}s',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                offset: Offset(1, 1),
                                blurRadius: 3,
                                color: Colors.black54,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                // ParticleManager and game content
                Expanded(
                  child: ParticleManager(
                    key: particleManagerKey,
                    child: Column(
                      children: [
                        // Game Instructions
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          child: Text(
                            gameService.isDragging
                                ? 'Chain: ${gameService.selectedDots.length} dots'
                                : 'Drag to connect 3+ dots of the same color',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: gameService.isDragging 
                                  ? FontWeight.bold 
                                  : FontWeight.normal,
                              shadows: const [
                                Shadow(
                                  offset: Offset(1, 1),
                                  blurRadius: 3,
                                  color: Colors.black54,
                                ),
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        
                        // Game Grid with Animated Dots and Score Popups
                        Expanded(
                          child: Center(
                            child: AspectRatio(
                              aspectRatio: 1.0,
                              child: Container(
                                margin: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: gameService.isDragging
                                        ? AppTheme.primaryColor.withOpacity(0.8)
                                        : AppTheme.primaryColor.withOpacity(0.3),
                                    width: gameService.isDragging ? 3 : 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.primaryColor.withOpacity(
                                        gameService.isDragging ? 0.3 : 0.1
                                      ),
                                      blurRadius: gameService.isDragging ? 30 : 20,
                                      spreadRadius: gameService.isDragging ? 8 : 5,
                                    ),
                                  ],
                                ),
                                child: Stack(
                                  children: [
                                    // Game Grid with Gesture Detection
                                    GestureDetector(
                                      onPanStart: (details) {
                                        _handlePanStart(context, details, gameService);
                                      },
                                      onPanUpdate: (details) {
                                        _handlePanUpdate(context, details, gameService);
                                      },
                                      onPanEnd: (details) {
                                        _handlePanEnd(details, gameService);
                                      },
                                      child: GridView.builder(
                                        key: _gridKey,
                                        padding: const EdgeInsets.all(10),
                                        physics: const NeverScrollableScrollPhysics(),
                                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: GameService.gridSize,
                                          crossAxisSpacing: 4,
                                          mainAxisSpacing: 4,
                                        ),
                                        itemCount: GameService.gridSize * GameService.gridSize,
                                        itemBuilder: (context, index) {
                                          final row = index ~/ GameService.gridSize;
                                          final col = index % GameService.gridSize;
                                          final dot = gameService.grid[row][col];
                                          
                                          // Handle null dots (empty spaces)
                                          if (dot == null) {
                                            return Container(
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Colors.transparent,
                                                border: Border.all(
                                                  color: AppTheme.primaryColor.withOpacity(0.1),
                                                  width: 1,
                                                ),
                                              ),
                                            );
                                          }
                                          
                                          // Calculate cell size for consistent sizing
                                          final screenSize = MediaQuery.of(context).size;
                                          final gridSize = screenSize.width - 40;
                                          final cellSize = (gridSize - 20) / GameService.gridSize;
                                          
                                          return GestureDetector(
                                            onTapDown: (details) {
                                              print('Dot tapped at ($row, $col)');
                                              if (!gameService.isDragging) {
                                                gameService.startChain(row, col);
                                              }
                                            },
                                            child: AnimatedDot(
                                              dot: dot,
                                              size: cellSize - 4, // Account for spacing
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    
                                    // Score Popup Overlay
                                    ...gameService.scorePopups.map((popup) {
                                      final screenSize = MediaQuery.of(context).size;
                                      final gridSize = screenSize.width - 40;
                                      final cellSize = (gridSize - 20) / GameService.gridSize;
                                      
                                      return ScorePopupWidget(
                                        popup: popup,
                                        cellSize: cellSize,
                                      );
                                    }).toList(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Control Buttons
                Padding(
                  padding: const EdgeInsets.all(05),
                  child: Consumer<GameService>(
                    builder: (context, gameService, child) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildControlButton(
                            'New Game',
                            () => gameService.startGame(),
                            color: Colors.green.shade400,
                          ),
                          _buildControlButton(
                            'Pause',
                            gameService.isGameActive ? () => gameService.pauseGame() : null,
                            color: Colors.orange,
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  void _handlePanStart(BuildContext context, DragStartDetails details, GameService gameService) {
    print('=== PAN START ===');
    print('Raw global position: ${details.globalPosition}');
    
    // Get the GridView's RenderBox directly
    final gridRenderBox = _gridKey.currentContext?.findRenderObject() as RenderBox?;
    if (gridRenderBox == null) {
      print('Could not find grid render box');
      return;
    }
    
    // Convert global position to GridView local coordinates
    final localPosition = gridRenderBox.globalToLocal(details.globalPosition);
    print('Grid local position: $localPosition');
    
    // Account for GridView padding
    final gridPadding = 10.0;
    final adjustedX = localPosition.dx - gridPadding;
    final adjustedY = localPosition.dy - gridPadding;
    
    print('Adjusted position: ($adjustedX, $adjustedY)');
    
    if (adjustedX < 0 || adjustedY < 0) {
      print('Touch outside grid bounds (negative)');
      return;
    }
    
    // Calculate cell size including spacing
    final screenSize = MediaQuery.of(context).size;
    final containerWidth = screenSize.width * 0.9;
    final availableGridSpace = containerWidth - 40 - 20; // container margin + grid padding
    final crossAxisSpacing = 4.0;
    final mainAxisSpacing = 4.0;
    
    // Total space per cell (including spacing)
    final cellWithSpacing = availableGridSpace / GameService.gridSize;
    
    print('Cell with spacing: $cellWithSpacing');
    
    // Simple division to get grid coordinates
    final col = (adjustedX / cellWithSpacing).floor();
    final row = (adjustedY / cellWithSpacing).floor();
    
    print('Raw calculated position: ($row, $col)');
    
    // Clamp to valid range
    final clampedRow = row.clamp(0, GameService.gridSize - 1);
    final clampedCol = col.clamp(0, GameService.gridSize - 1);
    
    print('Clamped grid position: ($clampedRow, $clampedCol)');
    print('Starting chain at position ($clampedRow, $clampedCol)');
    
    gameService.startChain(clampedRow, clampedCol);
  }

  void _handlePanUpdate(BuildContext context, DragUpdateDetails details, GameService gameService) {
    if (!gameService.isDragging || gameService.isAnimating) return;
    
    // Get the GridView's RenderBox directly
    final gridRenderBox = _gridKey.currentContext?.findRenderObject() as RenderBox?;
    if (gridRenderBox == null) return;
    
    // Convert global position to GridView local coordinates
    final localPosition = gridRenderBox.globalToLocal(details.globalPosition);
    
    // Account for GridView padding
    final gridPadding = 10.0;
    final adjustedX = localPosition.dx - gridPadding;
    final adjustedY = localPosition.dy - gridPadding;
    
    if (adjustedX < 0 || adjustedY < 0) return;
    
    // Calculate cell size including spacing
    final screenSize = MediaQuery.of(context).size;
    final containerWidth = screenSize.width * 0.9;
    final availableGridSpace = containerWidth - 40 - 20;
    final cellWithSpacing = availableGridSpace / GameService.gridSize;
    
    // Simple division to get grid coordinates
    final col = (adjustedX / cellWithSpacing).floor();
    final row = (adjustedY / cellWithSpacing).floor();
    
    // Clamp to valid range
    final clampedRow = row.clamp(0, GameService.gridSize - 1);
    final clampedCol = col.clamp(0, GameService.gridSize - 1);
    
    // Only update if position changed (prevents redundant calls)
    if (clampedRow != _lastSelectedRow || clampedCol != _lastSelectedCol) {
      _lastSelectedRow = clampedRow;
      _lastSelectedCol = clampedCol;
      
      // Enhanced logging for line selection debugging
      if (gameService.selectedDots.isNotEmpty) {
        final firstDot = gameService.selectedDots.first;
        print('Line selection: from (${firstDot.row}, ${firstDot.col}) to ($clampedRow, $clampedCol)');
      }
      
      gameService.continueChain(clampedRow, clampedCol);
    }
  }
  
  void _handlePanEnd(DragEndDetails details, GameService gameService) {
    // Reset tracking variables
    _lastSelectedRow = null;
    _lastSelectedCol = null;
    gameService.endChain();
  }
  
  Widget _buildControlButton(String text, VoidCallback? onPressed, {Color? color}) {
    return ElevatedButton(
      onPressed: onPressed != null ? () {
        // Play button tap sound
        SoundService().playSound(SoundEffect.buttonTap);
        onPressed();
      } : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: onPressed != null ? (color ?? AppTheme.primaryColor) : Colors.grey.shade600,
        foregroundColor: Colors.white,
        elevation: onPressed != null ? 8 : 2,
        shadowColor: (color ?? AppTheme.primaryColor).withOpacity(0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        minimumSize: const Size(120, 50),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

void _showGameOverDialog(BuildContext context, GameService gameService) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => GameOverDialog(
      finalScore: gameService.score,
      onPlayAgain: () {
        Navigator.of(context).pop();
        gameService.startGame();
      },
      onGoHome: () {
        Navigator.of(context).pop();
        Navigator.of(context).pop();
      },
    ),
  );
}