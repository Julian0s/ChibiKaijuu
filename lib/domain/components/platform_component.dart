import 'dart:developer';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import '../../config/game_config.dart';
import '../../config/constants.dart';

/// Platform component where the Kaijuu stands  
class PlatformComponent extends SpriteComponent with HasGameRef {
  // === VISUAL ===
  late Paint platformPaint;
  late Paint highlightPaint;
  late Paint shadowPaint;
  
  // === STATE ===
  bool isHighlighted = false;
  bool hasSprite = false;
  
  // === INTERACTION ===
  Vector2? lastTapPosition;
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    size = Vector2(GameConfig.platformWidth, GameConfig.platformHeight);
    anchor = Anchor.center;
    priority = 4; // Should match Constants.zIndexPlatform
    
    // Try to load platform sprite
    await _loadPlatformSprite();
    
    // Setup placeholder visuals if sprite loading fails
    if (!hasSprite) {
      _setupPlaceholderVisuals();
    }
    
    log('PlatformComponent loaded');
  }
  
  /// Try to load the platform sprite
  Future<void> _loadPlatformSprite() async {
    try {
      final platformSprite = await game.loadSprite(
        '${Constants.envSpritesPath}${Constants.habitatPlatformLayer}'
      );
      sprite = platformSprite;
      hasSprite = true;
      log('Platform sprite loaded successfully');
    } catch (e) {
      log('Failed to load platform sprite, using placeholder: $e');
      hasSprite = false;
    }
  }
  
  /// Setup placeholder visuals when sprite is not available
  void _setupPlaceholderVisuals() {
    // Base platform color
    platformPaint = Paint()
      ..color = const Color(0xFF8D6E63) // Brown platform
      ..style = PaintingStyle.fill;
    
    // Highlight effect
    highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 2.0);
    
    // Shadow under platform
    shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.2)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
  }
  
  /// Handle tap on platform
  void handleTap(Vector2 position) {
    onPlatformTapped(position);
  }
  
  /// Handle tap on platform
  void onPlatformTapped(Vector2 tapPosition) {
    lastTapPosition = tapPosition;
    
    // Show tap effect
    _showTapEffect(tapPosition);
    
    // Highlight platform briefly
    highlight(true);
    
    log('Platform tapped at: $tapPosition');
  }
  
  /// Show visual effect at tap position
  void _showTapEffect(Vector2 tapPosition) {
    // Create ripple effect
    final ripple = CircleComponent(
      radius: 5,
      paint: Paint()
        ..color = Colors.white.withOpacity(0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    
    ripple.position = tapPosition;
    ripple.anchor = Anchor.center;
    ripple.priority = priority + 1;
    
    // Expand and fade out
    final scaleEffect = ScaleEffect.by(
      Vector2.all(4.0),
      EffectController(duration: 0.5, curve: Curves.easeOut),
    );
    
    final fadeEffect = OpacityEffect.fadeOut(
      EffectController(duration: 0.5),
    );
    
    ripple.add(scaleEffect);
    ripple.add(fadeEffect);
    
    // Remove after animation
    ripple.add(RemoveEffect(delay: 0.5));
    
    parent?.add(ripple);
  }
  
  /// Enable/disable highlight effect
  void highlight(bool enable) {
    if (isHighlighted == enable) return;
    
    isHighlighted = enable;
    
    if (enable) {
      // Auto-remove highlight after 1 second
      Future.delayed(const Duration(seconds: 1), () {
        isHighlighted = false;
      });
    }
  }
  
  @override
  void render(Canvas canvas) {
    if (hasSprite && sprite != null) {
      // Render sprite if available
      super.render(canvas);
      
      // Add highlight effect over sprite
      if (isHighlighted) {
        _renderHighlight(canvas);
      }
    } else {
      // Render placeholder platform
      _renderPlaceholderPlatform(canvas);
    }
  }
  
  /// Render placeholder platform when sprite is not available
  void _renderPlaceholderPlatform(Canvas canvas) {
    final center = size / 2;
    
    // Draw shadow first (behind platform)
    final shadowRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.x, center.y + 3),
        width: size.x + 6,
        height: size.y + 2,
      ),
      const Radius.circular(12),
    );
    canvas.drawRRect(shadowRect, shadowPaint);
    
    // Draw main platform
    final platformRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.x, center.y),
        width: size.x,
        height: size.y,
      ),
      const Radius.circular(10),
    );
    canvas.drawRRect(platformRect, platformPaint);
    
    // Draw platform details (wood grain effect)
    _drawWoodGrain(canvas, center);
    
    // Draw highlight if active
    if (isHighlighted) {
      canvas.drawRRect(platformRect, highlightPaint);
    }
    
    // Draw platform edge
    final edgePaint = Paint()
      ..color = const Color(0xFF6D4C41)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(platformRect, edgePaint);
  }
  
  /// Draw wood grain texture on placeholder platform
  void _drawWoodGrain(Canvas canvas, Vector2 center) {
    final grainPaint = Paint()
      ..color = const Color(0xFF795548).withOpacity(0.3)
      ..strokeWidth = 1;
    
    // Draw horizontal grain lines
    for (int i = 0; i < 5; i++) {
      final y = center.y - 15 + (i * 7);
      final startX = center.x - size.x * 0.4;
      final endX = center.x + size.x * 0.4;
      
      canvas.drawLine(
        Offset(startX, y),
        Offset(endX, y),
        grainPaint,
      );
    }
    
    // Draw vertical grain lines
    for (int i = 0; i < 3; i++) {
      final x = center.x - 30 + (i * 30);
      final startY = center.y - 12;
      final endY = center.y + 12;
      
      final verticalPaint = Paint()
        ..color = const Color(0xFF5D4037).withOpacity(0.2)
        ..strokeWidth = 1;
      
      canvas.drawLine(
        Offset(x, startY),
        Offset(x, endY),
        verticalPaint,
      );
    }
  }
  
  /// Render highlight effect
  void _renderHighlight(Canvas canvas) {
    final highlightRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.x / 2, size.y / 2),
        width: size.x,
        height: size.y,
      ),
      const Radius.circular(10),
    );
    
    canvas.drawRRect(highlightRect, highlightPaint);
  }
  
  /// Check if a point is within the platform bounds
  @override
  bool containsPoint(Vector2 point) {
    final localPoint = point - position;
    return localPoint.x >= -size.x / 2 &&
           localPoint.x <= size.x / 2 &&
           localPoint.y >= -size.y / 2 &&
           localPoint.y <= size.y / 2;
  }
  
  /// Get a random position on the platform for Kaijuu to move to
  Vector2 getRandomPosition() {
    final random = DateTime.now().millisecond / 1000.0; // Use time as pseudo-random
    final offsetX = (random * 100 % 1 - 0.5) * (size.x * 0.6);
    final offsetY = (random * 73 % 1 - 0.5) * (size.y * 0.3);
    
    return position + Vector2(offsetX, offsetY);
  }
  
  /// Update platform based on game state
  void updatePlatform({
    bool isKaijuuSleeping = false,
    EvolutionStage kaijuuStage = EvolutionStage.baby,
  }) {
    // Could add visual changes based on Kaijuu state
    // For example, different platform textures for different evolution stages
    
    if (isKaijuuSleeping) {
      // Slightly dimmer platform when Kaijuu is sleeping
      if (!hasSprite) {
        platformPaint.color = const Color(0xFF8D6E63).withOpacity(0.8);
      }
    } else {
      // Normal brightness
      if (!hasSprite) {
        platformPaint.color = const Color(0xFF8D6E63);
      }
    }
  }
}