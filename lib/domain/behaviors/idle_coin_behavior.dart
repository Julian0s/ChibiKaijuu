import 'dart:developer';
import '../models/kaijuu.dart';
import '../../app/blocs/kaijuu_event.dart';
import '../../config/game_config.dart';
import 'base_behavior.dart';

/// Behavior that handles idle coin generation
class IdleCoinBehavior extends BaseBehavior {
  @override
  int get behaviorPriority => 80; // Medium-high priority
  
  @override
  double get updateInterval => GameConfig.idleCoinInterval.toDouble(); // Every 30 seconds by default
  
  @override
  bool get runWhileSleeping => true; // Generate coins even while sleeping
  
  DateTime? _lastCoinGeneration;
  
  @override
  void executeBehavior(Kaijuu kaijuu) {
    _generateIdleCoins(kaijuu);
  }
  
  /// Generate idle coins based on Kaijuu's current state
  void _generateIdleCoins(Kaijuu kaijuu) {
    final now = DateTime.now();
    
    // Initialize if this is the first time
    _lastCoinGeneration ??= kaijuu.lastUpdated;
    
    final timeSinceLastGeneration = now.difference(_lastCoinGeneration!);
    final intervalsPassed = (timeSinceLastGeneration.inSeconds / GameConfig.idleCoinInterval).floor();
    
    if (intervalsPassed > 0) {
      final coinsGenerated = _calculateCoinsGenerated(kaijuu, intervalsPassed);
      
      if (coinsGenerated > 0) {
        // Trigger idle coin generation event
        kaijuuBloc?.add(IdleCoinGenerationEvent(coinsGenerated));
        
        log('Generated ${coinsGenerated} idle coins (${intervalsPassed} intervals)');
      }
      
      _lastCoinGeneration = now;
    }
  }
  
  /// Calculate how many coins should be generated
  int _calculateCoinsGenerated(Kaijuu kaijuu, int intervals) {
    // Base coin generation rate
    double baseCoinsPerInterval = GameConfig.baseCoinGeneration.toDouble();
    
    // Apply mood multiplier
    final moodMultiplier = _getMoodMultiplier(kaijuu.attributes.mood);
    
    // Apply evolution stage multiplier
    final stageMultiplier = _getStageMultiplier(kaijuu.stage);
    
    // Apply level multiplier
    final levelMultiplier = _getLevelMultiplier(kaijuu.level);
    
    // Apply state multiplier
    final stateMultiplier = _getStateMultiplier(kaijuu.state);
    
    // Apply affection bonus
    final affectionBonus = _getAffectionBonus(kaijuu.affection);
    
    // Calculate total coins
    double totalCoins = baseCoinsPerInterval * 
                       moodMultiplier * 
                       stageMultiplier * 
                       levelMultiplier * 
                       stateMultiplier * 
                       intervals;
    
    // Add affection bonus
    totalCoins += affectionBonus * intervals;
    
    // Apply any active buffs
    totalCoins *= _getBuffMultiplier(kaijuu);
    
    // Cap the maximum coins that can be generated in one calculation
    // to prevent exploitation of offline time
    final maxCoinsPerCalculation = GameConfig.maxOfflineHours * 3600 / GameConfig.idleCoinInterval * baseCoinsPerInterval * 2;
    totalCoins = totalCoins.clamp(0, maxCoinsPerCalculation);
    
    return totalCoins.round();
  }
  
  /// Get mood multiplier for coin generation
  double _getMoodMultiplier(double mood) {
    // Mood affects coin generation efficiency
    // 0-20: 0.5x, 21-40: 0.7x, 41-60: 0.9x, 61-80: 1.1x, 81-100: 1.3x
    if (mood <= 20) return 0.5;
    if (mood <= 40) return 0.7;
    if (mood <= 60) return 0.9;
    if (mood <= 80) return 1.1;
    return 1.3;
  }
  
  /// Get evolution stage multiplier
  double _getStageMultiplier(EvolutionStage stage) {
    switch (stage) {
      case EvolutionStage.baby:
        return 1.0; // Base rate
      case EvolutionStage.juvenile:
        return 1.2; // 20% bonus
      case EvolutionStage.adult:
        return 1.5; // 50% bonus
      case EvolutionStage.rare:
        return 2.0; // 100% bonus
      case EvolutionStage.legendary:
        return 3.0; // 200% bonus
    }
  }
  
  /// Get level multiplier
  double _getLevelMultiplier(int level) {
    // Each level adds 5% to coin generation, capped at 200%
    return (1.0 + (level - 1) * 0.05).clamp(1.0, 3.0);
  }
  
  /// Get state multiplier
  double _getStateMultiplier(KaijuuAnimationState state) {
    switch (state) {
      case KaijuuAnimationState.sleeping:
        return 0.8; // Reduced generation while sleeping
      case KaijuuAnimationState.happy:
        return 1.2; // Bonus for being happy
      case KaijuuAnimationState.playing:
        return 1.1; // Small bonus for playing
      case KaijuuAnimationState.eating:
        return 1.0; // Normal rate
      case KaijuuAnimationState.bathing:
        return 1.0; // Normal rate
      case KaijuuAnimationState.sad:
        return 0.6; // Reduced for sadness
      case KaijuuAnimationState.irritated:
        return 0.5; // Heavily reduced for irritation
      case KaijuuAnimationState.evolving:
        return 0.0; // No generation while evolving
      default:
        return 1.0; // Normal rate for idle and other states
    }
  }
  
  /// Get affection bonus (flat addition)
  double _getAffectionBonus(int affection) {
    // Every 100 affection points adds 1 coin per generation
    return (affection / 100).floor().toDouble();
  }
  
  /// Get multiplier from active buffs
  double _getBuffMultiplier(Kaijuu kaijuu) {
    double multiplier = 1.0;
    
    // Check for coin generation buffs
    for (final buff in kaijuu.activeBuffs) {
      switch (buff) {
        case 'coin_boost_small':
          multiplier *= 1.5;
          break;
        case 'coin_boost_medium':
          multiplier *= 2.0;
          break;
        case 'coin_boost_large':
          multiplier *= 3.0;
          break;
        case 'happy_hour':
          multiplier *= 2.5;
          break;
        default:
          // Unknown buff, no effect
          break;
      }
    }
    
    return multiplier;
  }
  
  /// Calculate offline coin generation
  int calculateOfflineCoins(Kaijuu kaijuu, Duration offlineTime) {
    final maxOfflineTime = Duration(hours: GameConfig.maxOfflineHours);
    final effectiveOfflineTime = offlineTime > maxOfflineTime ? maxOfflineTime : offlineTime;
    
    final intervals = (effectiveOfflineTime.inSeconds / GameConfig.idleCoinInterval).floor();
    
    if (intervals > 0) {
      return _calculateCoinsGenerated(kaijuu, intervals);
    }
    
    return 0;
  }
  
  /// Get current coin generation rate per hour
  double getCurrentHourlyRate(Kaijuu kaijuu) {
    final coinsPerInterval = _calculateCoinsGenerated(kaijuu, 1);
    final intervalsPerHour = 3600 / GameConfig.idleCoinInterval;
    return coinsPerInterval * intervalsPerHour;
  }
  
  /// Get detailed breakdown of coin generation factors
  Map<String, double> getCoinGenerationBreakdown(Kaijuu kaijuu) {
    return {
      'base_rate': GameConfig.baseCoinGeneration.toDouble(),
      'mood_multiplier': _getMoodMultiplier(kaijuu.attributes.mood),
      'stage_multiplier': _getStageMultiplier(kaijuu.stage),
      'level_multiplier': _getLevelMultiplier(kaijuu.level),
      'state_multiplier': _getStateMultiplier(kaijuu.state),
      'affection_bonus': _getAffectionBonus(kaijuu.affection),
      'buff_multiplier': _getBuffMultiplier(kaijuu),
      'hourly_rate': getCurrentHourlyRate(kaijuu),
    };
  }
  
  @override
  bool shouldActivate(Kaijuu kaijuu) => true; // Always generate coins
  
  @override
  bool shouldDeactivate(Kaijuu kaijuu) => false; // Never stop generating
  
  @override
  void onActivate(Kaijuu kaijuu) {
    log('Idle coin generation activated - Rate: ${getCurrentHourlyRate(kaijuu).toStringAsFixed(1)} coins/hour');
  }
}