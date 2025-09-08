import 'dart:developer';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../config/game_config.dart';
import '../../config/constants.dart';

/// Background component with parallax layers
class BackgroundComponent extends Component with HasGameRef {
  // === LAYERS ===
  List<ParallaxLayer> layers = [];
  bool hasSprites = false;
  
  // === PLACEHOLDER COLORS ===
  late Paint skyPaint;
  late Paint cloudPaint;
  late Paint groundPaint;
  late Paint treePaint;
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    priority = 1; // Should match Constants.zIndexBackground
    
    // Try to load parallax background
    await _loadParallaxBackground();
    
    // Setup placeholder visuals if sprites aren't available
    if (!hasSprites) {
      _setupPlaceholderVisuals();
    }
    
    log('BackgroundComponent loaded');
  }
  
  /// Try to load parallax background
  Future<void> _loadParallaxBackground() async {
    try {
      // Attempt to load background layers
      final backgroundLayers = [
        Constants.envBackgroundLayer,
        Constants.envMidgroundLayer,
        Constants.envForegroundLayer,
      ];
      
      for (int i = 0; i < backgroundLayers.length; i++) {
        try {
          final sprite = await game.loadSprite(
            '${Constants.envSpritesPath}${backgroundLayers[i]}'
          );
          
          final layer = ParallaxLayer(
            sprite,
            velocityMultiplier: Vector2(0.1 + (i * 0.1), 0), // Different scroll speeds
          );
          
          layers.add(layer);
        } catch (e) {
          log('Failed to load background layer ${backgroundLayers[i]}: $e');
        }
      }
      
      if (layers.isNotEmpty) {
        hasSprites = true;
        log('Loaded ${layers.length} background layers');
      }
    } catch (e) {
      log('Failed to load parallax background: $e');
      hasSprites = false;
    }
  }
  
  /// Setup placeholder visuals when sprites are not available
  void _setupPlaceholderVisuals() {
    // Sky gradient
    skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF87CEEB), // Sky blue
          Color(0xFFE0F6FF), // Light blue
        ],
      ).createShader(
        Rect.fromLTWH(0, 0, GameConfig.logicalWidth, GameConfig.logicalHeight * 0.6),
      );
    
    // Clouds
    cloudPaint = Paint()..color = Colors.white.withOpacity(0.8);
    
    // Ground
    groundPaint = Paint()..color = const Color(0xFF90EE90); // Light green
    
    // Trees/decorations
    treePaint = Paint()..color = const Color(0xFF228B22); // Forest green
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    
    // Update parallax layers if available
    for (final layer in layers) {
      // Simple horizontal scrolling
      layer.position.x -= layer.velocityMultiplier.x * dt * 10;
      
      // Loop the layer when it goes off screen
      if (layer.position.x < -GameConfig.logicalWidth) {
        layer.position.x = 0;
      }
    }
  }
  
  @override
  void render(Canvas canvas) {
    if (hasSprites && layers.isNotEmpty) {
      // Render parallax layers
      for (final layer in layers) {
        layer.sprite.render(
          canvas,
          position: layer.position,
          size: Vector2(GameConfig.logicalWidth, GameConfig.logicalHeight),
        );
      }
    } else {
      // Render placeholder background
      _renderPlaceholderBackground(canvas);
    }
  }
  
  /// Render placeholder background when sprites are not available
  void _renderPlaceholderBackground(Canvas canvas) {
    final size = Vector2(GameConfig.logicalWidth, GameConfig.logicalHeight);
    
    // Draw sky
    final skyRect = Rect.fromLTWH(0, 0, size.x, size.y * 0.7);
    canvas.drawRect(skyRect, skyPaint);
    
    // Draw clouds
    _drawClouds(canvas, size);
    
    // Draw ground
    final groundRect = Rect.fromLTWH(0, size.y * 0.7, size.x, size.y * 0.3);
    canvas.drawRect(groundRect, groundPaint);
    
    // Draw simple landscape elements
    _drawLandscapeElements(canvas, size);
  }
  
  /// Draw placeholder clouds
  void _drawClouds(Canvas canvas, Vector2 size) {
    // Simple cloud shapes
    final clouds = [
      Vector2(size.x * 0.2, size.y * 0.15),
      Vector2(size.x * 0.5, size.y * 0.25),
      Vector2(size.x * 0.8, size.y * 0.2),
    ];
    
    for (final cloudPos in clouds) {
      // Draw cloud as multiple circles
      final cloudRadius = 25.0;
      canvas.drawCircle(Offset(cloudPos.x, cloudPos.y), cloudRadius, cloudPaint);
      canvas.drawCircle(Offset(cloudPos.x - 15, cloudPos.y + 5), cloudRadius * 0.8, cloudPaint);
      canvas.drawCircle(Offset(cloudPos.x + 15, cloudPos.y + 5), cloudRadius * 0.8, cloudPaint);
      canvas.drawCircle(Offset(cloudPos.x, cloudPos.y + 10), cloudRadius * 0.9, cloudPaint);
    }
  }
  
  /// Draw simple landscape elements
  void _drawLandscapeElements(Canvas canvas, Vector2 size) {
    // Draw simple trees
    final treePositions = [
      Vector2(size.x * 0.1, size.y * 0.7),
      Vector2(size.x * 0.3, size.y * 0.7),
      Vector2(size.x * 0.7, size.y * 0.7),
      Vector2(size.x * 0.9, size.y * 0.7),
    ];
    
    for (final treePos in treePositions) {
      // Tree trunk
      final trunkPaint = Paint()..color = const Color(0xFF8B4513); // Brown
      final trunkRect = Rect.fromCenter(
        center: Offset(treePos.x, treePos.y + 15),
        width: 8,
        height: 30,
      );
      canvas.drawRect(trunkRect, trunkPaint);
      
      // Tree crown (simple circle)
      canvas.drawCircle(
        Offset(treePos.x, treePos.y - 10),
        20,
        treePaint,
      );
    }
    
    // Draw hills in the background
    _drawHills(canvas, size);
  }
  
  /// Draw background hills
  void _drawHills(Canvas canvas, Vector2 size) {
    final hillPaint = Paint()..color = const Color(0xFF9ACD32).withOpacity(0.6);
    
    final hillPath = Path();
    hillPath.moveTo(0, size.y * 0.7);
    
    // Create wavy hills
    for (double x = 0; x <= size.x; x += 50) {
      final y = size.y * 0.7 - (30 + (x / 100).sin() * 20);
      hillPath.lineTo(x, y);
    }
    
    hillPath.lineTo(size.x, size.y * 0.7);
    hillPath.close();
    
    canvas.drawPath(hillPath, hillPaint);
  }
  
  /// Change background based on time of day or game state
  void updateBackground({
    TimeOfDay timeOfDay = TimeOfDay.day,
    Weather weather = Weather.clear,
  }) {
    if (!hasSprites) {
      // Update placeholder colors based on conditions
      switch (timeOfDay) {
        case TimeOfDay.morning:
          skyPaint = Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFFB347), // Orange
                Color(0xFFE0F6FF), // Light blue
              ],
            ).createShader(
              Rect.fromLTWH(0, 0, GameConfig.logicalWidth, GameConfig.logicalHeight * 0.6),
            );
          break;
        case TimeOfDay.day:
          skyPaint = Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF87CEEB), // Sky blue
                Color(0xFFE0F6FF), // Light blue
              ],
            ).createShader(
              Rect.fromLTWH(0, 0, GameConfig.logicalWidth, GameConfig.logicalHeight * 0.6),
            );
          break;
        case TimeOfDay.evening:
          skyPaint = Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFF6347), // Tomato
                Color(0xFFFFB347), // Orange
              ],
            ).createShader(
              Rect.fromLTWH(0, 0, GameConfig.logicalWidth, GameConfig.logicalHeight * 0.6),
            );
          break;
        case TimeOfDay.night:
          skyPaint = Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF191970), // Midnight blue
                Color(0xFF483D8B), // Dark slate blue
              ],
            ).createShader(
              Rect.fromLTWH(0, 0, GameConfig.logicalWidth, GameConfig.logicalHeight * 0.6),
            );
          break;
      }
      
      // Adjust cloud opacity based on weather
      switch (weather) {
        case Weather.clear:
          cloudPaint = Paint()..color = Colors.white.withOpacity(0.8);
          break;
        case Weather.cloudy:
          cloudPaint = Paint()..color = Colors.grey.withOpacity(0.9);
          break;
        case Weather.rainy:
          cloudPaint = Paint()..color = Colors.darkGrey.withOpacity(0.95);
          break;
      }
    }
  }
}

/// Parallax layer data
class ParallaxLayer {
  final Sprite sprite;
  final Vector2 velocityMultiplier;
  Vector2 position = Vector2.zero();
  
  ParallaxLayer(this.sprite, {required this.velocityMultiplier});
}

/// Time of day enum
enum TimeOfDay {
  morning,
  day,
  evening,
  night,
}

/// Weather conditions enum
enum Weather {
  clear,
  cloudy,
  rainy,
}