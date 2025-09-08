import 'dart:developer';
import '../models/kaijuu.dart';
import '../../app/blocs/kaijuu_event.dart';
import '../../config/game_config.dart';
import 'base_behavior.dart';

/// Behavior that monitors mood and triggers appropriate responses
class MoodMonitorBehavior extends BaseBehavior {
  @override
  int get behaviorPriority => 90; // High priority
  
  @override
  double get updateInterval => 5.0; // Check mood every 5 seconds
  
  @override
  bool get runWhileSleeping => false; // Don't monitor mood while sleeping
  
  // Mood thresholds for different behaviors
  static const double criticalMoodThreshold = 20.0;
  static const double lowMoodThreshold = 40.0;
  static const double goodMoodThreshold = 70.0;
  static const double excellentMoodThreshold = 90.0;
  
  // Tracking for mood-based events
  DateTime? _lastMoodWarning;
  DateTime? _lastEscapeCheck;
  bool _hasTriggeredCriticalMoodEvent = false;
  
  @override
  void executeBehavior(Kaijuu kaijuu) {
    final mood = kaijuu.attributes.mood;
    
    // Check for critical mood conditions
    _checkCriticalMood(kaijuu, mood);
    
    // Check for escape event trigger
    _checkEscapeEvent(kaijuu, mood);
    
    // Trigger mood-based reactions
    _triggerMoodReactions(kaijuu, mood);
    
    // Update visual mood indicators
    _updateMoodVisuals(kaijuu, mood);
  }
  
  /// Check for critical mood conditions that need immediate attention
  void _checkCriticalMood(Kaijuu kaijuu, double mood) {
    if (mood <= criticalMoodThreshold) {
      final now = DateTime.now();
      
      // Show warning if we haven't shown one recently
      if (_lastMoodWarning == null || 
          now.difference(_lastMoodWarning!).inMinutes >= 5) {
        
        kaijuuBloc?.add(const ShowMoodWarningEvent());
        _lastMoodWarning = now;
        _hasTriggeredCriticalMoodEvent = true;
        
        log('Critical mood detected: $mood - Warning triggered');
      }
    } else if (mood > lowMoodThreshold) {
      // Reset critical mood flag when mood improves
      _hasTriggeredCriticalMoodEvent = false;
    }
  }
  
  /// Check if escape event should be triggered
  void _checkEscapeEvent(Kaijuu kaijuu, double mood) {
    if (mood <= criticalMoodThreshold && !kaijuu.isSleeping) {
      final now = DateTime.now();
      
      // Check every 30 seconds when mood is critical
      if (_lastEscapeCheck == null || 
          now.difference(_lastEscapeCheck!).inSeconds >= 30) {
        
        _lastEscapeCheck = now;
        
        // Calculate escape probability based on how long mood has been low
        final escapeProbability = _calculateEscapeProbability(kaijuu, mood);
        
        if (rollProbability(escapeProbability)) {
          kaijuuBloc?.add(const TriggerEscapeEvent());
          log('Escape event triggered due to low mood: $mood');
        }
      }
    }
  }
  
  /// Calculate probability of escape event based on mood and other factors
  double _calculateEscapeProbability(Kaijuu kaijuu, double mood) {
    // Base probability increases as mood gets worse
    double baseProbability = (criticalMoodThreshold - mood) / criticalMoodThreshold * 0.1;
    
    // Factor in how long the Kaijuu has been in critical mood
    if (_hasTriggeredCriticalMoodEvent) {
      baseProbability *= 1.5; // Increase if mood has been critical for a while
    }
    
    // Factor in evolution stage (higher stages are less likely to escape)
    final stageMultiplier = _getEscapeStageMultiplier(kaijuu.stage);
    baseProbability *= stageMultiplier;
    
    // Factor in affection level (higher affection = lower escape chance)
    final affectionMultiplier = 1.0 - (kaijuu.affection / 1000.0); // Assuming max affection is 1000
    baseProbability *= affectionMultiplier.clamp(0.1, 1.0);
    
    return baseProbability.clamp(0.01, 0.3); // Cap at 30% chance
  }
  
  /// Get escape probability multiplier based on evolution stage
  double _getEscapeStageMultiplier(EvolutionStage stage) {
    switch (stage) {
      case EvolutionStage.baby:
        return 1.5; // Babies are more likely to wander off
      case EvolutionStage.juvenile:
        return 1.2; // Juveniles are still impulsive
      case EvolutionStage.adult:
        return 1.0; // Adults have normal escape tendency
      case EvolutionStage.rare:
        return 0.8; // Rare forms are more loyal
      case EvolutionStage.legendary:
        return 0.5; // Legendary forms rarely escape
    }
  }
  
  /// Trigger mood-based reactions and behaviors
  void _triggerMoodReactions(Kaijuu kaijuu, double mood) {
    // Trigger autonomous actions based on mood
    if (mood >= excellentMoodThreshold) {
      _triggerHappyBehaviors(kaijuu);
    } else if (mood <= criticalMoodThreshold) {
      _triggerSadBehaviors(kaijuu);
    } else if (mood <= lowMoodThreshold) {
      _triggerUnhappyBehaviors(kaijuu);
    }
  }
  
  /// Trigger behaviors when Kaijuu is very happy
  void _triggerHappyBehaviors(Kaijuu kaijuu) {
    // Occasionally show happiness animations or effects
    if (rollProbability(0.1)) { // 10% chance per check
      kaijuuBloc?.add(const TriggerHappinessEffectEvent());
    }
    
    // Happy Kaijuu might play spontaneously
    if (kaijuu.state == KaijuuAnimationState.idle && rollProbability(0.05)) {
      kaijuuBloc?.add(const TriggerSpontaneousPlayEvent());
    }
  }
  
  /// Trigger behaviors when Kaijuu is sad
  void _triggerSadBehaviors(Kaijuu kaijuu) {
    // Sad Kaijuu might become lethargic
    if (kaijuu.state == KaijuuAnimationState.idle && rollProbability(0.2)) {
      kaijuuBloc?.add(const TriggerSadnessEffectEvent());
    }
    
    // Might refuse certain actions
    if (rollProbability(0.15)) {
      kaijuuBloc?.add(const TriggerMoodRefusalEvent());
    }
  }
  
  /// Trigger behaviors when Kaijuu is unhappy but not critical
  void _triggerUnhappyBehaviors(Kaijuu kaijuu) {
    // Occasionally show signs of boredom or dissatisfaction
    if (rollProbability(0.08)) {
      kaijuuBloc?.add(const TriggerBoredEffectEvent());
    }
  }
  
  /// Update visual mood indicators
  void _updateMoodVisuals(Kaijuu kaijuu, double mood) {
    // This could trigger visual effects in the game components
    // For now, we'll just log mood changes
    
    double? _lastReportedMood;
    
    if (_lastReportedMood == null || 
        (mood - _lastReportedMood!).abs() >= 10) { // Report significant mood changes
      
      log('Mood update: ${mood.toStringAsFixed(1)} (${_getMoodDescription(mood)})');
      _lastReportedMood = mood;
      
      // Trigger visual mood update event
      kaijuuBloc?.add(UpdateMoodVisualsEvent(mood));
    }
  }
  
  /// Get description for mood level
  String _getMoodDescription(double mood) {
    if (mood >= excellentMoodThreshold) {
      return 'Excellent';
    } else if (mood >= goodMoodThreshold) {
      return 'Good';
    } else if (mood >= lowMoodThreshold) {
      return 'Fair';
    } else if (mood >= criticalMoodThreshold) {
      return 'Poor';
    } else {
      return 'Critical';
    }
  }
  
  /// Check for specific mood-based conditions
  bool isMoodCritical(Kaijuu kaijuu) {
    return kaijuu.attributes.mood <= criticalMoodThreshold;
  }
  
  bool isMoodLow(Kaijuu kaijuu) {
    return kaijuu.attributes.mood <= lowMoodThreshold;
  }
  
  bool isMoodGood(Kaijuu kaijuu) {
    return kaijuu.attributes.mood >= goodMoodThreshold;
  }
  
  bool isMoodExcellent(Kaijuu kaijuu) {
    return kaijuu.attributes.mood >= excellentMoodThreshold;
  }
  
  @override
  bool shouldActivate(Kaijuu kaijuu) => true; // Always monitor mood
  
  @override
  bool shouldDeactivate(Kaijuu kaijuu) => false; // Never stop monitoring
  
  @override
  void onActivate(Kaijuu kaijuu) {
    log('Mood monitoring activated');
  }
}