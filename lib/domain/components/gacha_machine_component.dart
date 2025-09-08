import 'dart:developer';
import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import '../../config/game_config.dart';
import '../../config/constants.dart';
import '../../domain/models/inventory_item.dart';
import '../blocs/kaijuu_bloc.dart';
import '../blocs/kaijuu_event.dart';
import 'effects/particle_effect_component.dart';

/// Gacha machine component for the gacha system
class GachaMachineComponent extends SpriteComponent with HasGameRef {
  // === VISUAL ===
  late Paint machinePaint;
  late Paint glassPaint;
  late Paint leverPaint;
  late Paint slotPaint;
  bool hasSprite = false;
  
  // === STATE ===
  bool isAnimating = false;
  bool canInteract = true;
  GachaType currentGachaType = GachaType.standard;
  
  // === ANIMATION ===
  double leverRotation = 0.0;
  double machineShake = 0.0;
  List<Component> rollingItems = [];
  
  // === INTERACTION ===
  Function(GachaType)? onGachaPull;
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    size = Vector2(GameConfig.gachaMachineWidth, GameConfig.gachaMachineHeight);
    anchor = Anchor.center;
    priority = 6; // Above platform, below UI
    
    // Try to load gacha machine sprite
    await _loadMachineSprite();
    
    // Setup placeholder visuals if sprite loading fails
    if (!hasSprite) {
      _setupPlaceholderVisuals();
    }
    
    log('GachaMachineComponent loaded');
  }
  
  /// Try to load the gacha machine sprite
  Future<void> _loadMachineSprite() async {
    try {
      final machineSprite = await game.loadSprite('${Constants.uiSpritesPath}gacha_machine.png');
      sprite = machineSprite;
      hasSprite = true;
      log('Gacha machine sprite loaded successfully');
    } catch (e) {
      log('Failed to load gacha machine sprite, using placeholder: $e');
      hasSprite = false;
    }
  }
  
  /// Setup placeholder visuals when sprite is not available
  void _setupPlaceholderVisuals() {
    // Main machine body
    machinePaint = Paint()..color = const Color(0xFFFF6B6B); // Red machine
    
    // Glass window
    glassPaint = Paint()
      ..color = Colors.lightBlue.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    
    // Lever
    leverPaint = Paint()..color = const Color(0xFFFFD93D); // Yellow lever
    
    // Item slot
    slotPaint = Paint()..color = const Color(0xFF333333); // Dark slot
  }
  
  /// Handle tap on gacha machine
  void handleTap(Vector2 position) {
    if (canInteract && !isAnimating) {
      _pullLever();
    }
  }
  
  /// Handle lever pull
  void _pullLever() {
    if (!canInteract || isAnimating) return;
    
    isAnimating = true;
    canInteract = false;
    
    // Animate lever pull
    _animateLever();
    
    // Trigger gacha pull after animation
    Future.delayed(const Duration(milliseconds: 800), () {
      if (onGachaPull != null) {
        onGachaPull!(currentGachaType);
      }
      _performGachaAnimation();
    });
    
    log('Gacha lever pulled - type: $currentGachaType');
  }
  
  /// Animate lever movement
  void _animateLever() {
    final leverEffect = RotateEffect.to(
      math.pi / 2, // 90 degrees
      EffectController(duration: 0.3),
      onComplete: () {
        // Return lever to original position
        final returnEffect = RotateEffect.to(
          0,
          EffectController(duration: 0.2),
        );
        add(returnEffect);
      },
    );
    
    add(leverEffect);
  }
  
  /// Perform gacha animation sequence
  void _performGachaAnimation() {
    // Machine shake animation
    _animateMachineShake();
    
    // Rolling items animation
    _animateRollingItems();
    
    // Complete animation after sequence
    Future.delayed(const Duration(seconds: 2), () {
      _completeGachaAnimation();
    });
  }
  
  /// Animate machine shaking
  void _animateMachineShake() {
    final shakeEffect = MoveEffect.by(
      Vector2(5, 0),
      EffectController(
        duration: 0.1,
        alternate: true,
        repeatCount: 10,
        curve: Curves.bounceInOut,
      ),
    );
    
    add(shakeEffect);
  }
  
  /// Animate rolling items in the machine
  void _animateRollingItems() {
    rollingItems.clear();
    
    // Create rolling item visuals
    for (int i = 0; i < 5; i++) {
      final item = _createRollingItem(i);
      rollingItems.add(item);
      add(item);
    }
  }
  
  /// Create a rolling item component
  Component _createRollingItem(int index) {
    final item = RectangleComponent(
      size: Vector2(20, 20),
      paint: Paint()..color = _getRandomItemColor(),
      position: Vector2(
        -10 + (index * 5),
        -size.y * 0.2 + (index * -10),
      ),
    );
    
    item.anchor = Anchor.center;
    
    // Add rolling animation
    final rollEffect = MoveEffect.by(
      Vector2(0, size.y * 0.4),
      EffectController(
        duration: 0.5 + (index * 0.1),
        curve: Curves.bounceOut,
      ),
    );
    
    item.add(rollEffect);
    
    // Add rotation for visual effect
    final rotateEffect = RotateEffect.by(
      math.pi * 4,
      EffectController(duration: 1.0 + (index * 0.1)),
    );
    
    item.add(rotateEffect);
    
    return item;
  }
  
  /// Get random color for rolling items
  Color _getRandomItemColor() {
    final colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.yellow,
      Colors.purple,
      Colors.orange,
    ];
    
    return colors[math.Random().nextInt(colors.length)];
  }
  
  /// Complete gacha animation and show results
  void _completeGachaAnimation() {
    // Clear rolling items
    for (final item in rollingItems) {
      remove(item);
    }
    rollingItems.clear();
    
    // Show result particle effect
    final effect = ParticleEffectComponent.createEffect(
      ParticleEffectType.sparkles,
      position,
      particleCount: 15,
      duration: 1.5,
      color: Colors.golden,
    );
    
    parent?.add(effect);
    
    // Reset interaction state
    isAnimating = false;
    
    // Add cooldown before next pull
    Future.delayed(const Duration(seconds: 1), () {
      canInteract = true;
    });
  }
  
  /// Change gacha type (standard, premium, etc.)
  void setGachaType(GachaType type) {
    if (!isAnimating) {
      currentGachaType = type;
      _updateVisualForType(type);
      log('Gacha type changed to: $type');
    }
  }
  
  /// Update visual appearance based on gacha type
  void _updateVisualForType(GachaType type) {
    if (!hasSprite) {
      switch (type) {
        case GachaType.standard:
          machinePaint.color = const Color(0xFFFF6B6B); // Red
          break;
        case GachaType.premium:
          machinePaint.color = const Color(0xFFFFD93D); // Gold
          break;
        case GachaType.special:
          machinePaint.color = const Color(0xFF9B59B6); // Purple
          break;
      }
    }
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    
    // Update any ongoing animations
    if (isAnimating) {
      machineShake = math.sin(dt * 20) * 2;
    } else {
      machineShake = 0;
    }
  }
  
  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.translate(machineShake, 0);
    
    if (hasSprite && sprite != null) {
      // Render sprite if available
      super.render(canvas);
      
      // Add lever overlay if needed
      _renderLeverOverlay(canvas);
    } else {
      // Render placeholder machine
      _renderPlaceholderMachine(canvas);
    }
    
    canvas.restore();
  }
  
  /// Render placeholder gacha machine
  void _renderPlaceholderMachine(Canvas canvas) {
    final center = size / 2;
    
    // Main machine body
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.x, center.y),
        width: size.x * 0.9,
        height: size.y * 0.8,
      ),
      const Radius.circular(20),
    );
    canvas.drawRRect(bodyRect, machinePaint);
    
    // Glass window
    final windowRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.x, center.y - 10),
        width: size.x * 0.6,
        height: size.y * 0.4,
      ),
      const Radius.circular(10),
    );
    canvas.drawRRect(windowRect, glassPaint);
    
    // Window border
    final borderPaint = Paint()
      ..color = Colors.grey
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(windowRect, borderPaint);
    
    // Lever
    final leverRect = Rect.fromCenter(
      center: Offset(center.x + size.x * 0.35, center.y + size.y * 0.2),
      width: 15,
      height: 40,
    );
    canvas.drawOval(leverRect, leverPaint);
    
    // Lever handle
    final handleRect = Rect.fromCenter(
      center: Offset(center.x + size.x * 0.35, center.y + size.y * 0.35),
      width: 25,
      height: 10,
    );
    canvas.drawOval(handleRect, leverPaint);
    
    // Item slot
    final slotRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.x, center.y + size.y * 0.35),
        width: size.x * 0.4,
        height: 15,
      ),
      const Radius.circular(7),
    );
    canvas.drawRRect(slotRect, slotPaint);
    
    // Machine details
    _drawMachineDetails(canvas, center);
    
    // Gacha type indicator
    _drawGachaTypeIndicator(canvas, center);
  }
  
  /// Draw machine details
  void _drawMachineDetails(Canvas canvas, Vector2 center) {
    // Control panel
    final controlPaint = Paint()..color = const Color(0xFF34495e);
    final controlRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.x - size.x * 0.25, center.y + size.y * 0.1),
        width: size.x * 0.2,
        height: size.y * 0.3,
      ),
      const Radius.circular(5),
    );
    canvas.drawRRect(controlRect, controlPaint);
    
    // Buttons on control panel
    final buttonPaint = Paint()..color = Colors.red;
    for (int i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(
          center.x - size.x * 0.25,
          center.y - size.y * 0.05 + (i * 15),
        ),
        5,
        buttonPaint,
      );
    }
    
    // Logo area
    final logoPaint = Paint()..color = Colors.white.withOpacity(0.8);
    final logoRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.x, center.y - size.y * 0.35),
        width: size.x * 0.4,
        height: 20,
      ),
      const Radius.circular(10),
    );
    canvas.drawRRect(logoRect, logoPaint);
  }
  
  /// Draw gacha type indicator
  void _drawGachaTypeIndicator(Canvas canvas, Vector2 center) {
    String typeText = '';
    Color typeColor = Colors.white;
    
    switch (currentGachaType) {
      case GachaType.standard:
        typeText = 'STANDARD';
        typeColor = Colors.white;
        break;
      case GachaType.premium:
        typeText = 'PREMIUM';
        typeColor = Colors.golden;
        break;
      case GachaType.special:
        typeText = 'SPECIAL';
        typeColor = Colors.purple;
        break;
    }
    
    final textPainter = TextPainter(
      text: TextSpan(
        text: typeText,
        style: TextStyle(
          color: typeColor,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        center.x - textPainter.width / 2,
        center.y - size.y * 0.35,
      ),
    );
  }
  
  /// Render lever overlay (when using sprites)
  void _renderLeverOverlay(Canvas canvas) {
    // Add any necessary overlays for sprite version
    if (isAnimating) {
      // Add glow effect during animation
      final glowPaint = Paint()
        ..color = Colors.white.withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 3.0);
      
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.x, size.y),
          const Radius.circular(20),
        ),
        glowPaint,
      );
    }
  }
  
  /// Show gacha result popup
  void showGachaResult(List<InventoryItem> items) {
    // This would typically be handled by a UI overlay
    // For now, just create particle effects
    
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      Color effectColor = _getColorForRarity(item.rarity);
      
      final effect = ParticleEffectComponent.createEffect(
        ParticleEffectType.sparkles,
        position + Vector2(i * 10.0 - 20, -30),
        particleCount: 8,
        duration: 2.0,
        color: effectColor,
      );
      
      parent?.add(effect);
      
      // Delay between items for dramatic effect
      Future.delayed(Duration(milliseconds: i * 300), () {
        final itemEffect = ParticleEffectComponent.createEffect(
          ParticleEffectType.hearts,
          position + Vector2(0, -40),
          particleCount: 3,
          color: effectColor,
        );
        
        parent?.add(itemEffect);
      });
    }
  }
  
  /// Get color for rarity
  Color _getColorForRarity(Rarity rarity) {
    switch (rarity) {
      case Rarity.common:
        return Colors.grey;
      case Rarity.uncommon:
        return Colors.green;
      case Rarity.rare:
        return Colors.blue;
      case Rarity.epic:
        return Colors.purple;
      case Rarity.legendary:
        return Colors.golden;
    }
  }
}

/// Gacha machine types
enum GachaType {
  standard,  // Uses coins
  premium,   // Uses premium currency
  special,   // Limited time/special events
}