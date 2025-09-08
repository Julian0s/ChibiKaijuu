import 'dart:async';
import 'dart:developer';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame_bloc/flame_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/game_config.dart';
import '../config/constants.dart';
import '../app/blocs/kaijuu_bloc.dart';
import '../app/blocs/kaijuu_event.dart';
import '../domain/services/game_save_service.dart';
import '../domain/services/local_storage_service.dart';
import 'world/game_world.dart';

/// Main game class extending FlameGame
class ChibiKaijuuGame extends FlameGame {
  
  // Blocs
  late KaijuuBloc kaijuuBloc;
  
  // Services
  late GameSaveService saveService;
  
  // Game state
  bool _isInitialized = false;
  bool _isPaused = false;
  
  // Game World
  late GameWorld gameWorld;
  
  // Timers
  late Timer _saveTimer;
  late Timer _updateTimer;
  
  @override
  bool get debugMode => false; // Set to true for debug info
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Initialize services
    await _initializeServices();
    
    // Initialize blocs
    await _initializeBlocs();
    
    // Create game world
    gameWorld = GameWorld();
    add(gameWorld);
    
    // Set up camera
    _setupCamera();
    
    // Initialize overlays
    _initializeOverlays();
    
    // Start timers
    _startTimers();
    
    _isInitialized = true;
    log('ChibiKaijuuGame initialized successfully');
  }
  
  /// Initialize all services
  Future<void> _initializeServices() async {
    final storage = LocalStorageService();
    saveService = GameSaveService(storage);
    await saveService.initialize();
  }
  
  /// Initialize all blocs
  Future<void> _initializeBlocs() async {
    kaijuuBloc = KaijuuBloc(saveService);
    await kaijuuBloc.initialize();
  }
  
  /// Setup camera properties
  void _setupCamera() {
    camera.viewfinder.visibleGameSize = Vector2(
      GameConfig.logicalWidth, 
      GameConfig.logicalHeight,
    );
    
    // Enable camera bounds if needed
    // camera.setBounds(Rectangle.fromLTWH(0, 0, GameConfig.logicalWidth, GameConfig.logicalHeight));
  }
  
  /// Initialize overlays (HUD, menus, etc.)
  void _initializeOverlays() {
    // Add main HUD overlay
    overlays.add('MainHUD');
    
    // Add loading overlay initially (will be removed when game loads)
    overlays.add('LoadingOverlay');
  }
  
  /// Start game timers
  void _startTimers() {
    // Auto-save timer
    _saveTimer = Timer(
      Constants.saveInterval.inSeconds.toDouble(),
      onTick: _autoSave,
      repeat: true,
    );
    
    // Game update timer (for real-time updates)
    _updateTimer = Timer(
      1.0, // Update every second
      onTick: _gameUpdate,
      repeat: true,
    );
  }
  
  /// Auto-save game data
  void _autoSave() {
    if (_isInitialized && !_isPaused) {
      kaijuuBloc.add(const SaveGameEvent());
    }
  }
  
  /// Regular game update (every second)
  void _gameUpdate() {
    if (_isInitialized && !_isPaused) {
      kaijuuBloc.add(const UpdateTimeEvent());
    }
  }
  
  @override
  void update(double dt) {
    if (!_isPaused) {
      super.update(dt);
      
      // Update timers
      _saveTimer.update(dt);
      _updateTimer.update(dt);
    }
  }
  
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    // Add any custom rendering here if needed
    if (debugMode) {
      _renderDebugInfo(canvas);
    }
  }
  
  /// Render debug information
  void _renderDebugInfo(Canvas canvas) {
    final paint = Paint()..color = Colors.white;
    final textPaint = TextPaint(
      style: const TextStyle(
        color: Colors.white,
        fontSize: 12,
        fontFamily: 'monospace',
      ),
    );
    
    // FPS counter
    textPaint.render(
      canvas,
      'FPS: ${(1 / 0.016).toStringAsFixed(1)}', // Simplified FPS display
      Vector2(10, 10),
    );
    
    // Component count
    textPaint.render(
      canvas,
      'Components: ${gameWorld.children.length}',
      Vector2(10, 25),
    );
  }
  
  // Input handling simplified
  void handleTap(Vector2 position) {
    if (_isPaused) return;
    
    gameWorld.handleTap(position);
  }
  
  // Game lifecycle
  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    
    // Adjust camera or UI elements if needed
    log('Game resized to: ${size.x}x${size.y}');
  }
  
  /// Pause the game
  void pauseGame() {
    _isPaused = true;
    pauseEngine();
    log('Game paused');
  }
  
  /// Resume the game
  void resumeGame() {
    _isPaused = false;
    resumeEngine();
    
    // Update time when resuming (for offline calculations)
    kaijuuBloc.add(const UpdateTimeEvent());
    
    log('Game resumed');
  }
  
  /// Show overlay
  void showOverlay(String overlayName) {
    if (!overlays.isActive(overlayName)) {
      overlays.add(overlayName);
    }
  }
  
  /// Hide overlay
  void hideOverlay(String overlayName) {
    if (overlays.isActive(overlayName)) {
      overlays.remove(overlayName);
    }
  }
  
  /// Toggle overlay
  void toggleOverlay(String overlayName) {
    if (overlays.isActive(overlayName)) {
      hideOverlay(overlayName);
    } else {
      showOverlay(overlayName);
    }
  }
  
  /// Navigate to different scenes
  void navigateToScene(String sceneName) {
    gameWorld.changeScene(sceneName);
  }
  
  /// Trigger haptic feedback
  void hapticFeedback({HapticFeedbackType type = HapticFeedbackType.lightImpact}) {
    HapticFeedback.selectionClick();
  }
  
  /// Handle app lifecycle changes
  void onAppLifecycleStateChanged(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
        pauseGame();
        _autoSave(); // Save when app goes to background
        break;
      case AppLifecycleState.resumed:
        resumeGame();
        break;
      case AppLifecycleState.detached:
        _autoSave(); // Final save before app closes
        break;
      case AppLifecycleState.hidden:
        // Handle hidden state if needed
        break;
    }
  }
  
  @override
  void onRemove() {
    // Clean up resources
    _saveTimer.stop();
    _updateTimer.stop();
    
    // Final save
    if (_isInitialized) {
      kaijuuBloc.add(const SaveGameEvent());
    }
    
    // Close blocs
    kaijuuBloc.close();
    
    log('ChibiKaijuuGame cleaned up');
    super.onRemove();
  }
}

/// Haptic feedback types
enum HapticFeedbackType {
  lightImpact,
  mediumImpact,
  heavyImpact,
  selectionClick,
}