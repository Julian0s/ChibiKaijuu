import 'dart:developer';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import '../../config/game_config.dart';
import '../../domain/behaviors/behavior_manager.dart';
import 'scenes/habitat_scene.dart';
import 'scenes/city_scene.dart';
import 'scenes/base_scene.dart';

/// Main game world that manages different scenes
class GameWorld extends World with HasGameRef {
  // Current scene
  BaseScene? _currentScene;
  
  // Scene registry
  final Map<String, BaseScene Function()> _sceneFactories = {};
  
  // Scene transition state
  bool _isTransitioning = false;
  
  // Behavior manager
  late BehaviorManager behaviorManager;
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Initialize behavior manager
    behaviorManager = BehaviorManager();
    add(behaviorManager);
    
    // Register all scenes
    _registerScenes();
    
    // Load initial scene
    await changeScene('habitat');
    
    log('GameWorld initialized with habitat scene and behavior manager');
  }
  
  /// Register all available scenes
  void _registerScenes() {
    _sceneFactories['habitat'] = () => HabitatScene();
    _sceneFactories['city'] = () => CityScene();
    
    log('Registered ${_sceneFactories.length} scenes');
  }
  
  /// Change to a different scene
  Future<void> changeScene(String sceneName) async {
    if (_isTransitioning) {
      log('Scene transition already in progress');
      return;
    }
    
    final sceneFactory = _sceneFactories[sceneName];
    if (sceneFactory == null) {
      log('Scene not found: $sceneName');
      return;
    }
    
    _isTransitioning = true;
    log('Changing scene to: $sceneName');
    
    try {
      // Create new scene
      final newScene = sceneFactory();
      
      // Fade out current scene if exists
      if (_currentScene != null) {
        await _fadeOutScene(_currentScene!);
        remove(_currentScene!);
      }
      
      // Set and load new scene
      _currentScene = newScene;
      add(_currentScene!);
      await _currentScene!.mounted;
      
      // Fade in new scene
      await _fadeInScene(_currentScene!);
      
      log('Scene changed to: $sceneName');
    } catch (e) {
      log('Error changing scene: $e');
    } finally {
      _isTransitioning = false;
    }
  }
  
  /// Fade out scene transition
  Future<void> _fadeOutScene(BaseScene scene) async {
    const duration = 0.3;
    
    final effect = OpacityEffect.fadeOut(
      EffectController(duration: duration),
    );
    
    scene.add(effect);
    await effect.completed;
  }
  
  /// Fade in scene transition
  Future<void> _fadeInScene(BaseScene scene) async {
    const duration = 0.3;
    
    // Start with transparent
    scene.opacity = 0.0;
    
    final effect = OpacityEffect.fadeIn(
      EffectController(duration: duration),
    );
    
    scene.add(effect);
    await effect.completed;
  }
  
  /// Handle tap input
  void handleTap(Vector2 position) {
    if (_isTransitioning || _currentScene == null) return;
    
    // Convert to local coordinates if needed
    final localPosition = position;
    
    _currentScene!.handleTap(localPosition);
  }
  
  /// Handle drag input
  void handleDrag(Vector2 position, Vector2 delta) {
    if (_isTransitioning || _currentScene == null) return;
    
    _currentScene!.handleDrag(position, delta);
  }
  
  /// Get current scene name
  String? get currentSceneName {
    if (_currentScene is HabitatScene) return 'habitat';
    if (_currentScene is CityScene) return 'city';
    return null;
  }
  
  /// Check if scene exists
  bool hasScene(String sceneName) {
    return _sceneFactories.containsKey(sceneName);
  }
  
  /// Get available scene names
  List<String> get availableScenes {
    return _sceneFactories.keys.toList();
  }
  
  /// Force immediate scene change (no transition)
  void forceChangeScene(String sceneName) {
    if (_currentScene != null) {
      remove(_currentScene!);
    }
    
    final sceneFactory = _sceneFactories[sceneName];
    if (sceneFactory != null) {
      _currentScene = sceneFactory();
      add(_currentScene!);
      log('Force changed scene to: $sceneName');
    }
  }
  
  /// Update method called by game loop
  @override
  void update(double dt) {
    super.update(dt);
    
    // Update current scene
    _currentScene?.update(dt);
  }
  
  /// Render method called by game loop
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    // Custom world rendering if needed
  }
  
  @override
  void onRemove() {
    // Clean up current scene
    if (_currentScene != null) {
      remove(_currentScene!);
      _currentScene = null;
    }
    
    log('GameWorld cleaned up');
    super.onRemove();
  }
}