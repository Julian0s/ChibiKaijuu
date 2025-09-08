import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../config/game_config.dart';

/// Shadow component that appears under the Kaijuu
class ShadowComponent extends PositionComponent with HasGameRef {
  // === VISUAL PROPERTIES ===
  late Paint shadowPaint;
  Vector2 shadowSize = Vector2(GameConfig.shadowWidth, GameConfig.shadowHeight);
  
  // === BEHAVIOR ===
  double baseOpacity = 0.3;
  double currentOpacity = 0.3;
  double baseWidth = GameConfig.shadowWidth;
  double baseHeight = GameConfig.shadowHeight;
  
  // === ANIMATION ===
  double animationPhase = 0.0;
  double pulseIntensity = 0.1;
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Setup shadow paint
    shadowPaint = Paint()
      ..color = Colors.black.withOpacity(baseOpacity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
    
    anchor = Anchor.center;
    
    // Set priority to render behind Kaijuu
    priority = 5; // Should match Constants.zIndexShadow
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    
    // Gentle pulsing animation
    animationPhase += dt * 2.0; // 2 cycles per second
    final pulse = math.sin(animationPhase) * pulseIntensity;
    
    // Apply pulse to size
    shadowSize = Vector2(
      baseWidth + (baseWidth * pulse),
      baseHeight + (baseHeight * pulse * 0.5), // Less vertical pulsing
    );
    
    // Update opacity with pulse
    currentOpacity = (baseOpacity + (pulse * 0.05)).clamp(0.2, 0.4);
    shadowPaint.color = Colors.black.withOpacity(currentOpacity);
  }
  
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    // Draw elliptical shadow
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: shadowSize.x,
      height: shadowSize.y,
    );
    
    canvas.drawOval(rect, shadowPaint);
    
    // Optional: Add a subtle inner shadow for depth
    if (currentOpacity > 0.25) {
      final innerShadowPaint = Paint()
        ..color = Colors.black.withOpacity(currentOpacity * 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.inner, 1.5);
        
      final innerRect = Rect.fromCenter(
        center: Offset.zero,
        width: shadowSize.x * 0.7,
        height: shadowSize.y * 0.7,
      );
      
      canvas.drawOval(innerRect, innerShadowPaint);
    }
  }
  
  /// Update shadow based on Kaijuu position and state
  void updateShadow({
    Vector2? kaijuuPosition,
    double kaijuuHeight = 0.0,
    bool isMoving = false,
    bool isSleeping = false,
  }) {
    // Adjust shadow size based on Kaijuu height (for jumping/floating effects)
    final heightFactor = (1.0 - kaijuuHeight * 0.3).clamp(0.6, 1.2);
    
    baseWidth = GameConfig.shadowWidth * heightFactor;
    baseHeight = GameConfig.shadowHeight * heightFactor;
    
    // Adjust opacity based on movement and state
    if (isSleeping) {
      baseOpacity = 0.4; // Stronger shadow when sleeping (more stable)
      pulseIntensity = 0.05; // Less pulsing
    } else if (isMoving) {
      baseOpacity = 0.25; // Lighter shadow when moving
      pulseIntensity = 0.15; // More pulsing
    } else {
      baseOpacity = 0.3; // Normal shadow
      pulseIntensity = 0.1; // Normal pulsing
    }
    
    // Update position if provided
    if (kaijuuPosition != null) {
      // Shadow should be slightly offset from Kaijuu position
      position = Vector2(
        kaijuuPosition.x,
        kaijuuPosition.y + 10, // Slightly below Kaijuu
      );
    }
  }
  
  /// Create shadow for different Kaijuu evolution stages
  void updateForEvolutionStage(EvolutionStage stage) {
    switch (stage) {
      case EvolutionStage.baby:
        baseWidth = GameConfig.shadowWidth * 0.8;
        baseHeight = GameConfig.shadowHeight * 0.8;
        baseOpacity = 0.25;
        break;
        
      case EvolutionStage.juvenile:
        baseWidth = GameConfig.shadowWidth;
        baseHeight = GameConfig.shadowHeight;
        baseOpacity = 0.3;
        break;
        
      case EvolutionStage.adult:
        baseWidth = GameConfig.shadowWidth * 1.2;
        baseHeight = GameConfig.shadowHeight * 1.1;
        baseOpacity = 0.35;
        break;
        
      case EvolutionStage.rare:
        baseWidth = GameConfig.shadowWidth * 1.4;
        baseHeight = GameConfig.shadowHeight * 1.2;
        baseOpacity = 0.4;
        break;
        
      case EvolutionStage.legendary:
        baseWidth = GameConfig.shadowWidth * 1.6;
        baseHeight = GameConfig.shadowHeight * 1.3;
        baseOpacity = 0.45;
        // Add special glow effect for legendary
        pulseIntensity = 0.2;
        break;
    }
  }
  
  /// Create special shadow effects
  void showSpecialEffect(String effectType) {
    switch (effectType) {
      case 'happy':
        // Bright, bouncy shadow
        final originalIntensity = pulseIntensity;
        pulseIntensity = 0.3;
        
        // Revert after 2 seconds
        Future.delayed(const Duration(seconds: 2), () {
          pulseIntensity = originalIntensity;
        });
        break;
        
      case 'evolution':
        // Glowing shadow during evolution
        final glowPaint = Paint()
          ..color = Colors.white.withOpacity(0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 5.0);
          
        // This would need to be handled in render() with a flag
        break;
        
      case 'escape':
        // Chaotic shadow when escaping
        pulseIntensity = 0.5;
        break;
    }
  }
  
  /// Reset shadow to default values
  void resetShadow() {
    baseWidth = GameConfig.shadowWidth;
    baseHeight = GameConfig.shadowHeight;
    baseOpacity = 0.3;
    pulseIntensity = 0.1;
    animationPhase = 0.0;
  }
}