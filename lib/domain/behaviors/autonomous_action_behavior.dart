import 'dart:developer';
import '../models/kaijuu.dart';
import '../../app/blocs/kaijuu_event.dart';
import '../../config/game_config.dart';
import 'base_behavior.dart';

/// Behavior that triggers autonomous actions based on Kaijuu's needs
class AutonomousActionBehavior extends BaseBehavior {
  @override
  int get behaviorPriority => 70; // Medium priority
  
  @override
  double get updateInterval => 15.0; // Check every 15 seconds
  
  @override
  bool get runWhileSleeping => false; // No autonomous actions while sleeping
  
  // Thresholds for triggering autonomous actions
  static const double criticalAttributeThreshold = 25.0;
  static const double lowAttributeThreshold = 40.0;
  
  // Cooldowns for actions
  DateTime? _lastAutonomousAction;
  static const Duration actionCooldown = Duration(minutes: 2);
  
  @override
  void executeBehavior(Kaijuu kaijuu) {
    // Don't take autonomous actions if recently acted
    if (_lastAutonomousAction != null && 
        DateTime.now().difference(_lastAutonomousAction!) < actionCooldown) {
      return;
    }
    
    // Check for critical needs first
    if (_handleCriticalNeeds(kaijuu)) {
      return;
    }
    
    // Then check for general low attributes
    if (_handleLowAttributes(kaijuu)) {
      return;
    }
    
    // Finally, check for spontaneous actions
    _handleSpontaneousActions(kaijuu);
  }
  
  /// Handle critical attribute needs (below 25%)
  bool _handleCriticalNeeds(Kaijuu kaijuu) {
    final attributes = kaijuu.attributes;
    
    // Check each attribute and trigger appropriate action
    if (attributes.hunger <= criticalAttributeThreshold) {
      _triggerAutonomousAction(kaijuu, AutonomousActionType.criticalFeed);
      return true;
    }
    
    if (attributes.energy <= criticalAttributeThreshold && !kaijuu.isSleeping) {
      _triggerAutonomousAction(kaijuu, AutonomousActionType.criticalSleep);
      return true;
    }
    
    if (attributes.hygiene <= criticalAttributeThreshold) {
      _triggerAutonomousAction(kaijuu, AutonomousActionType.criticalBath);
      return true;
    }
    
    if (attributes.fun <= criticalAttributeThreshold) {
      _triggerAutonomousAction(kaijuu, AutonomousActionType.criticalPlay);
      return true;
    }
    
    return false;
  }
  
  /// Handle low attribute needs (below 40%)
  bool _handleLowAttributes(Kaijuu kaijuu) {
    final attributes = kaijuu.attributes;
    
    // Prioritize based on which attribute is lowest
    final attributeValues = {
      'hunger': attributes.hunger,
      'energy': attributes.energy,
      'hygiene': attributes.hygiene,
      'fun': attributes.fun,
    };
    
    // Find the lowest attribute
    final lowestAttribute = attributeValues.entries
        .where((entry) => entry.value <= lowAttributeThreshold)
        .reduce((a, b) => a.value < b.value ? a : b);
    
    // Apply mood-based probability
    final probability = getMoodBasedProbability(
      attributes.mood,
      baseProbability: 0.3,
      moodInfluence: 0.4,
    );
    
    if (rollProbability(probability)) {
      switch (lowestAttribute.key) {
        case 'hunger':
          _triggerAutonomousAction(kaijuu, AutonomousActionType.feed);
          return true;
        case 'energy':
          if (!kaijuu.isSleeping) {
            _triggerAutonomousAction(kaijuu, AutonomousActionType.rest);
            return true;
          }
          break;
        case 'hygiene':
          _triggerAutonomousAction(kaijuu, AutonomousActionType.clean);
          return true;
        case 'fun':
          _triggerAutonomousAction(kaijuu, AutonomousActionType.play);
          return true;
      }
    }
    
    return false;
  }
  
  /// Handle spontaneous actions when needs are met
  void _handleSpontaneousActions(Kaijuu kaijuu) {
    final mood = kaijuu.attributes.mood;
    
    // Higher mood = more likely to do spontaneous actions
    if (mood >= 70) {
      final probability = getMoodBasedProbability(
        mood,
        baseProbability: 0.1,
        moodInfluence: 0.3,
      );
      
      if (rollProbability(probability)) {
        final spontaneousActions = [
          AutonomousActionType.explore,
          AutonomousActionType.playful,
          AutonomousActionType.stretch,
          AutonomousActionType.vocalize,
        ];
        
        final randomAction = spontaneousActions[
          DateTime.now().millisecondsSinceEpoch % spontaneousActions.length
        ];
        
        _triggerAutonomousAction(kaijuu, randomAction);
      }
    }
  }
  
  /// Trigger an autonomous action
  void _triggerAutonomousAction(Kaijuu kaijuu, AutonomousActionType actionType) {
    _lastAutonomousAction = DateTime.now();
    
    switch (actionType) {
      case AutonomousActionType.criticalFeed:
      case AutonomousActionType.feed:
        kaijuuBloc?.add(const AutonomousFeedEvent());
        log('Autonomous action: Feed (${actionType.name})');
        break;
        
      case AutonomousActionType.criticalSleep:
      case AutonomousActionType.rest:
        kaijuuBloc?.add(const AutonomousSleepEvent());
        log('Autonomous action: Sleep (${actionType.name})');
        break;
        
      case AutonomousActionType.criticalBath:
      case AutonomousActionType.clean:
        kaijuuBloc?.add(const AutonomousBathEvent());
        log('Autonomous action: Bath (${actionType.name})');
        break;
        
      case AutonomousActionType.criticalPlay:
      case AutonomousActionType.play:
      case AutonomousActionType.playful:
        kaijuuBloc?.add(const AutonomousPlayEvent());
        log('Autonomous action: Play (${actionType.name})');
        break;
        
      case AutonomousActionType.explore:
        kaijuuBloc?.add(const AutonomousExploreEvent());
        log('Autonomous action: Explore');
        break;
        
      case AutonomousActionType.stretch:
        kaijuuBloc?.add(const AutonomousStretchEvent());
        log('Autonomous action: Stretch');
        break;
        
      case AutonomousActionType.vocalize:
        kaijuuBloc?.add(const AutonomousVocalizeEvent());
        log('Autonomous action: Vocalize');
        break;
    }
  }
  
  /// Get action recommendation for player
  AutonomousActionType? getActionRecommendation(Kaijuu kaijuu) {
    final attributes = kaijuu.attributes;
    
    // Check for critical needs first
    if (attributes.hunger <= criticalAttributeThreshold) {
      return AutonomousActionType.criticalFeed;
    }
    if (attributes.energy <= criticalAttributeThreshold) {
      return AutonomousActionType.criticalSleep;
    }
    if (attributes.hygiene <= criticalAttributeThreshold) {
      return AutonomousActionType.criticalBath;
    }
    if (attributes.fun <= criticalAttributeThreshold) {
      return AutonomousActionType.criticalPlay;
    }
    
    // Then check for low needs
    if (attributes.hunger <= lowAttributeThreshold) {
      return AutonomousActionType.feed;
    }
    if (attributes.energy <= lowAttributeThreshold) {
      return AutonomousActionType.rest;
    }
    if (attributes.hygiene <= lowAttributeThreshold) {
      return AutonomousActionType.clean;
    }
    if (attributes.fun <= lowAttributeThreshold) {
      return AutonomousActionType.play;
    }
    
    return null; // No immediate action needed
  }
  
  /// Get urgency level for current needs
  ActionUrgency getActionUrgency(Kaijuu kaijuu) {
    final attributes = kaijuu.attributes;
    
    if (attributes.hunger <= criticalAttributeThreshold ||
        attributes.energy <= criticalAttributeThreshold ||
        attributes.hygiene <= criticalAttributeThreshold ||
        attributes.fun <= criticalAttributeThreshold) {
      return ActionUrgency.critical;
    }
    
    if (attributes.hunger <= lowAttributeThreshold ||
        attributes.energy <= lowAttributeThreshold ||
        attributes.hygiene <= lowAttributeThreshold ||
        attributes.fun <= lowAttributeThreshold) {
      return ActionUrgency.high;
    }
    
    if (attributes.mood <= 40) {
      return ActionUrgency.medium;
    }
    
    return ActionUrgency.low;
  }
  
  /// Check if autonomous actions are blocked
  bool areActionsBlocked(Kaijuu kaijuu) {
    // Actions are blocked during certain states
    return kaijuu.state == KaijuuAnimationState.evolving || 
           kaijuu.escapeEventEndTime != null; // During city event
  }
  
  @override
  bool shouldActivate(Kaijuu kaijuu) {
    return !areActionsBlocked(kaijuu);
  }
  
  @override
  bool shouldDeactivate(Kaijuu kaijuu) {
    return areActionsBlocked(kaijuu);
  }
  
  @override
  void onActivate(Kaijuu kaijuu) {
    log('Autonomous actions activated');
  }
  
  @override
  void onDeactivate(Kaijuu kaijuu) {
    log('Autonomous actions deactivated');
  }
}

/// Types of autonomous actions
enum AutonomousActionType {
  // Critical actions (immediate need)
  criticalFeed,
  criticalSleep,
  criticalBath,
  criticalPlay,
  
  // Regular actions (low need)
  feed,
  rest,
  clean,
  play,
  
  // Spontaneous actions (high mood)
  explore,
  playful,
  stretch,
  vocalize,
}

/// Urgency levels for actions
enum ActionUrgency {
  critical,
  high,
  medium,
  low,
}