import 'dart:math' as math;
import 'dart:developer';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
// import 'package:flame_bloc/flame_bloc.dart';
import 'package:flutter/material.dart';
import '../../config/game_config.dart';
import '../../config/constants.dart';
import '../../app/blocs/kaijuu_bloc.dart';
import '../../app/blocs/kaijuu_state.dart';
import '../../game/chibikaijuu_game.dart';
import '../../app/blocs/kaijuu_event.dart';
import '../../domain/models/kaijuu.dart';
import '../../domain/models/currency.dart';

// Extension to access kaijuuBloc from game
extension GameExtension on HasGameRef {
  KaijuuBloc get kaijuuBloc => (gameRef as dynamic).kaijuuBloc;
}

/// Main visual component for the Kaijuu pet
class KaijuuComponent extends SpriteAnimationComponent 
    with HasGameRef {
  
  // === SPRITES E ANIMAÇÕES ===
  Map<String, SpriteAnimation> animations = {};
  String currentAnimationKey = 'idle';
  
  // === ESTADO VISUAL ===
  KaijuuState? currentKaijuuState;
  EvolutionStage currentStage = EvolutionStage.baby;
  
  // === MOVIMENTO ===
  Vector2? targetPosition;
  double moveSpeed = 50.0; // pixels per second
  bool isMoving = false;
  
  // === EFEITOS VISUAIS ===
  Timer blinkTimer = Timer(3.0, repeat: true);
  bool isBlinking = false;
  
  // === EMOTES ===
  Component? currentEmote;
  Timer emoteTimer = Timer(2.0);
  
  // === PLACEHOLDER VISUAL ===
  late Paint kaijuuPaint;
  late Paint eyePaint;
  late Paint cheekPaint;
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    size = Vector2(GameConfig.kaijuuSize, GameConfig.kaijuuSize);
    anchor = Anchor.bottomCenter;
    
    // Setup placeholder visuals (will be replaced with sprites later)
    _setupPlaceholderVisuals();
    
    // Try to load actual sprites (will fall back to placeholder if not found)
    await _loadAnimationsForStage(currentStage);
    
    // Set initial animation
    if (animations.containsKey('idle')) {
      animation = animations['idle'];
    }
    
    // Setup timers
    blinkTimer.onTick = _performBlink;
    emoteTimer.onTick = _clearEmote;
    
    log('KaijuuComponent loaded');
  }
  
  /// Setup placeholder visual paints
  void _setupPlaceholderVisuals() {
    kaijuuPaint = Paint()..color = _parseColor(GameConfig.skinColor);
    eyePaint = Paint()..color = _parseColor(GameConfig.eyesColor);
    cheekPaint = Paint()..color = _parseColor(GameConfig.cheeksColor);
  }
  
  /// Parse color from hex string
  Color _parseColor(String hexString) {
    final hex = hexString.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }
  
  /// Load animations for specific evolution stage
  Future<void> _loadAnimationsForStage(EvolutionStage stage) async {
    try {
      String prefix = _getStagePrefix(stage);
      
      // Try to load actual sprite animations
      animations['idle'] = await _loadAnimation('${prefix}_idle', 8, 0.12);
      animations['happy'] = await _loadAnimation('${prefix}_happy', 6, 0.08);
      animations['sad'] = await _loadAnimation('${prefix}_sad', 6, 0.08);
      animations['sleep'] = await _loadAnimation('${prefix}_sleep', 8, 0.12);
      animations['eat'] = await _loadAnimation('${prefix}_eat', 10, 0.08);
      animations['play'] = await _loadAnimation('${prefix}_play', 10, 0.08);
      animations['bath'] = await _loadAnimation('${prefix}_bath', 10, 0.08);
      animations['evolve'] = await _loadAnimation('${prefix}_evolve', 12, 0.07);
      
      log('Loaded animations for stage: $stage');
    } catch (e) {
      log('Failed to load sprites, using placeholder visuals: $e');
      // Will render using placeholder visuals instead
    }
  }
  
  /// Get sprite prefix for evolution stage
  String _getStagePrefix(EvolutionStage stage) {
    switch (stage) {
      case EvolutionStage.baby:
        return 'baby_kaijuu';
      case EvolutionStage.juvenile:
        return 'juvenile_kaijuu';
      case EvolutionStage.adult:
        return 'adult_kaijuu';
      case EvolutionStage.rare:
        return 'rare_kaijuu';
      case EvolutionStage.legendary:
        return 'legendary_kaijuu';
    }
  }
  
  /// Load sprite animation
  Future<SpriteAnimation> _loadAnimation(String name, int frameCount, double stepTime) async {
    try {
      final sprites = <Sprite>[];
      for (int i = 0; i < frameCount; i++) {
        final sprite = await game.loadSprite('${Constants.kaijuuSpritesPath}${name}_${i.toString().padLeft(4, '0')}.png');
        sprites.add(sprite);
      }
      
      return SpriteAnimation.spriteList(sprites, stepTime: stepTime);
    } catch (e) {
      // Create placeholder animation
      return _createPlaceholderAnimation(frameCount, stepTime);
    }
  }
  
  /// Create placeholder animation when sprites are not available
  SpriteAnimation _createPlaceholderAnimation(int frameCount, double stepTime) {
    // For now, return a simple animation that will be rendered using custom draw
    return SpriteAnimation.spriteList([], stepTime: stepTime, loop: true);
  }
  
  // Note: onNewState removed for simplified version
  // In full implementation, this would listen to KaijuuBloc state changes
  void updateFromKaijuuState(dynamic state) {
    if (state is KaijuuLoaded && state.kaijuu != null) {
      _updateVisualState(state.kaijuu!);
    }
  }
  
  /// Update visual state based on Kaijuu model
  void _updateVisualState(Kaijuu kaijuu) {
    // Update evolution stage if changed
    if (kaijuu.stage != currentStage) {
      currentStage = kaijuu.stage;
      _loadAnimationsForStage(currentStage);
    }
    
    // Update animation based on state
    _updateAnimationFromState(kaijuu.state);
    
    // Update visual effects based on mood
    _updateMoodEffects(kaijuu.attributes.mood);
    
    currentKaijuuState = KaijuuLoaded(
      kaijuu: kaijuu,
      currency: Currency.initial(),
      inventory: const [],
    );
  }
  
  /// Update animation based on Kaijuu state
  void _updateAnimationFromState(KaijuuAnimationState kaijuuState) {
    String newAnimation = switch (kaijuuState) {
      KaijuuAnimationState.idle => 'idle',
      KaijuuAnimationState.happy => 'happy',
      KaijuuAnimationState.sad => 'sad',
      KaijuuAnimationState.sleeping => 'sleep',
      KaijuuAnimationState.eating => 'eat',
      KaijuuAnimationState.playing => 'play',
      KaijuuAnimationState.bathing => 'bath',
      KaijuuAnimationState.evolving => 'evolve',
      KaijuuAnimationState.irritated => 'sad', // Use sad animation for irritated
      _ => 'idle',
    };
    
    if (newAnimation != currentAnimationKey) {
      _changeAnimation(newAnimation);
    }
  }
  
  /// Change current animation
  void _changeAnimation(String animationKey) {
    if (animations.containsKey(animationKey)) {
      animation = animations[animationKey];
      currentAnimationKey = animationKey;
      log('Changed animation to: $animationKey');
    }
  }
  
  /// Update visual effects based on mood
  void _updateMoodEffects(double mood) {
    // Change color tint based on mood
    if (mood >= 80) {
      // Happy - brighter colors
      kaijuuPaint.color = _parseColor(GameConfig.skinColor).withOpacity(1.0);
    } else if (mood <= 30) {
      // Sad - darker colors
      kaijuuPaint.color = _parseColor(GameConfig.skinColor).withOpacity(0.8);
    } else {
      // Normal
      kaijuuPaint.color = _parseColor(GameConfig.skinColor).withOpacity(0.9);
    }
  }
  
  /// Handle tap on Kaijuu
  void handleTap(Vector2 position) {
    onTapped();
  }
  
  /// Called when Kaijuu is tapped
  void onTapped() {
    // Add happiness particle effect
    _showHappinessEffect();
    
    // Trigger happy animation briefly
    _playTemporaryAnimation('happy', duration: 1.0);
    
    // Send tap event to bloc
    if (game is ChibiKaijuuGame) {
      (game as ChibiKaijuuGame).kaijuuBloc.add(const KaijuuTappedEvent());
    }
    
    log('Kaijuu tapped');
  }
  
  /// Move Kaijuu to a specific position
  void moveToPosition(Vector2 newPosition) {
    if (isMoving) return;
    
    targetPosition = newPosition;
    isMoving = true;
    log('Moving Kaijuu to position: $newPosition');
  }
  
  /// Show happiness effect particles
  void _showHappinessEffect() {
    // Create heart particle effect
    final heart = _createHeartParticle();
    parent?.add(heart);
  }
  
  /// Create a heart particle
  Component _createHeartParticle() {
    final heart = RectangleComponent(
      size: Vector2(8, 8),
      paint: Paint()..color = _parseColor(GameConfig.cheeksColor),
    );
    
    heart.position = position + Vector2(0, -size.y * 0.3);
    heart.anchor = Anchor.center;
    
    // Animate heart floating up
    final moveEffect = MoveEffect.by(
      Vector2(0, -30),
      EffectController(duration: 1.0, curve: Curves.easeOut),
    );
    
    final fadeEffect = OpacityEffect.fadeOut(
      EffectController(duration: 1.0),
    );
    
    final scaleEffect = ScaleEffect.by(
      Vector2.all(1.5),
      EffectController(duration: 0.5, alternate: true),
    );
    
    heart.add(moveEffect);
    heart.add(fadeEffect);
    heart.add(scaleEffect);
    
    // Remove after animation
    heart.add(RemoveEffect(delay: 1.0));
    
    return heart;
  }
  
  /// Play temporary animation
  void _playTemporaryAnimation(String animationKey, {double duration = 1.0}) {
    final originalAnimation = currentAnimationKey;
    
    _changeAnimation(animationKey);
    
    // Revert after duration
    Timer(duration, onTick: () {
      _changeAnimation(originalAnimation);
    });
  }
  
  /// Perform blink animation
  void _performBlink() {
    isBlinking = true;
    
    // Simple blink effect
    Timer(0.15, onTick: () {
      isBlinking = false;
    });
  }
  
  /// Clear current emote
  void _clearEmote() {
    if (currentEmote != null) {
      remove(currentEmote!);
      currentEmote = null;
    }
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    
    // Update timers
    blinkTimer.update(dt);
    emoteTimer.update(dt);
    
    // Handle movement
    if (isMoving && targetPosition != null) {
      _updateMovement(dt);
    }
  }
  
  /// Update movement towards target
  void _updateMovement(double dt) {
    final target = targetPosition!;
    final distance = target.distanceTo(position);
    
    if (distance < 5.0) {
      // Reached target
      position = target;
      targetPosition = null;
      isMoving = false;
      return;
    }
    
    // Move towards target
    final direction = (target - position)..normalize();
    final movement = direction * moveSpeed * dt;
    position += movement;
  }
  
  @override
  void render(Canvas canvas) {
    // If we have sprite animations, use them
    if (animation != null && animations.isNotEmpty) {
      super.render(canvas);
      return;
    }
    
    // Otherwise, render placeholder Kaijuu
    _renderPlaceholderKaijuu(canvas);
  }
  
  /// Render placeholder Kaijuu when sprites are not available
  void _renderPlaceholderKaijuu(Canvas canvas) {
    final center = size / 2;
    
    // Draw main body (oval)
    final bodyRect = Rect.fromCenter(
      center: Offset(center.x, center.y + 20),
      width: size.x * 0.8,
      height: size.y * 0.9,
    );
    canvas.drawOval(bodyRect, kaijuuPaint);
    
    // Draw belly
    final bellyPaint = Paint()..color = _parseColor(GameConfig.bellyColor);
    final bellyRect = Rect.fromCenter(
      center: Offset(center.x, center.y + 30),
      width: size.x * 0.5,
      height: size.y * 0.6,
    );
    canvas.drawOval(bellyRect, bellyPaint);
    
    // Draw eyes
    if (!isBlinking) {
      const eyeRadius = 8.0;
      final leftEye = Offset(center.x - 20, center.y - 10);
      final rightEye = Offset(center.x + 20, center.y - 10);
      
      canvas.drawCircle(leftEye, eyeRadius, eyePaint);
      canvas.drawCircle(rightEye, eyeRadius, eyePaint);
      
      // Draw eye highlights
      final highlightPaint = Paint()..color = _parseColor(GameConfig.eyesHighlight);
      canvas.drawCircle(leftEye + const Offset(3, -3), 3, highlightPaint);
      canvas.drawCircle(rightEye + const Offset(3, -3), 3, highlightPaint);
    }
    
    // Draw cheeks
    final leftCheek = Offset(center.x - 35, center.y + 5);
    final rightCheek = Offset(center.x + 35, center.y + 5);
    canvas.drawCircle(leftCheek, 6, cheekPaint);
    canvas.drawCircle(rightCheek, 6, cheekPaint);
    
    // Draw horn (small triangle on top)
    final hornPaint = Paint()..color = _parseColor(GameConfig.hornColor);
    final hornPath = Path();
    hornPath.moveTo(center.x, center.y - 40);
    hornPath.lineTo(center.x - 8, center.y - 25);
    hornPath.lineTo(center.x + 8, center.y - 25);
    hornPath.close();
    canvas.drawPath(hornPath, hornPaint);
    
    // Draw mood indicator (simple outline color)
    if (currentKaijuuState?.kaijuu != null) {
      final mood = currentKaijuuState!.kaijuu!.attributes.mood;
      Color moodColor = Colors.green;
      
      if (mood <= 20) {
        moodColor = Colors.red;
      } else if (mood <= 40) {
        moodColor = Colors.orange;
      } else if (mood <= 60) {
        moodColor = Colors.yellow;
      }
      
      final moodPaint = Paint()
        ..color = moodColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      
      canvas.drawOval(bodyRect, moodPaint);
    }
    
    // Add animation state indicator
    _renderStateIndicator(canvas, center);
  }
  
  /// Render state indicator (for placeholder mode)
  void _renderStateIndicator(Canvas canvas, Vector2 center) {
    if (currentKaijuuState?.kaijuu == null) return;
    
    final state = currentKaijuuState!.kaijuu!.state;
    String stateText = '';
    Color stateColor = Colors.white;
    
    switch (state) {
      case KaijuuAnimationState.sleeping:
        stateText = 'Zzz';
        stateColor = Colors.blue;
        break;
      case KaijuuAnimationState.eating:
        stateText = '♫';
        stateColor = Colors.orange;
        break;
      case KaijuuAnimationState.playing:
        stateText = '♪';
        stateColor = Colors.pink;
        break;
      case KaijuuAnimationState.bathing:
        stateText = '~';
        stateColor = Colors.lightBlue;
        break;
      case KaijuuAnimationState.happy:
        stateText = '♥';
        stateColor = Colors.red;
        break;
      case KaijuuAnimationState.sad:
        stateText = '...';
        stateColor = Colors.grey;
        break;
      case KaijuuAnimationState.irritated:
        stateText = '!';
        stateColor = Colors.red;
        break;
      default:
        return;
    }
    
    if (stateText.isNotEmpty) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: stateText,
          style: TextStyle(
            color: stateColor,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(center.x - textPainter.width / 2, center.y - 60),
      );
    }
  }
  
  @override
  void onRemove() {
    blinkTimer.stop();
    emoteTimer.stop();
    _clearEmote();
    super.onRemove();
  }
}