import 'dart:developer';
import 'package:flame/components.dart';
import '../models/kaijuu.dart';
import '../../app/blocs/kaijuu_bloc.dart';
import '../../app/blocs/kaijuu_state.dart';
import 'base_behavior.dart';
import 'attribute_decay_behavior.dart';
import 'mood_monitor_behavior.dart';
import 'idle_coin_behavior.dart';
import 'autonomous_action_behavior.dart';
import 'evolution_behavior.dart';

/// Manager component that coordinates all Kaijuu behaviors
class BehaviorManager extends Component with HasGameRef {
  /// List of all registered behaviors
  final List<BaseBehavior> _behaviors = [];
  
  /// Reference to the KaijuuBloc
  KaijuuBloc? get kaijuuBloc => (gameRef as dynamic).kaijuuBloc;
  
  /// Whether the behavior manager is active
  bool isActive = true;
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Initialize all core behaviors
    await _initializeBehaviors();
    
    priority = 1; // Low priority so it runs after visual components
    
    log('BehaviorManager initialized with ${_behaviors.length} behaviors');
  }
  
  /// Initialize all core behaviors
  Future<void> _initializeBehaviors() async {
    // Core behaviors that should always be active
    final coreBehaviors = [
      AttributeDecayBehavior(),
      MoodMonitorBehavior(),
      IdleCoinBehavior(),
      AutonomousActionBehavior(),
      EvolutionBehavior(),
    ];
    
    // Add all behaviors
    for (final behavior in coreBehaviors) {
      await addBehavior(behavior);
    }
    
    // Sort behaviors by priority (higher priority first)
    _behaviors.sort((a, b) => b.behaviorPriority.compareTo(a.behaviorPriority));
    
    log('Behaviors sorted by priority: ${_behaviors.map((b) => '${b.runtimeType}(${b.behaviorPriority})').join(', ')}');
  }
  
  /// Add a new behavior to the manager
  Future<void> addBehavior(BaseBehavior behavior) async {
    if (!_behaviors.contains(behavior)) {
      _behaviors.add(behavior);
      add(behavior);
      
      // Activate behavior if Kaijuu is available
      final kaijuu = _getCurrentKaijuu();
      if (kaijuu != null && behavior.shouldActivate(kaijuu)) {
        behavior.onActivate(kaijuu);
      }
      
      log('Added behavior: ${behavior.runtimeType}');
    }
  }
  
  /// Remove a behavior from the manager
  void removeBehavior(BaseBehavior behavior) {
    if (_behaviors.contains(behavior)) {
      final kaijuu = _getCurrentKaijuu();
      if (kaijuu != null) {
        behavior.onDeactivate(kaijuu);
      }
      
      _behaviors.remove(behavior);
      remove(behavior);
      
      log('Removed behavior: ${behavior.runtimeType}');
    }
  }
  
  /// Get behavior of specific type
  T? getBehavior<T extends BaseBehavior>() {
    for (final behavior in _behaviors) {
      if (behavior is T) {
        return behavior;
      }
    }
    return null;
  }
  
  /// Get all behaviors of specific type
  List<T> getBehaviors<T extends BaseBehavior>() {
    final result = <T>[];
    for (final behavior in _behaviors) {
      if (behavior is T) {
        result.add(behavior);
      }
    }
    return result;
  }
  
  /// Enable all behaviors
  void enableAll() {
    for (final behavior in _behaviors) {
      behavior.enable();
    }
    isActive = true;
    log('All behaviors enabled');
  }
  
  /// Disable all behaviors
  void disableAll() {
    for (final behavior in _behaviors) {
      behavior.disable();
    }
    isActive = false;
    log('All behaviors disabled');
  }
  
  /// Enable specific behavior type
  void enableBehavior<T extends BaseBehavior>() {
    final behavior = getBehavior<T>();
    if (behavior != null) {
      behavior.enable();
      log('Enabled behavior: ${behavior.runtimeType}');
    }
  }
  
  /// Disable specific behavior type
  void disableBehavior<T extends BaseBehavior>() {
    final behavior = getBehavior<T>();
    if (behavior != null) {
      behavior.disable();
      log('Disabled behavior: ${behavior.runtimeType}');
    }
  }
  
  @override
  void update(double dt) {
    if (!isActive) return;
    
    super.update(dt);
    
    // Update behavior activation/deactivation based on current Kaijuu state
    _updateBehaviorStates();
  }
  
  /// Update behavior states based on current Kaijuu
  void _updateBehaviorStates() {
    final kaijuu = _getCurrentKaijuu();
    if (kaijuu == null) return;
    
    for (final behavior in _behaviors) {
      final wasActive = behavior.isActive;
      final shouldBeActive = behavior.shouldActivate(kaijuu) && !behavior.shouldDeactivate(kaijuu);
      
      if (!wasActive && shouldBeActive) {
        behavior.enable();
        behavior.onActivate(kaijuu);
      } else if (wasActive && !shouldBeActive) {
        behavior.disable();
        behavior.onDeactivate(kaijuu);
      }
    }
  }
  
  /// Get current Kaijuu from the bloc
  Kaijuu? _getCurrentKaijuu() {
    final bloc = kaijuuBloc;
    if (bloc != null && bloc.state is KaijuuLoaded) {
      return (bloc.state as KaijuuLoaded).kaijuu;
    }
    return null;
  }
  
  /// Pause all behaviors (useful during events or special states)
  void pauseAll() {
    for (final behavior in _behaviors) {
      behavior.disable();
    }
    log('All behaviors paused');
  }
  
  /// Resume all behaviors
  void resumeAll() {
    final kaijuu = _getCurrentKaijuu();
    if (kaijuu != null) {
      for (final behavior in _behaviors) {
        if (behavior.shouldActivate(kaijuu)) {
          behavior.enable();
        }
      }
    }
    log('All behaviors resumed');
  }
  
  /// Get behavior statistics
  Map<String, dynamic> getBehaviorStats() {
    final stats = <String, dynamic>{};
    
    stats['total_behaviors'] = _behaviors.length;
    stats['active_behaviors'] = _behaviors.where((b) => b.isActive).length;
    stats['behavior_types'] = _behaviors.map((b) => b.runtimeType.toString()).toList();
    
    // Add specific behavior stats
    final idleCoinBehavior = getBehavior<IdleCoinBehavior>();
    if (idleCoinBehavior != null) {
      final kaijuu = _getCurrentKaijuu();
      if (kaijuu != null) {
        stats['coin_generation'] = idleCoinBehavior.getCoinGenerationBreakdown(kaijuu);
      }
    }
    
    final moodMonitor = getBehavior<MoodMonitorBehavior>();
    if (moodMonitor != null) {
      final kaijuu = _getCurrentKaijuu();
      if (kaijuu != null) {
        stats['mood_status'] = {
          'is_critical': moodMonitor.isMoodCritical(kaijuu),
          'is_low': moodMonitor.isMoodLow(kaijuu),
          'is_good': moodMonitor.isMoodGood(kaijuu),
          'is_excellent': moodMonitor.isMoodExcellent(kaijuu),
        };
      }
    }
    
    return stats;
  }
  
  /// Handle special events (city event, evolution, etc.)
  void handleSpecialEvent(String eventType) {
    switch (eventType) {
      case 'city_event_start':
        _handleCityEventStart();
        break;
      case 'city_event_end':
        _handleCityEventEnd();
        break;
      case 'evolution_start':
        _handleEvolutionStart();
        break;
      case 'evolution_end':
        _handleEvolutionEnd();
        break;
      case 'sleep_start':
        _handleSleepStart();
        break;
      case 'sleep_end':
        _handleSleepEnd();
        break;
      default:
        log('Unknown special event: $eventType');
    }
  }
  
  /// Handle city event start
  void _handleCityEventStart() {
    // Pause mood monitoring and autonomous actions during city event
    disableBehavior<MoodMonitorBehavior>();
    disableBehavior<AutonomousActionBehavior>();
    log('Behaviors adjusted for city event start');
  }
  
  /// Handle city event end
  void _handleCityEventEnd() {
    // Resume normal behaviors
    enableBehavior<MoodMonitorBehavior>();
    enableBehavior<AutonomousActionBehavior>();
    log('Behaviors resumed after city event');
  }
  
  /// Handle evolution start
  void _handleEvolutionStart() {
    // Pause most behaviors during evolution
    for (final behavior in _behaviors) {
      if (behavior is! EvolutionBehavior) {
        behavior.disable();
      }
    }
    log('Behaviors paused for evolution');
  }
  
  /// Handle evolution end
  void _handleEvolutionEnd() {
    // Resume all behaviors after evolution
    resumeAll();
    log('Behaviors resumed after evolution');
  }
  
  /// Handle sleep start
  void _handleSleepStart() {
    // Some behaviors continue during sleep, others don't
    // This is handled by the individual behaviors' runWhileSleeping property
    log('Adjusted behaviors for sleep state');
  }
  
  /// Handle sleep end
  void _handleSleepEnd() {
    // Resume all behaviors
    resumeAll();
    log('Behaviors resumed after sleep');
  }
  
  @override
  void onRemove() {
    // Clean up all behaviors
    for (final behavior in _behaviors) {
      final kaijuu = _getCurrentKaijuu();
      if (kaijuu != null) {
        behavior.onDeactivate(kaijuu);
      }
    }
    
    _behaviors.clear();
    log('BehaviorManager cleaned up');
    super.onRemove();
  }
}