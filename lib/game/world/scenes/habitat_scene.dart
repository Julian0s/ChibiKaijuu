import 'dart:developer';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import '../../../config/game_config.dart';
import '../../../config/constants.dart';
import '../../../domain/components/kaijuu_component.dart';
import '../../../domain/components/shadow_component.dart';
import '../../../domain/components/platform_component.dart';
import 'base_scene.dart';

/// The main habitat scene where the Kaijuu lives
class HabitatScene extends BaseScene with ParallaxScene, InteractiveScene {
  
  // Main components
  late KaijuuComponent kaijuuComponent;
  late ShadowComponent shadowComponent;
  late PlatformComponent platformComponent;
  
  // Environmental elements
  final List<Component> _environmentElements = [];
  
  @override
  String get sceneName => 'habitat';
  
  @override
  Future<void> initializeScene() async {
    // Load parallax background layers
    await _setupParallaxBackground();
    
    // Create platform
    await _createPlatform();
    
    // Create shadow
    await _createShadow();
    
    // Create Kaijuu
    await _createKaijuu();
    
    // Add environmental decorations
    await _addEnvironmentalElements();
    
    log('Habitat scene initialized');
  }
  
  /// Setup parallax background layers
  Future<void> _setupParallaxBackground() async {
    // Sky layer (furthest back, slowest)
    await addParallaxLayer(
      imagePath: '${Constants.envSpritesPath}${Constants.habitatSkyLayer}',
      velocity: Vector2.zero(), // Static sky
      priority: 0,
    );
    
    // Clouds layer
    await addParallaxLayer(
      imagePath: '${Constants.envSpritesPath}${Constants.habitatCloudsLayer}',
      velocity: Vector2(-5, 0), // Slow moving clouds
      priority: 1,
    );
    
    // Hills layer
    await addParallaxLayer(
      imagePath: '${Constants.envSpritesPath}${Constants.habitatHillsLayer}',
      velocity: Vector2(-10, 0), // Medium speed hills
      priority: 2,
    );
    
    // Trees layer (closest background)
    await addParallaxLayer(
      imagePath: '${Constants.envSpritesPath}${Constants.habitatTreesLayer}',
      velocity: Vector2(-15, 0), // Faster moving trees
      priority: 3,
    );
  }
  
  /// Create the platform where Kaijuu sits
  Future<void> _createPlatform() async {
    platformComponent = PlatformComponent();
    platformComponent.position = Vector2(
      GameConfig.logicalWidth / 2,
      GameConfig.logicalHeight * 0.75, // 75% down from top
    );
    platformComponent.priority = Constants.zIndexPlatform.round();
    
    add(platformComponent);
    addInteractiveElement(platformComponent);
  }
  
  /// Create the shadow under Kaijuu
  Future<void> _createShadow() async {
    shadowComponent = ShadowComponent();
    shadowComponent.position = Vector2(
      GameConfig.logicalWidth / 2,
      platformComponent.position.y + 20, // Slightly below platform
    );
    shadowComponent.priority = Constants.zIndexShadow.round();
    
    add(shadowComponent);
  }
  
  /// Create the main Kaijuu component
  Future<void> _createKaijuu() async {
    kaijuuComponent = KaijuuComponent();
    kaijuuComponent.position = Vector2(
      GameConfig.logicalWidth / 2,
      platformComponent.position.y - 40, // Above platform
    );
    kaijuuComponent.priority = Constants.zIndexKaijuu.round();
    
    add(kaijuuComponent);
    addInteractiveElement(kaijuuComponent);
  }
  
  /// Add environmental decorative elements
  Future<void> _addEnvironmentalElements() async {
    // Add some grass patches
    await _addGrassPatches();
    
    // Add floating particles (optional)
    _addAmbientParticles();
  }
  
  /// Add grass patches around the platform
  Future<void> _addGrassPatches() async {
    // Create simple colored rectangles as placeholder grass
    final grassPositions = [
      Vector2(50, platformComponent.position.y + 30),
      Vector2(120, platformComponent.position.y + 25),
      Vector2(GameConfig.logicalWidth - 80, platformComponent.position.y + 35),
      Vector2(GameConfig.logicalWidth - 150, platformComponent.position.y + 28),
    ];
    
    for (final pos in grassPositions) {
      final grass = RectangleComponent(
        size: Vector2(8, 12),
        paint: Paint()..color = const Color(0xFF4CAF50),
      );
      grass.position = pos;
      grass.anchor = Anchor.bottomCenter;
      grass.priority = (Constants.zIndexBackground + 1).round();
      
      add(grass);
      _environmentElements.add(grass);
    }
  }
  
  /// Add ambient particles for atmosphere
  void _addAmbientParticles() {
    // Create a simple particle system for floating specks
    final particleCount = 8;
    
    for (int i = 0; i < particleCount; i++) {
      final particle = CircleComponent(
        radius: 1.5,
        paint: Paint()..color = Colors.white.withOpacity(0.6),
      );
      
      particle.position = Vector2(
        (GameConfig.logicalWidth * i / particleCount) + (i * 15),
        GameConfig.logicalHeight * 0.3 + (i % 3) * 20,
      );
      
      particle.priority = Constants.zIndexEffects.round();
      
      // Add gentle floating animation
      final moveEffect = MoveEffect.by(
        Vector2(0, -10),
        EffectController(
          duration: 3.0 + (i * 0.5),
          alternate: true,
          infinite: true,
        ),
      );
      
      particle.add(moveEffect);
      add(particle);
      _environmentElements.add(particle);
    }
  }
  
  @override
  void onElementTapped(PositionComponent element, Vector2 position) {
    if (element == kaijuuComponent) {
      _handleKaijuuTapped(position);
    } else if (element == platformComponent) {
      _handlePlatformTapped(position);
    }
  }
  
  @override
  void onEmptyAreaTapped(Vector2 position) {
    log('Empty area tapped at: $position');
    // Maybe show a gentle ripple effect or something
    _showTapEffect(position);
  }
  
  /// Handle tapping on the Kaijuu
  void _handleKaijuuTapped(Vector2 position) {
    log('Kaijuu tapped at: $position');
    
    // Make Kaijuu react to tap
    kaijuuComponent.onTapped();
    
    // Add some visual feedback
    _showTapEffect(position);
  }
  
  /// Handle tapping on the platform
  void _handlePlatformTapped(Vector2 position) {
    log('Platform tapped at: $position');
    
    // Maybe make Kaijuu move to tapped position
    kaijuuComponent.moveToPosition(position);
  }
  
  /// Show visual effect at tap position
  void _showTapEffect(Vector2 position) {
    final effect = CircleComponent(
      radius: 5,
      paint: Paint()
        ..color = Colors.white.withOpacity(0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    
    effect.position = position;
    effect.anchor = Anchor.center;
    effect.priority = Constants.zIndexEffects.round();
    
    // Scale up and fade out
    final scaleEffect = ScaleEffect.by(
      Vector2.all(3.0),
      EffectController(duration: 0.3),
    );
    
    final fadeEffect = OpacityEffect.fadeOut(
      EffectController(duration: 0.3),
    );
    
    effect.add(scaleEffect);
    effect.add(fadeEffect);
    
    // Remove after animation
    effect.add(
      RemoveEffect(
        delay: 0.3,
      ),
    );
    
    add(effect);
  }
  
  @override
  void updateScene(double dt) {
    super.updateScene(dt);
    
    // Update shadow position to follow Kaijuu
    shadowComponent.position = Vector2(
      kaijuuComponent.position.x,
      platformComponent.position.y + 20,
    );
    
    // Update any environmental animations
    _updateEnvironmentalElements(dt);
  }
  
  /// Update environmental element animations
  void _updateEnvironmentalElements(double dt) {
    // Simple wind effect on grass
    final windStrength = 0.5;
    final windPhase = (DateTime.now().millisecondsSinceEpoch * 0.001) % (2 * 3.14159);
    
    for (final element in _environmentElements) {
      if (element is RectangleComponent && element.size.y > 10) {
        // This is likely a grass patch
        element.angle = windStrength * 0.1 * (windPhase % 1);
      }
    }
  }
  
  @override
  void cleanupScene() {
    // Clean up environmental elements
    for (final element in _environmentElements) {
      remove(element);
    }
    _environmentElements.clear();
    
    super.cleanupScene();
  }
}