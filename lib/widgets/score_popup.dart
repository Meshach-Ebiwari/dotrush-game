import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/game_service.dart';

class ScorePopupWidget extends StatelessWidget {
  final ScorePopup popup;
  final double cellSize;
  
  const ScorePopupWidget({
    super.key,
    required this.popup,
    required this.cellSize,
  });
  
  @override
  Widget build(BuildContext context) {
    final progress = popup.animationProgress;
    
    return Positioned(
      left: popup.startCol * cellSize + cellSize / 2,
      top: popup.startRow * cellSize + cellSize / 2 - (progress * 100),
      child: Transform.scale(
        scale: 1.0 + (progress * 0.5),
        child: Opacity(
          opacity: 1.0 - progress,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.yellow.shade400,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.yellow.withOpacity(0.5),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Text(
              '+${popup.score}',
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }
}