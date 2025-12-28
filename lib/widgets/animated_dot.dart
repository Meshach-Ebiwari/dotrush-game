import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/dot.dart';

class AnimatedDot extends StatelessWidget {
  final Dot? dot; // Make dot nullable
  final double size;
  final VoidCallback? onTap;

  const AnimatedDot({
    Key? key,
    required this.dot,
    required this.size,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Handle null dot case
    if (dot == null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.transparent,
          border: Border.all(
            color: Colors.grey.withOpacity(0.1),
            width: 1,
          ),
        ),
      );
    }
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        child: _buildDotWithEffects(),
      ),
    );
  }

  Widget _buildDotWithEffects() {
    if (dot == null) return Container();
    
    Widget dotWidget = Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: dot!.flutterColor,
        boxShadow: dot!.isSelected ? [
          BoxShadow(
            color: dot!.glowColor,
            blurRadius: 15,
            spreadRadius: 3,
          ),
        ] : null,
      ),
    );
    
    // Apply removal animation
    if (dot!.isMatched) {
      dotWidget = dotWidget
          .animate()
          .scale(
            duration: 300.ms,
            curve: Curves.easeInBack,
            begin: const Offset(1.0, 1.0),
            end: const Offset(0.0, 0.0),
          )
          .fadeOut(
            duration: 300.ms,
            curve: Curves.easeOut,
          );
    }
    
    // Apply falling animation
    if (dot!.isFalling) {
      dotWidget = dotWidget
          .animate()
          .moveY(
            duration: 150.ms,
            curve: Curves.bounceOut,
            begin: -size,
            end: 0,
          );
    }
    
    // Apply selection pulse
    if (dot!.isSelected) {
      dotWidget = dotWidget
          .animate(onPlay: (controller) => controller.repeat())
          .scale(
            duration: 800.ms,
            curve: Curves.easeInOut,
            begin: const Offset(1.0, 1.0),
            end: const Offset(1.1, 1.1),
          )
          .then()
          .scale(
            duration: 800.ms,
            curve: Curves.easeInOut,
            begin: const Offset(1.1, 1.1),
            end: const Offset(1.0, 1.0),
          );
    }
    
    return dotWidget;
  }
}