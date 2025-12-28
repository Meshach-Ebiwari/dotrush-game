import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math' as math;

class ParticleEffect extends StatefulWidget {
  final Offset position;
  final Color color;
  final int particleCount;
  final Duration duration;
  final VoidCallback? onComplete;
  
  const ParticleEffect({
    super.key,
    required this.position,
    required this.color,
    this.particleCount = 8,
    this.duration = const Duration(milliseconds: 800),
    this.onComplete,
  });
  
  @override
  State<ParticleEffect> createState() => _ParticleEffectState();
}

class _ParticleEffectState extends State<ParticleEffect>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late List<ParticleData> _particles;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    
    _generateParticles();
    _controller.forward().then((_) {
      widget.onComplete?.call();
    });
  }
  
  void _generateParticles() {
    final random = math.Random();
    _particles = List.generate(widget.particleCount, (index) {
      final angle = (index / widget.particleCount) * 2 * math.pi;
      final velocity = 50 + random.nextDouble() * 100; // Random velocity
      final size = 3 + random.nextDouble() * 5; // Random size
      
      return ParticleData(
        angle: angle,
        velocity: velocity,
        size: size,
        color: widget.color.withOpacity(0.8 + random.nextDouble() * 0.2),
      );
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: widget.position.dx,
      top: widget.position.dy,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            size: const Size(100, 100),
            painter: ParticlePainter(
              particles: _particles,
              progress: _controller.value,
            ),
          );
        },
      ),
    );
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class ParticleData {
  final double angle;
  final double velocity;
  final double size;
  final Color color;
  
  ParticleData({
    required this.angle,
    required this.velocity,
    required this.size,
    required this.color,
  });
}

class ParticlePainter extends CustomPainter {
  final List<ParticleData> particles;
  final double progress;
  
  ParticlePainter({
    required this.particles,
    required this.progress,
  });
  
  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    
    for (final particle in particles) {
      final distance = particle.velocity * progress;
      final x = centerX + math.cos(particle.angle) * distance;
      final y = centerY + math.sin(particle.angle) * distance;
      
      // Fade out particles over time
      final opacity = (1.0 - progress).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = particle.color.withOpacity(opacity)
        ..style = PaintingStyle.fill;
      
      // Draw particle with slight scale animation
      final scale = 1.0 + (progress * 0.5);
      canvas.drawCircle(
        Offset(x, y),
        particle.size * scale,
        paint,
      );
      
      // Add sparkle effect
      if (progress < 0.3) {
        final sparklePaint = Paint()
          ..color = Colors.white.withOpacity(opacity * 0.8)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(
          Offset(x, y),
          particle.size * 0.3,
          sparklePaint,
        );
      }
    }
  }
  
  @override
  bool shouldRepaint(ParticlePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}