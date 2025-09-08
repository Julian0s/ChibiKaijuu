import 'dart:developer';
import '../models/kaijuu.dart';
import '../../app/blocs/kaijuu_event.dart';
import '../../config/game_config.dart';
import 'base_behavior.dart';

/// Behavior that handles natural attribute decay over time
class AttributeDecayBehavior extends BaseBehavior {
  @override
  int get behaviorPriority => 100; // High priority - should run first
  
  @override
  double get updateInterval => 10.0; // Update every 10 seconds
  
  @override
  bool get runWhileSleeping => true; // Attributes decay even while sleeping
  
  @override
  void executeBehavior(Kaijuu kaijuu) {
    _processAttributeDecay(kaijuu);
  }
  
  /// Process natural attribute decay
  void _processAttributeDecay(Kaijuu kaijuu) {
    final now = DateTime.now();
    final timeSinceLastUpdate = now.difference(kaijuu.lastUpdated);
    final minutesPassed = timeSinceLastUpdate.inMinutes;
    
    if (minutesPassed == 0) return;
    
    // Calculate decay based on time passed
    final decayAmount = _calculateDecayAmount(kaijuu, minutesPassed);
    
    // Apply different decay rates based on Kaijuu state
    final decayMultiplier = _getDecayMultiplier(kaijuu);
    
    final actualDecay = (decayAmount * decayMultiplier).round();
    
    if (actualDecay > 0) {
      // Trigger decay event
      kaijuuBloc?.add(AttributeDecayEvent(
        hungerDecay: _calculateSpecificDecay(actualDecay.toDouble(), AttributeType.hunger, kaijuu),
        funDecay: _calculateSpecificDecay(actualDecay.toDouble(), AttributeType.fun, kaijuu),
        hygieneDecay: _calculateSpecificDecay(actualDecay.toDouble(), AttributeType.hygiene, kaijuu),
        energyDecay: _calculateSpecificDecay(actualDecay.toDouble(), AttributeType.energy, kaijuu),
      ));
      
      log('Applied attribute decay: ${actualDecay} points over ${minutesPassed} minutes');
    }
  }
  
  /// Calculate base decay amount based on time passed
  double _calculateDecayAmount(Kaijuu kaijuu, int minutesPassed) {
    // Base decay rate from config
    double baseDecay = GameConfig.attributeDecayRate * minutesPassed;
    
    // Apply evolution stage modifier
    final stageMultiplier = _getStageDecayMultiplier(kaijuu.stage);
    
    return baseDecay * stageMultiplier;
  }
  
  /// Get decay multiplier based on Kaijuu's current state
  double _getDecayMultiplier(Kaijuu kaijuu) {
    switch (kaijuu.state) {
      case KaijuuAnimationState.sleeping:
        return 0.5; // Slower decay while sleeping
      case KaijuuAnimationState.playing:
        return 1.5; // Faster decay while playing
      case KaijuuAnimationState.eating:
        return 0.8; // Slightly slower decay while eating
      case KaijuuAnimationState.bathing:
        return 0.9; // Slightly slower decay while bathing
      case KaijuuAnimationState.irritated:
        return 1.3; // Faster decay when irritated
      case KaijuuAnimationState.sad:
        return 1.2; // Faster decay when sad
      default:
        return 1.0; // Normal decay rate
    }
  }
  
  /// Get decay multiplier based on evolution stage
  double _getStageDecayMultiplier(EvolutionStage stage) {
    switch (stage) {
      case EvolutionStage.baby:
        return 1.2; // Babies need more attention
      case EvolutionStage.juvenile:
        return 1.0; // Normal decay
      case EvolutionStage.adult:
        return 0.9; // Adults are more self-sufficient
      case EvolutionStage.rare:
        return 0.8; // Rare forms are more resilient
      case EvolutionStage.legendary:
        return 0.7; // Legendary forms are very resilient
    }
  }
  
  /// Calculate specific decay for each attribute type
  int _calculateSpecificDecay(double baseDecay, AttributeType attributeType, Kaijuu kaijuu) {
    double multiplier = 1.0;
    
    switch (attributeType) {
      case AttributeType.hunger:
        // Hunger decays faster when active
        if (kaijuu.state == KaijuuAnimationState.playing || kaijuu.state == KaijuuAnimationState.bathing) {
          multiplier = 1.3;
        }
        break;
        
      case AttributeType.fun:
        // Fun decays faster when bored or sleeping
        if (kaijuu.state == KaijuuAnimationState.idle || kaijuu.state == KaijuuAnimationState.sleeping) {
          multiplier = 1.2;
        }
        break;
        
      case AttributeType.hygiene:
        // Hygiene decays faster when playing or eating
        if (kaijuu.state == KaijuuAnimationState.playing || kaijuu.state == KaijuuAnimationState.eating) {
          multiplier = 1.4;
        }
        break;
        
      case AttributeType.energy:
        // Energy decays much faster when active, recovers while sleeping
        if (kaijuu.state == KaijuuAnimationState.sleeping) {
          // Energy recovers while sleeping
          return -((baseDecay * 0.8).round()); // Negative decay = recovery
        } else if (kaijuu.state == KaijuuAnimationState.playing) {
          multiplier = 2.0;
        } else if (kaijuu.state == KaijuuAnimationState.bathing) {
          multiplier = 1.5;
        }
        break;
    }
    
    return (baseDecay * multiplier).round();
  }
  
  @override
  bool shouldActivate(Kaijuu kaijuu) => true; // Always active
  
  @override
  bool shouldDeactivate(Kaijuu kaijuu) => false; // Never deactivate
}

/// Attribute types for specific decay calculations
enum AttributeType {
  hunger,
  fun,
  hygiene,
  energy,
}