import 'dart:developer';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../../config/game_config.dart';
import 'base_scene.dart';

/// City scene for the escape event
class CityScene extends BaseScene {
  @override
  String get sceneName => 'city';
  
  // City-specific components
  late Component cityBackground;
  late Component cityForeground;
  
  @override
  Future<void> initializeScene() async {
    // Initialize city scene-specific logic
    await _initializeCityComponents();
  }
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Set priority for city scene
    priority = 2;
    
    // Initialize city components
    await _initializeCityComponents();
    
    log('CityScene loaded');
  }
  
  /// Initialize city-specific components
  Future<void> _initializeCityComponents() async {
    // Create city background
    cityBackground = _createCityBackground();
    add(cityBackground);
    
    // Create city foreground elements
    cityForeground = _createCityForeground();
    add(cityForeground);
    
    log('City components initialized');
  }
  
  /// Create city background
  Component _createCityBackground() {
    return RectangleComponent(
      size: Vector2(GameConfig.logicalWidth, GameConfig.logicalHeight),
      paint: Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF2C3E50), // Dark blue-gray
            Color(0xFF34495E), // Darker blue-gray
            Color(0xFF1A1A1A), // Almost black
          ],
        ).createShader(
          Rect.fromLTWH(0, 0, GameConfig.logicalWidth, GameConfig.logicalHeight),
        ),
    );
  }
  
  /// Create city foreground
  Component _createCityForeground() {
    final foreground = Component();
    
    // Add city buildings silhouettes
    _addBuildingSilhouettes(foreground);
    
    // Add street elements
    _addStreetElements(foreground);
    
    // Add atmospheric effects
    _addAtmosphericEffects(foreground);
    
    return foreground;
  }
  
  /// Add building silhouettes to create city skyline
  void _addBuildingSilhouettes(Component parent) {
    final buildingData = [
      {'x': 50.0, 'width': 80.0, 'height': 200.0},
      {'x': 140.0, 'width': 60.0, 'height': 150.0},
      {'x': 210.0, 'width': 90.0, 'height': 250.0},
      {'x': 310.0, 'width': 70.0, 'height': 180.0},
      {'x': 390.0, 'width': 100.0, 'height': 220.0},
      {'x': 500.0, 'width': 65.0, 'height': 160.0},
    ];
    
    for (final building in buildingData) {
      final buildingComponent = RectangleComponent(
        position: Vector2(building['x']! as double, GameConfig.logicalHeight - building['height']! as double),
        size: Vector2(building['width']! as double, building['height']! as double),
        paint: Paint()..color = const Color(0xFF1C1C1C),
      );
      
      // Add some window lights
      _addWindowLights(buildingComponent, building);
      
      parent.add(buildingComponent);
    }
  }
  
  /// Add window lights to buildings
  void _addWindowLights(RectangleComponent building, Map<String, double> buildingData) {
    final width = buildingData['width']!;
    final height = buildingData['height']!;
    
    // Add random window lights
    for (int row = 0; row < (height / 20).floor(); row++) {
      for (int col = 0; col < (width / 15).floor(); col++) {
        // Random chance for window to be lit
        if ((row + col) % 3 == 0) {
          final window = RectangleComponent(
            position: Vector2(col * 15.0 + 5, row * 20.0 + 10),
            size: Vector2(8, 12),
            paint: Paint()..color = const Color(0xFFFFEB3B).withOpacity(0.8),
          );
          building.add(window);
        }
      }
    }
  }
  
  /// Add street-level elements
  void _addStreetElements(Component parent) {
    // Ground/street
    final street = RectangleComponent(
      position: Vector2(0, GameConfig.logicalHeight - 50),
      size: Vector2(GameConfig.logicalWidth, 50),
      paint: Paint()..color = const Color(0xFF2F2F2F),
    );
    parent.add(street);
    
    // Street lights
    _addStreetLights(parent);
    
    // Trash cans and other urban elements
    _addUrbanElements(parent);
  }
  
  /// Add street lights
  void _addStreetLights(Component parent) {
    final lightPositions = [100.0, 250.0, 400.0, 550.0];
    
    for (final x in lightPositions) {
      // Light pole
      final pole = RectangleComponent(
        position: Vector2(x, GameConfig.logicalHeight - 150),
        size: Vector2(4, 100),
        paint: Paint()..color = const Color(0xFF666666),
      );
      parent.add(pole);
      
      // Light fixture
      final light = CircleComponent(
        position: Vector2(x - 8, GameConfig.logicalHeight - 160),
        radius: 12,
        paint: Paint()..color = const Color(0xFFFFF3A0).withOpacity(0.6),
      );
      parent.add(light);
      
      // Light glow effect
      final glow = CircleComponent(
        position: Vector2(x - 15, GameConfig.logicalHeight - 167),
        radius: 25,
        paint: Paint()..color = const Color(0xFFFFF3A0).withOpacity(0.2),
      );
      parent.add(glow);
    }
  }
  
  /// Add urban elements like trash cans, benches, etc.
  void _addUrbanElements(Component parent) {
    // Trash cans
    final trashPositions = [150.0, 350.0, 500.0];
    for (final x in trashPositions) {
      final trash = RectangleComponent(
        position: Vector2(x, GameConfig.logicalHeight - 80),
        size: Vector2(20, 30),
        paint: Paint()..color = const Color(0xFF4A4A4A),
      );
      parent.add(trash);
    }
    
    // Fire hydrant
    final hydrant = RectangleComponent(
      position: Vector2(200, GameConfig.logicalHeight - 70),
      size: Vector2(15, 20),
      paint: Paint()..color = const Color(0xFFD32F2F),
    );
    parent.add(hydrant);
  }
  
  /// Add atmospheric effects like fog, particles, etc.
  void _addAtmosphericEffects(Component parent) {
    // Add some fog layers for depth
    for (int i = 0; i < 3; i++) {
      final fog = RectangleComponent(
        position: Vector2(0, GameConfig.logicalHeight * 0.4 + (i * 50)),
        size: Vector2(GameConfig.logicalWidth, 80),
        paint: Paint()
          ..color = const Color(0xFF1A1A1A).withOpacity(0.3 - (i * 0.1))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10.0),
      );
      parent.add(fog);
    }
  }
  
  @override
  void handleTap(Vector2 position) {
    log('City scene tapped at: $position');
    
    // Handle city event interactions
    _handleCityInteraction(position);
  }
  
  /// Handle interactions in the city scene
  void _handleCityInteraction(Vector2 position) {
    // This would handle the city event mini-game interactions
    // For now, just log the interaction
    
    // Check if tapped on specific city elements
    final streetLevel = GameConfig.logicalHeight - 100;
    
    if (position.y >= streetLevel) {
      log('Interacted with street level');
      // Street level interaction
    } else {
      log('Interacted with city skyline');
      // Building/skyline interaction
    }
  }
  
  @override
  void handleDrag(Vector2 position, Vector2 delta) {
    // Handle drag interactions for city event
    log('City scene dragged: $position, delta: $delta');
  }
  
  /// Update city scene
  @override
  void update(double dt) {
    super.update(dt);
    
    // Update city-specific animations
    _updateCityAnimations(dt);
  }
  
  /// Update city animations
  void _updateCityAnimations(double dt) {
    // This could include:
    // - Flickering window lights
    // - Moving fog/clouds
    // - Traffic lights changing
    // - Small ambient animations
    
    // For now, just a placeholder for future animations
  }
  
  /// Setup for city event
  void setupCityEvent() {
    log('Setting up city event in city scene');
    
    // This would setup the specific city event UI and interactions
    // For now, just ensure the scene is ready
  }
  
  /// Cleanup city event
  void cleanupCityEvent() {
    log('Cleaning up city event in city scene');
    
    // Clean up any city event specific components
  }
  
  @override
  void onRemove() {
    // Clean up city scene resources
    log('CityScene removed');
    super.onRemove();
  }
}