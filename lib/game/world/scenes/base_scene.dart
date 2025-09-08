import 'dart:developer';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../../config/game_config.dart';

/// Base class for all game scenes
abstract class BaseScene extends PositionComponent with HasGameRef {
  // Scene state
  bool _isLoaded = false;
  bool _isActive = false;
  
  // Opacity for transitions
  double _opacity = 1.0;
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Set scene size
    size = Vector2(GameConfig.logicalWidth, GameConfig.logicalHeight);
    
    // Initialize scene-specific content
    await initializeScene();
    
    _isLoaded = true;
    log('${runtimeType} scene loaded');
  }
  
  /// Initialize scene-specific content
  /// Override this method in derived classes
  Future<void> initializeScene();
  
  /// Called when scene becomes active
  void onSceneActivated() {
    _isActive = true;
    log('${runtimeType} scene activated');
  }
  
  /// Called when scene becomes inactive
  void onSceneDeactivated() {
    _isActive = false;
    log('${runtimeType} scene deactivated');
  }
  
  /// Handle tap input
  void handleTap(Vector2 position) {
    if (!_isActive) return;
    onTap(position);
  }
  
  /// Handle drag input
  void handleDrag(Vector2 position, Vector2 delta) {
    if (!_isActive) return;
    onDrag(position, delta);
  }
  
  /// Override for scene-specific tap handling
  void onTap(Vector2 position) {}
  
  /// Override for scene-specific drag handling
  void onDrag(Vector2 position, Vector2 delta) {}
  
  /// Get/set opacity for transitions
  double get opacity => _opacity;
  set opacity(double value) {
    _opacity = value.clamp(0.0, 1.0);
    // Apply opacity to all children
    _applyOpacityToChildren();
  }
  
  /// Apply opacity to all child components
  void _applyOpacityToChildren() {
    for (final child in children) {
      if (child is HasPaint) {
        final paint = (child as HasPaint).paint;
        paint.color = paint.color.withOpacity(_opacity);
      }
    }
  }
  
  @override
  void update(double dt) {
    if (_isActive) {
      super.update(dt);
      updateScene(dt);
    }
  }
  
  /// Override for scene-specific update logic
  void updateScene(double dt) {}
  
  @override
  void render(Canvas canvas) {
    if (_opacity > 0) {
      canvas.save();
      
      // Apply opacity
      if (_opacity < 1.0) {
        canvas.saveLayer(
          Rect.fromLTWH(0, 0, size.x, size.y),
          Paint()..color = Color.fromRGBO(255, 255, 255, _opacity),
        );
      }
      
      super.render(canvas);
      renderScene(canvas);
      
      canvas.restore();
    }
  }
  
  /// Override for scene-specific rendering
  void renderScene(Canvas canvas) {}
  
  /// Check if scene is fully loaded
  bool get isLoaded => _isLoaded;
  
  /// Check if scene is active
  bool get isActive => _isActive;
  
  /// Get scene name (override in derived classes)
  String get sceneName => runtimeType.toString();
  
  /// Clean up scene resources
  void cleanupScene() {
    log('${runtimeType} scene cleaned up');
  }
  
  @override
  void onRemove() {
    cleanupScene();
    super.onRemove();
  }
}

/// Mixin for scenes that support parallax backgrounds
mixin ParallaxScene on BaseScene {
  final List<ParallaxComponent> _parallaxLayers = [];
  
  /// Add a parallax layer  
  Future<void> addParallaxLayer({
    required String imagePath,
    required Vector2 velocity,
    double priority = 0,
  }) async {
    // Placeholder - parallax functionality will be implemented later
    log('Parallax layer requested: $imagePath');
  }
  
  /// Remove all parallax layers
  void clearParallaxLayers() {
    for (final layer in _parallaxLayers) {
      remove(layer);
    }
    _parallaxLayers.clear();
  }
  
  @override
  void cleanupScene() {
    clearParallaxLayers();
    super.cleanupScene();
  }
}

/// Mixin for scenes that can handle UI interactions
mixin InteractiveScene on BaseScene {
  final List<PositionComponent> _interactiveElements = [];
  
  /// Add an interactive element
  void addInteractiveElement(PositionComponent element) {
    _interactiveElements.add(element);
    add(element);
  }
  
  /// Remove an interactive element
  void removeInteractiveElement(PositionComponent element) {
    _interactiveElements.remove(element);
    remove(element);
  }
  
  @override
  void onTap(Vector2 position) {
    // Check if tap hits any interactive element
    for (final element in _interactiveElements.reversed) {
      if (element.containsPoint(position)) {
        onElementTapped(element, position);
        return;
      }
    }
    
    // No element was tapped
    onEmptyAreaTapped(position);
  }
  
  /// Called when an interactive element is tapped
  void onElementTapped(PositionComponent element, Vector2 position) {}
  
  /// Called when an empty area is tapped
  void onEmptyAreaTapped(Vector2 position) {}
  
  @override
  void cleanupScene() {
    _interactiveElements.clear();
    super.cleanupScene();
  }
}