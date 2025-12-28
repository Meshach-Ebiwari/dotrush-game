import 'package:flutter/material.dart';
import 'particle_effect.dart';

class ParticleManager extends StatefulWidget {
  final Widget child;
  
  const ParticleManager({
    super.key,
    required this.child,
  });
  
  @override
  State<ParticleManager> createState() => _ParticleManagerState();
}

class _ParticleManagerState extends State<ParticleManager> {
  final List<ParticleEffectData> _activeEffects = [];
  
  void addParticleEffect({
    required Offset position,
    required Color color,
    int particleCount = 8,
    Duration duration = const Duration(milliseconds: 800),
  }) {
    final effectData = ParticleEffectData(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      position: position,
      color: color,
      particleCount: particleCount,
      duration: duration,
    );
    
    setState(() {
      _activeEffects.add(effectData);
    });
    
    // Remove effect after completion
    Future.delayed(duration + const Duration(milliseconds: 100), () {
      setState(() {
        _activeEffects.removeWhere((effect) => effect.id == effectData.id);
      });
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        ..._activeEffects.map((effectData) => ParticleEffect(
          key: ValueKey(effectData.id),
          position: effectData.position,
          color: effectData.color,
          particleCount: effectData.particleCount,
          duration: effectData.duration,
          onComplete: () {
            setState(() {
              _activeEffects.removeWhere((effect) => effect.id == effectData.id);
            });
          },
        )).toList(),
      ],
    );
  }
}

class ParticleEffectData {
  final String id;
  final Offset position;
  final Color color;
  final int particleCount;
  final Duration duration;
  
  ParticleEffectData({
    required this.id,
    required this.position,
    required this.color,
    required this.particleCount,
    required this.duration,
  });
}

// Global particle manager instance
final GlobalKey<_ParticleManagerState> particleManagerKey = GlobalKey<_ParticleManagerState>();

void triggerParticleEffect({
  required Offset position,
  required Color color,
  int particleCount = 8,
  Duration duration = const Duration(milliseconds: 800),
}) {
  particleManagerKey.currentState?.addParticleEffect(
    position: position,
    color: color,
    particleCount: particleCount,
    duration: duration,
  );
}