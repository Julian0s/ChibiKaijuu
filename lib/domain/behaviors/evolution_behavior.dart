import 'dart:developer';
import '../models/kaijuu.dart';
import '../../app/blocs/kaijuu_event.dart';
import '../../config/game_config.dart';
import 'base_behavior.dart';

/// Behavior that handles evolution logic and conditions
class EvolutionBehavior extends BaseBehavior {
  @override
  int get behaviorPriority => 95; // Very high priority
  
  @override
  double get updateInterval => 30.0; // Check every 30 seconds
  
  @override
  bool get runWhileSleeping => true; // Evolution can happen anytime
  
  // Evolution tracking
  DateTime? _lastEvolutionCheck;
  bool _isEvolutionInProgress = false;
  
  @override
  void executeBehavior(Kaijuu kaijuu) {
    // Don't check if already evolving
    if (_isEvolutionInProgress || kaijuu.state == KaijuuAnimationState.evolving) {
      return;
    }
    
    _checkEvolutionConditions(kaijuu);
  }
  
  /// Check if Kaijuu meets evolution conditions
  void _checkEvolutionConditions(Kaijuu kaijuu) {
    final nextStage = _getNextEvolutionStage(kaijuu.stage);
    if (nextStage == null) {
      return; // Already at max evolution
    }
    
    final canEvolve = _meetsEvolutionRequirements(kaijuu, nextStage);
    
    if (canEvolve) {
      _triggerEvolution(kaijuu, nextStage);
    }
  }
  
  /// Get the next evolution stage
  EvolutionStage? _getNextEvolutionStage(EvolutionStage current) {
    switch (current) {
      case EvolutionStage.baby:
        return EvolutionStage.juvenile;
      case EvolutionStage.juvenile:
        return EvolutionStage.adult;
      case EvolutionStage.adult:
        // Adult can evolve to either rare or legendary based on conditions
        return null; // Will be determined by special evolution logic
      case EvolutionStage.rare:
        return EvolutionStage.legendary;
      case EvolutionStage.legendary:
        return null; // Max evolution
    }
  }
  
  /// Check if Kaijuu meets requirements for evolution
  bool _meetsEvolutionRequirements(Kaijuu kaijuu, EvolutionStage targetStage) {
    switch (targetStage) {
      case EvolutionStage.juvenile:
        return _meetsJuvenileRequirements(kaijuu);
      case EvolutionStage.adult:
        return _meetsAdultRequirements(kaijuu);
      case EvolutionStage.rare:
        return _meetsRareRequirements(kaijuu);
      case EvolutionStage.legendary:
        return _meetsLegendaryRequirements(kaijuu);
      default:
        return false;
    }
  }
  
  /// Check requirements for juvenile evolution
  bool _meetsJuvenileRequirements(Kaijuu kaijuu) {
    return kaijuu.level >= GameConfig.evolutionLevelJuvenile &&
           kaijuu.affection >= GameConfig.evolutionAffectionJuvenile &&
           _hasMinimumAttributes(kaijuu, 30.0); // All attributes >= 30
  }
  
  /// Check requirements for adult evolution
  bool _meetsAdultRequirements(Kaijuu kaijuu) {
    return kaijuu.level >= GameConfig.evolutionLevelAdult &&
           kaijuu.affection >= GameConfig.evolutionAffectionAdult &&
           _hasMinimumAttributes(kaijuu, 50.0) && // All attributes >= 50
           _hasGoodMoodHistory(kaijuu); // Has maintained good mood
  }
  
  /// Check requirements for rare evolution
  bool _meetsRareRequirements(Kaijuu kaijuu) {
    return kaijuu.level >= GameConfig.evolutionLevelRare &&
           kaijuu.affection >= GameConfig.evolutionAffectionRare &&
           _hasMinimumAttributes(kaijuu, 70.0) && // All attributes >= 70
           _hasExcellentMoodHistory(kaijuu) && // Has maintained excellent mood
           _hasSpecialConditions(kaijuu, EvolutionStage.rare);
  }
  
  /// Check requirements for legendary evolution
  bool _meetsLegendaryRequirements(Kaijuu kaijuu) {
    return kaijuu.level >= GameConfig.evolutionLevelLegendary &&
           kaijuu.affection >= GameConfig.evolutionAffectionLegendary &&
           _hasMinimumAttributes(kaijuu, 85.0) && // All attributes >= 85
           _hasExcellentMoodHistory(kaijuu) &&
           _hasSpecialConditions(kaijuu, EvolutionStage.legendary) &&
           _hasNeverEscaped(kaijuu); // Must have never triggered escape event
  }
  
  /// Check if all attributes meet minimum threshold
  bool _hasMinimumAttributes(Kaijuu kaijuu, double threshold) {
    final attributes = kaijuu.attributes;
    return attributes.hunger >= threshold &&
           attributes.fun >= threshold &&
           attributes.hygiene >= threshold &&
           attributes.energy >= threshold;
  }
  
  /// Check if Kaijuu has maintained good mood (placeholder logic)
  bool _hasGoodMoodHistory(Kaijuu kaijuu) {
    // In a full implementation, this would check mood history
    // For now, check current mood
    return kaijuu.attributes.mood >= 60.0;
  }
  
  /// Check if Kaijuu has maintained excellent mood
  bool _hasExcellentMoodHistory(Kaijuu kaijuu) {
    // In a full implementation, this would check mood history
    // For now, check current mood
    return kaijuu.attributes.mood >= 80.0;
  }
  
  /// Check special conditions for rare/legendary evolution
  bool _hasSpecialConditions(Kaijuu kaijuu, EvolutionStage targetStage) {
    switch (targetStage) {
      case EvolutionStage.rare:
        // Rare evolution requires high care consistency
        return _hasHighCareConsistency(kaijuu) &&
               kaijuu.activeBuffs.isNotEmpty; // Has active buffs
               
      case EvolutionStage.legendary:
        // Legendary evolution requires perfect care and special items
        return _hasPerfectCare(kaijuu) &&
               _hasLegendaryItems(kaijuu);
               
      default:
        return true;
    }
  }
  
  /// Check if Kaijuu has never escaped
  bool _hasNeverEscaped(Kaijuu kaijuu) {
    // In a full implementation, this would check escape history
    // For now, assume true if affection is very high
    return kaijuu.affection >= GameConfig.evolutionAffectionLegendary;
  }
  
  /// Check high care consistency (placeholder)
  bool _hasHighCareConsistency(Kaijuu kaijuu) {
    // This would track how consistently the player has cared for the Kaijuu
    return kaijuu.affection >= GameConfig.evolutionAffectionRare * 0.9;
  }
  
  /// Check perfect care (placeholder)
  bool _hasPerfectCare(Kaijuu kaijuu) {
    // This would track perfect care metrics
    return _hasMinimumAttributes(kaijuu, 90.0) && 
           kaijuu.attributes.mood >= 95.0;
  }
  
  /// Check if has legendary evolution items (placeholder)
  bool _hasLegendaryItems(Kaijuu kaijuu) {
    // In a full implementation, this would check inventory for special items
    // For now, assume true if level is high enough
    return kaijuu.level >= GameConfig.evolutionLevelLegendary;
  }
  
  /// Trigger evolution to next stage
  void _triggerEvolution(Kaijuu kaijuu, EvolutionStage targetStage) {
    _isEvolutionInProgress = true;
    
    // Special case for adult evolution - determine if rare or legendary
    if (kaijuu.stage == EvolutionStage.adult && targetStage == null) {
      if (_meetsLegendaryRequirements(kaijuu)) {
        targetStage = EvolutionStage.legendary;
      } else if (_meetsRareRequirements(kaijuu)) {
        targetStage = EvolutionStage.rare;
      } else {
        _isEvolutionInProgress = false;
        return; // Not ready for special evolution
      }
    }
    
    if (targetStage != null) {
      kaijuuBloc?.add(TriggerEvolutionEvent(targetStage));
      log('Evolution triggered: ${kaijuu.stage} -> $targetStage');
      
      // Reset evolution flag after animation completes
      Future.delayed(const Duration(seconds: 5), () {
        _isEvolutionInProgress = false;
      });
    } else {
      _isEvolutionInProgress = false;
    }
  }
  
  /// Get evolution progress for current stage
  double getEvolutionProgress(Kaijuu kaijuu) {
    final nextStage = _getNextEvolutionStage(kaijuu.stage);
    if (nextStage == null) {
      return 1.0; // Already at max evolution
    }
    
    // Calculate progress based on requirements
    double progress = 0.0;
    int totalRequirements = 0;
    
    switch (nextStage) {
      case EvolutionStage.baby:
        // Baby stage is the starting stage, no evolution progress needed
        progress = 0.0;
        totalRequirements = 1;
        break;
        
      case EvolutionStage.juvenile:
        progress += kaijuu.level >= GameConfig.evolutionLevelJuvenile ? 1.0 : 
                   kaijuu.level / GameConfig.evolutionLevelJuvenile;
        progress += kaijuu.affection >= GameConfig.evolutionAffectionJuvenile ? 1.0 :
                   kaijuu.affection / GameConfig.evolutionAffectionJuvenile;
        progress += _hasMinimumAttributes(kaijuu, 30.0) ? 1.0 : 
                   _getAttributeProgress(kaijuu, 30.0);
        totalRequirements = 3;
        break;
        
      case EvolutionStage.adult:
        progress += kaijuu.level >= GameConfig.evolutionLevelAdult ? 1.0 : 
                   kaijuu.level / GameConfig.evolutionLevelAdult;
        progress += kaijuu.affection >= GameConfig.evolutionAffectionAdult ? 1.0 :
                   kaijuu.affection / GameConfig.evolutionAffectionAdult;
        progress += _hasMinimumAttributes(kaijuu, 50.0) ? 1.0 : 
                   _getAttributeProgress(kaijuu, 50.0);
        progress += _hasGoodMoodHistory(kaijuu) ? 1.0 : 
                   kaijuu.attributes.mood >= 60.0 ? kaijuu.attributes.mood / 60.0 : 0.0;
        totalRequirements = 4;
        break;
        
      case EvolutionStage.rare:
      case EvolutionStage.legendary:
        // More complex calculation for rare/legendary
        return _getSpecialEvolutionProgress(kaijuu, nextStage);
    }
    
    return totalRequirements > 0 ? progress / totalRequirements : 0.0;
  }
  
  /// Get attribute progress towards threshold
  double _getAttributeProgress(Kaijuu kaijuu, double threshold) {
    final attributes = kaijuu.attributes;
    final averageAttributes = (attributes.hunger + attributes.fun + 
                              attributes.hygiene + attributes.energy) / 4.0;
    return averageAttributes >= threshold ? 1.0 : averageAttributes / threshold;
  }
  
  /// Get special evolution progress for rare/legendary
  double _getSpecialEvolutionProgress(Kaijuu kaijuu, EvolutionStage targetStage) {
    // Simplified calculation - in full implementation would be more detailed
    final baseProgress = getEvolutionProgress(kaijuu);
    final specialBonus = _hasSpecialConditions(kaijuu, targetStage) ? 0.2 : 0.0;
    
    return (baseProgress + specialBonus).clamp(0.0, 1.0);
  }
  
  /// Get next evolution requirements as text
  List<String> getEvolutionRequirements(Kaijuu kaijuu) {
    final nextStage = _getNextEvolutionStage(kaijuu.stage);
    if (nextStage == null) {
      return ['Maximum evolution reached'];
    }
    
    final requirements = <String>[];
    
    switch (nextStage) {
      case EvolutionStage.baby:
        requirements.add('Starting stage - no requirements');
        break;
        
      case EvolutionStage.juvenile:
        requirements.add('Reach level ${GameConfig.evolutionLevelJuvenile}');
        requirements.add('Gain ${GameConfig.evolutionAffectionJuvenile} affection');
        requirements.add('Maintain all attributes above 30');
        break;
        
      case EvolutionStage.adult:
        requirements.add('Reach level ${GameConfig.evolutionLevelAdult}');
        requirements.add('Gain ${GameConfig.evolutionAffectionAdult} affection');
        requirements.add('Maintain all attributes above 50');
        requirements.add('Keep mood above 60');
        break;
        
      case EvolutionStage.rare:
        requirements.add('Reach level ${GameConfig.evolutionLevelRare}');
        requirements.add('Gain ${GameConfig.evolutionAffectionRare} affection');
        requirements.add('Maintain all attributes above 70');
        requirements.add('Keep excellent mood (80+)');
        requirements.add('Provide consistent care');
        break;
        
      case EvolutionStage.legendary:
        requirements.add('Reach level ${GameConfig.evolutionLevelLegendary}');
        requirements.add('Gain ${GameConfig.evolutionAffectionLegendary} affection');
        requirements.add('Maintain all attributes above 85');
        requirements.add('Keep perfect mood (95+)');
        requirements.add('Never trigger escape event');
        requirements.add('Obtain legendary evolution items');
        break;
    }
    
    return requirements;
  }
  
  @override
  bool shouldActivate(Kaijuu kaijuu) => true; // Always check evolution
  
  @override
  bool shouldDeactivate(Kaijuu kaijuu) => false; // Never stop checking
  
  @override
  void onActivate(Kaijuu kaijuu) {
    log('Evolution monitoring activated for ${kaijuu.stage}');
  }
}