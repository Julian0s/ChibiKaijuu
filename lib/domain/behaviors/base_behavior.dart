import 'package:flame/components.dart';
import '../models/kaijuu.dart';
import '../../app/blocs/kaijuu_bloc.dart';
import '../../app/blocs/kaijuu_state.dart';

/// Abstract base class for all Kaijuu behaviors
abstract class BaseBehavior extends Component with HasGameRef {
  /// Reference to the KaijuuBloc for triggering events
  KaijuuBloc? get kaijuuBloc => (gameRef as dynamic).kaijuuBloc;
  
  /// Whether this behavior is currently active
  bool isActive = true;
  
  /// Priority of this behavior (higher values execute first)
  int get behaviorPriority => 0;
  
  /// Whether this behavior should run when Kaijuu is sleeping
  bool get runWhileSleeping => false;
  
  /// How often this behavior should update (in seconds)
  double get updateInterval => 1.0;
  
  /// Timer for controlling update frequency
  double _lastUpdateTime = 0.0;
  
  @override
  void update(double dt) {
    super.update(dt);
    
    _lastUpdateTime += dt;
    
    if (_lastUpdateTime >= updateInterval && isActive) {
      _lastUpdateTime = 0.0;
      
      final kaijuu = _getCurrentKaijuu();
      if (kaijuu != null) {
        // Don't run behavior if Kaijuu is sleeping and behavior doesn't support it
        if (kaijuu.isSleeping && !runWhileSleeping) {
          return;
        }
        
        executeBehavior(kaijuu);
      }
    }
  }
  
  /// Execute the behavior logic
  void executeBehavior(Kaijuu kaijuu);
  
  /// Check if this behavior should be activated
  bool shouldActivate(Kaijuu kaijuu) => true;
  
  /// Check if this behavior should be deactivated
  bool shouldDeactivate(Kaijuu kaijuu) => false;
  
  /// Called when behavior is activated
  void onActivate(Kaijuu kaijuu) {}
  
  /// Called when behavior is deactivated
  void onDeactivate(Kaijuu kaijuu) {}
  
  /// Get current Kaijuu from the bloc
  Kaijuu? _getCurrentKaijuu() {
    final bloc = kaijuuBloc;
    if (bloc != null && bloc.state is KaijuuLoaded) {
      return (bloc.state as KaijuuLoaded).kaijuu;
    }
    return null;
  }
  
  /// Helper method to check if enough time has passed since an action
  bool hasEnoughTimePassed(DateTime? lastTime, Duration requiredInterval) {
    if (lastTime == null) return true;
    return DateTime.now().difference(lastTime) >= requiredInterval;
  }
  
  /// Helper method to calculate mood-based probability
  double getMoodBasedProbability(double mood, {
    double baseProbability = 0.1,
    double moodInfluence = 0.5,
  }) {
    // Mood ranges from 0-100, normalize to 0-1
    final normalizedMood = (mood / 100.0).clamp(0.0, 1.0);
    
    // Apply mood influence
    final moodMultiplier = 1.0 + (normalizedMood - 0.5) * moodInfluence;
    
    return (baseProbability * moodMultiplier).clamp(0.0, 1.0);
  }
  
  /// Helper method to get random boolean based on probability
  bool rollProbability(double probability) {
    return (gameRef as dynamic).children.first.dt.hashCode.abs() % 100 < (probability * 100);
  }
  
  /// Enable this behavior
  void enable() {
    isActive = true;
  }
  
  /// Disable this behavior
  void disable() {
    isActive = false;
  }
  
  /// Toggle this behavior on/off
  void toggle() {
    isActive = !isActive;
  }
}