import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import '../../../config/game_config.dart';

/// Component for creating various particle effects
class ParticleEffectComponent extends Component with HasGameRef {
  final ParticleEffectType effectType;
  final Vector2 startPosition;
  final int particleCount;
  final double duration;
  final Color primaryColor;
  final Color? secondaryColor;
  
  List<Particle> particles = [];
  double elapsedTime = 0.0;
  bool isComplete = false;
  
  ParticleEffectComponent({
    required this.effectType,
    required this.startPosition,
    this.particleCount = 10,
    this.duration = 2.0,
    this.primaryColor = Colors.white,
    this.secondaryColor,
  });
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    position = startPosition;
    priority = 10; // Above most other components
    
    // Generate particles based on effect type
    _generateParticles();
  }
  
  /// Generate particles based on the effect type
  void _generateParticles() {
    particles.clear();
    final random = math.Random();
    
    switch (effectType) {
      case ParticleEffectType.happiness:
        _generateHappinessParticles(random);
        break;
      case ParticleEffectType.hearts:
        _generateHeartParticles(random);
        break;
      case ParticleEffectType.sparkles:
        _generateSparkleParticles(random);
        break;
      case ParticleEffectType.evolution:
        _generateEvolutionParticles(random);
        break;
      case ParticleEffectType.feeding:
        _generateFeedingParticles(random);
        break;
      case ParticleEffectType.bathing:
        _generateBathingParticles(random);
        break;
      case ParticleEffectType.playing:
        _generatePlayingParticles(random);
        break;
      case ParticleEffectType.coins:
        _generateCoinParticles(random);
        break;
      case ParticleEffectType.sadness:
        _generateSadnessParticles(random);
        break;
      case ParticleEffectType.escape:
        _generateEscapeParticles(random);
        break;
    }
  }
  
  /// Generate happiness particles (floating upward)
  void _generateHappinessParticles(math.Random random) {
    for (int i = 0; i < particleCount; i++) {
      particles.add(Particle(
        position: Vector2(
          random.nextDouble() * 40 - 20,
          random.nextDouble() * 10,
        ),
        velocity: Vector2(
          random.nextDouble() * 20 - 10,
          -30 - random.nextDouble() * 20,
        ),
        color: primaryColor,
        size: 3 + random.nextDouble() * 3,
        life: duration,
        shape: ParticleShape.circle,
      ));
    }
  }
  
  /// Generate heart particles
  void _generateHeartParticles(math.Random random) {
    for (int i = 0; i < math.min(particleCount, 5); i++) {
      particles.add(Particle(
        position: Vector2(
          random.nextDouble() * 30 - 15,
          random.nextDouble() * 10,
        ),
        velocity: Vector2(
          random.nextDouble() * 10 - 5,
          -20 - random.nextDouble() * 10,
        ),
        color: Colors.pink,
        size: 8 + random.nextDouble() * 4,
        life: duration,
        shape: ParticleShape.heart,
      ));
    }
  }
  
  /// Generate sparkle particles
  void _generateSparkleParticles(math.Random random) {
    for (int i = 0; i < particleCount; i++) {
      particles.add(Particle(
        position: Vector2(
          random.nextDouble() * 50 - 25,
          random.nextDouble() * 50 - 25,
        ),
        velocity: Vector2(
          random.nextDouble() * 30 - 15,
          random.nextDouble() * 30 - 15,
        ),
        color: Colors.white,
        size: 2 + random.nextDouble() * 2,
        life: duration * 0.8,
        shape: ParticleShape.star,
      ));
    }
  }
  
  /// Generate evolution particles (golden glow)
  void _generateEvolutionParticles(math.Random random) {
    for (int i = 0; i < particleCount * 2; i++) {
      particles.add(Particle(
        position: Vector2(
          random.nextDouble() * 60 - 30,
          random.nextDouble() * 60 - 30,
        ),
        velocity: Vector2(
          random.nextDouble() * 40 - 20,
          random.nextDouble() * 40 - 20,
        ),
        color: Colors.golden,
        size: 4 + random.nextDouble() * 6,
        life: duration,
        shape: ParticleShape.star,
      ));
    }
  }
  
  /// Generate feeding particles (food crumbs)
  void _generateFeedingParticles(math.Random random) {
    for (int i = 0; i < particleCount; i++) {
      particles.add(Particle(
        position: Vector2(
          random.nextDouble() * 20 - 10,
          random.nextDouble() * 10,
        ),
        velocity: Vector2(
          random.nextDouble() * 15 - 7.5,
          -10 - random.nextDouble() * 10,
        ),
        color: Colors.orange,
        size: 2 + random.nextDouble() * 2,
        life: duration * 0.6,
        shape: ParticleShape.circle,
      ));
    }
  }
  
  /// Generate bathing particles (water droplets)
  void _generateBathingParticles(math.Random random) {
    for (int i = 0; i < particleCount; i++) {
      particles.add(Particle(
        position: Vector2(
          random.nextDouble() * 30 - 15,
          random.nextDouble() * 10,
        ),
        velocity: Vector2(
          random.nextDouble() * 10 - 5,
          -15 - random.nextDouble() * 10,
        ),
        color: Colors.lightBlue,
        size: 3 + random.nextDouble() * 2,
        life: duration * 0.7,
        shape: ParticleShape.circle,
      ));
    }
  }
  
  /// Generate playing particles (colorful)
  void _generatePlayingParticles(math.Random random) {
    final colors = [Colors.red, Colors.blue, Colors.green, Colors.yellow, Colors.purple];
    
    for (int i = 0; i < particleCount; i++) {
      particles.add(Particle(
        position: Vector2(
          random.nextDouble() * 40 - 20,
          random.nextDouble() * 40 - 20,
        ),
        velocity: Vector2(
          random.nextDouble() * 25 - 12.5,
          random.nextDouble() * 25 - 12.5,
        ),
        color: colors[random.nextInt(colors.length)],
        size: 3 + random.nextDouble() * 3,
        life: duration,
        shape: ParticleShape.circle,
      ));
    }
  }
  
  /// Generate coin particles
  void _generateCoinParticles(math.Random random) {
    for (int i = 0; i < math.min(particleCount, 8); i++) {
      particles.add(Particle(
        position: Vector2(
          random.nextDouble() * 30 - 15,
          random.nextDouble() * 10,
        ),
        velocity: Vector2(
          random.nextDouble() * 20 - 10,
          -25 - random.nextDouble() * 15,
        ),
        color: Colors.amber,
        size: 6 + random.nextDouble() * 2,
        life: duration,
        shape: ParticleShape.circle,
        rotation: random.nextDouble() * math.pi * 2,
        rotationSpeed: random.nextDouble() * 4 - 2,
      ));
    }
  }
  
  /// Generate sadness particles (tears)
  void _generateSadnessParticles(math.Random random) {
    for (int i = 0; i < math.min(particleCount, 6); i++) {
      particles.add(Particle(
        position: Vector2(
          random.nextDouble() * 20 - 10,
          -10,
        ),
        velocity: Vector2(
          random.nextDouble() * 4 - 2,
          20 + random.nextDouble() * 10,
        ),
        color: Colors.lightBlue.withOpacity(0.7),
        size: 4 + random.nextDouble() * 2,
        life: duration * 0.8,
        shape: ParticleShape.circle,
      ));
    }
  }
  
  /// Generate escape particles (chaotic)
  void _generateEscapeParticles(math.Random random) {
    for (int i = 0; i < particleCount * 1.5; i++) {
      particles.add(Particle(
        position: Vector2(
          random.nextDouble() * 50 - 25,
          random.nextDouble() * 50 - 25,
        ),
        velocity: Vector2(
          random.nextDouble() * 60 - 30,
          random.nextDouble() * 60 - 30,
        ),
        color: Colors.red.withOpacity(0.8),
        size: 2 + random.nextDouble() * 4,
        life: duration * 0.5,
        shape: ParticleShape.circle,
      ));
    }
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    
    elapsedTime += dt;
    
    // Update all particles
    for (final particle in particles) {
      particle.update(dt);
    }
    
    // Remove dead particles
    particles.removeWhere((particle) => particle.isDead);
    
    // Check if effect is complete
    if (elapsedTime >= duration && particles.isEmpty) {
      isComplete = true;
      removeFromParent();
    }
  }
  
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    // Render all particles
    for (final particle in particles) {
      particle.render(canvas);
    }
  }
  
  /// Create a specific effect at a position
  static ParticleEffectComponent createEffect(
    ParticleEffectType type,
    Vector2 position, {
    int? particleCount,
    double? duration,
    Color? color,
  }) {
    return ParticleEffectComponent(
      effectType: type,
      startPosition: position,
      particleCount: particleCount ?? _getDefaultParticleCount(type),
      duration: duration ?? _getDefaultDuration(type),
      primaryColor: color ?? _getDefaultColor(type),
    );
  }
  
  static int _getDefaultParticleCount(ParticleEffectType type) {
    switch (type) {
      case ParticleEffectType.hearts:
        return 3;
      case ParticleEffectType.coins:
        return 5;
      case ParticleEffectType.evolution:
        return 20;
      case ParticleEffectType.escape:
        return 15;
      default:
        return 10;
    }
  }
  
  static double _getDefaultDuration(ParticleEffectType type) {
    switch (type) {
      case ParticleEffectType.evolution:
        return 3.0;
      case ParticleEffectType.escape:
        return 1.0;
      case ParticleEffectType.sadness:
        return 2.5;
      default:
        return 2.0;
    }
  }
  
  static Color _getDefaultColor(ParticleEffectType type) {
    switch (type) {
      case ParticleEffectType.happiness:
        return Colors.yellow;
      case ParticleEffectType.hearts:
        return Colors.pink;
      case ParticleEffectType.sparkles:
        return Colors.white;
      case ParticleEffectType.evolution:
        return Colors.golden;
      case ParticleEffectType.feeding:
        return Colors.orange;
      case ParticleEffectType.bathing:
        return Colors.lightBlue;
      case ParticleEffectType.playing:
        return Colors.rainbow;
      case ParticleEffectType.coins:
        return Colors.amber;
      case ParticleEffectType.sadness:
        return Colors.lightBlue;
      case ParticleEffectType.escape:
        return Colors.red;
    }
  }
}

/// Individual particle
class Particle {
  Vector2 position;
  Vector2 velocity;
  Color color;
  double size;
  double life;
  double maxLife;
  ParticleShape shape;
  double rotation;
  double rotationSpeed;
  
  bool get isDead => life <= 0;
  double get alpha => (life / maxLife).clamp(0.0, 1.0);
  
  Particle({
    required this.position,
    required this.velocity,
    required this.color,
    required this.size,
    required this.life,
    this.shape = ParticleShape.circle,
    this.rotation = 0.0,
    this.rotationSpeed = 0.0,
  }) : maxLife = life;
  
  void update(double dt) {
    position += velocity * dt;
    life -= dt;
    rotation += rotationSpeed * dt;
    
    // Apply gravity to some particles
    if (shape != ParticleShape.star) {
      velocity.y += 20 * dt; // Gravity
    }
  }
  
  void render(Canvas canvas) {
    if (isDead) return;
    
    canvas.save();
    canvas.translate(position.x, position.y);
    canvas.rotate(rotation);
    
    final paint = Paint()
      ..color = color.withOpacity(alpha)
      ..style = PaintingStyle.fill;
    
    switch (shape) {
      case ParticleShape.circle:
        canvas.drawCircle(Offset.zero, size, paint);
        break;
      case ParticleShape.heart:
        _drawHeart(canvas, paint);
        break;
      case ParticleShape.star:
        _drawStar(canvas, paint);
        break;
    }
    
    canvas.restore();
  }
  
  void _drawHeart(Canvas canvas, Paint paint) {
    final path = Path();
    final s = size / 8;
    
    // Heart shape
    path.moveTo(0, s);
    path.cubicTo(-s * 2, -s, -s * 4, s, 0, s * 4);
    path.cubicTo(s * 4, s, s * 2, -s, 0, s);
    
    canvas.drawPath(path, paint);
  }
  
  void _drawStar(Canvas canvas, Paint paint) {
    final path = Path();
    final s = size;
    
    // 5-pointed star
    for (int i = 0; i < 10; i++) {
      final angle = (i * math.pi) / 5;
      final radius = (i % 2 == 0) ? s : s / 2;
      final x = radius * math.cos(angle - math.pi / 2);
      final y = radius * math.sin(angle - math.pi / 2);
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    
    canvas.drawPath(path, paint);
  }
}

/// Types of particle effects
enum ParticleEffectType {
  happiness,
  hearts,
  sparkles,
  evolution,
  feeding,
  bathing,
  playing,
  coins,
  sadness,
  escape,
}

/// Particle shapes
enum ParticleShape {
  circle,
  heart,
  star,
}