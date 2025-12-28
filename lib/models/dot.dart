import 'package:flutter/material.dart';

enum DotColor {
  red,
  blue,
  green,
  yellow,
  purple,
  orange,
}

class Dot {
  final int row;
  final int col;
  final DotColor color;
  bool isSelected;
  bool isMatched;
  bool isFalling;
  bool isRemoving;
  double animationOffset;
  
  Dot({
    required this.row,
    required this.col,
    required this.color,
    this.isSelected = false,
    this.isMatched = false,
    this.isFalling = false,
    this.isRemoving = false,
    this.animationOffset = 0.0,
  });
  
  // Get the Flutter Color for this dot
  Color get flutterColor {
    switch (color) {
      case DotColor.red:
        return Colors.red.shade400;
      case DotColor.blue:
        return Colors.blue.shade400;
      case DotColor.green:
        return Colors.green.shade400;
      case DotColor.yellow:
        return Colors.yellow.shade400;
      case DotColor.purple:
        return Colors.purple.shade400;
      case DotColor.orange:
        return Colors.orange.shade400;
    }
  }
  
  // Get a glowing version of the color
  Color get glowColor {
    return flutterColor.withOpacity(0.6);
  }
  
  // Create a copy of this dot with modified properties
  Dot copyWith({
    int? row,
    int? col,
    DotColor? color,
    bool? isSelected,
    bool? isMatched,
    bool? isFalling,
    bool? isRemoving,
    double? animationOffset,
  }) {
    return Dot(
      row: row ?? this.row,
      col: col ?? this.col,
      color: color ?? this.color,
      isSelected: isSelected ?? this.isSelected,
      isMatched: isMatched ?? this.isMatched,
      isFalling: isFalling ?? this.isFalling,
      isRemoving: isRemoving ?? this.isRemoving,
      animationOffset: animationOffset ?? this.animationOffset,
    );
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Dot &&
        other.row == row &&
        other.col == col &&
        other.color == color;
  }
  
  @override
  int get hashCode => Object.hash(row, col, color);
  
  @override
  String toString() {
    return 'Dot(row: $row, col: $col, color: $color)';
  }
}