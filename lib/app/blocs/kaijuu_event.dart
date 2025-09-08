import 'package:equatable/equatable.dart';
import '../../config/game_config.dart';

/// Base class for all Kaijuu events
abstract class KaijuuEvent extends Equatable {
  const KaijuuEvent();
  
  @override
  List<Object?> get props => [];
}

/// Initialize the Kaijuu system
class InitializeKaijuuEvent extends KaijuuEvent {
  const InitializeKaijuuEvent();
}

/// Update time-based systems (decay, idle gains, etc.)
class UpdateTimeEvent extends KaijuuEvent {
  const UpdateTimeEvent();
}

/// Save game data
class SaveGameEvent extends KaijuuEvent {
  const SaveGameEvent();
}

/// Load game data
class LoadGameEvent extends KaijuuEvent {
  const LoadGameEvent();
}

/// Feed the Kaijuu
class FeedKaijuuEvent extends KaijuuEvent {
  const FeedKaijuuEvent();
}

/// Play with the Kaijuu
class PlayWithKaijuuEvent extends KaijuuEvent {
  const PlayWithKaijuuEvent();
}

/// Give the Kaijuu a bath
class BathKaijuuEvent extends KaijuuEvent {
  const BathKaijuuEvent();
}

/// Put the Kaijuu to sleep
class SleepKaijuuEvent extends KaijuuEvent {
  const SleepKaijuuEvent();
}

/// Wake up the Kaijuu
class WakeUpKaijuuEvent extends KaijuuEvent {
  const WakeUpKaijuuEvent();
}

/// Kaijuu was tapped (for happiness)
class KaijuuTappedEvent extends KaijuuEvent {
  const KaijuuTappedEvent();
}

/// Evolve the Kaijuu to a new stage
class EvolveKaijuuEvent extends KaijuuEvent {
  final EvolutionStage newStage;
  
  const EvolveKaijuuEvent(this.newStage);
  
  @override
  List<Object?> get props => [newStage];
}

/// Use an item on the Kaijuu
class UseItemEvent extends KaijuuEvent {
  final String itemKey;
  
  const UseItemEvent(this.itemKey);
  
  @override
  List<Object?> get props => [itemKey];
}

/// Trigger escape to city event
class TriggerEscapeEvent extends KaijuuEvent {
  const TriggerEscapeEvent();
}

/// Handle city event action
class CityEventActionEvent extends KaijuuEvent {
  final String action; // 'calm', 'play', 'snack', 'lullaby'
  
  const CityEventActionEvent(this.action);
  
  @override
  List<Object?> get props => [action];
}

/// Complete city event (win or lose)
class CompleteCityEventEvent extends KaijuuEvent {
  final bool won;
  final int confusion;
  
  const CompleteCityEventEvent({
    required this.won,
    required this.confusion,
  });
  
  @override
  List<Object?> get props => [won, confusion];
}

/// Add item to inventory
class AddItemEvent extends KaijuuEvent {
  final String itemKey;
  final int quantity;
  
  const AddItemEvent(this.itemKey, {this.quantity = 1});
  
  @override
  List<Object?> get props => [itemKey, quantity];
}

/// Remove item from inventory
class RemoveItemEvent extends KaijuuEvent {
  final String itemId;
  final int quantity;
  
  const RemoveItemEvent(this.itemId, {this.quantity = 1});
  
  @override
  List<Object?> get props => [itemId, quantity];
}

/// Equip/unequip item
class ToggleItemEquipEvent extends KaijuuEvent {
  final String itemId;
  
  const ToggleItemEquipEvent(this.itemId);
  
  @override
  List<Object?> get props => [itemId];
}

/// Apply buff to Kaijuu
class ApplyBuffEvent extends KaijuuEvent {
  final String buffType;
  final Duration duration;
  final Map<String, dynamic> effects;
  
  const ApplyBuffEvent({
    required this.buffType,
    required this.duration,
    this.effects = const {},
  });
  
  @override
  List<Object?> get props => [buffType, duration, effects];
}

/// Apply debuff to Kaijuu
class ApplyDebuffEvent extends KaijuuEvent {
  final String debuffType;
  final Duration duration;
  final Map<String, dynamic> effects;
  
  const ApplyDebuffEvent({
    required this.debuffType,
    required this.duration,
    this.effects = const {},
  });
  
  @override
  List<Object?> get props => [debuffType, duration, effects];
}

/// Create new Kaijuu (for new game or reset)
class CreateNewKaijuuEvent extends KaijuuEvent {
  final String name;
  
  const CreateNewKaijuuEvent(this.name);
  
  @override
  List<Object?> get props => [name];
}

/// Reset game data
class ResetGameEvent extends KaijuuEvent {
  const ResetGameEvent();
}

/// Handle offline time calculation
class HandleOfflineTimeEvent extends KaijuuEvent {
  final DateTime lastSeen;
  final DateTime currentTime;
  
  const HandleOfflineTimeEvent({
    required this.lastSeen,
    required this.currentTime,
  });
  
  @override
  List<Object?> get props => [lastSeen, currentTime];
}

/// Claim offline rewards
class ClaimOfflineRewardsEvent extends KaijuuEvent {
  const ClaimOfflineRewardsEvent();
}

/// Show mood warning
class ShowMoodWarningEvent extends KaijuuEvent {
  const ShowMoodWarningEvent();
}

/// Attribute decay event
class AttributeDecayEvent extends KaijuuEvent {
  final int hungerDecay;
  final int funDecay;
  final int hygieneDecay;
  final int energyDecay;
  
  const AttributeDecayEvent({
    required this.hungerDecay,
    required this.funDecay,
    required this.hygieneDecay,
    required this.energyDecay,
  });
  
  @override
  List<Object?> get props => [hungerDecay, funDecay, hygieneDecay, energyDecay];
}

/// Idle coin generation event
class IdleCoinGenerationEvent extends KaijuuEvent {
  final int coinsGenerated;
  
  const IdleCoinGenerationEvent(this.coinsGenerated);
  
  @override
  List<Object?> get props => [coinsGenerated];
}

/// Trigger evolution event
class TriggerEvolutionEvent extends KaijuuEvent {
  final EvolutionStage targetStage;
  
  const TriggerEvolutionEvent(this.targetStage);
  
  @override
  List<Object?> get props => [targetStage];
}

/// Update mood visuals
class UpdateMoodVisualsEvent extends KaijuuEvent {
  final double mood;
  
  const UpdateMoodVisualsEvent(this.mood);
  
  @override
  List<Object?> get props => [mood];
}

/// Autonomous action events
class AutonomousFeedEvent extends KaijuuEvent {
  const AutonomousFeedEvent();
}

class AutonomousSleepEvent extends KaijuuEvent {
  const AutonomousSleepEvent();
}

class AutonomousBathEvent extends KaijuuEvent {
  const AutonomousBathEvent();
}

class AutonomousPlayEvent extends KaijuuEvent {
  const AutonomousPlayEvent();
}

class AutonomousExploreEvent extends KaijuuEvent {
  const AutonomousExploreEvent();
}

class AutonomousStretchEvent extends KaijuuEvent {
  const AutonomousStretchEvent();
}

class AutonomousVocalizeEvent extends KaijuuEvent {
  const AutonomousVocalizeEvent();
}

/// Mood effect events
class TriggerHappinessEffectEvent extends KaijuuEvent {
  const TriggerHappinessEffectEvent();
}

class TriggerSadnessEffectEvent extends KaijuuEvent {
  const TriggerSadnessEffectEvent();
}

class TriggerBoredEffectEvent extends KaijuuEvent {
  const TriggerBoredEffectEvent();
}

class TriggerMoodRefusalEvent extends KaijuuEvent {
  const TriggerMoodRefusalEvent();
}

/// Spontaneous actions
class TriggerSpontaneousPlayEvent extends KaijuuEvent {
  const TriggerSpontaneousPlayEvent();
}

/// Alternative sleep events  
class PutKaijuuToSleepEvent extends KaijuuEvent {
  const PutKaijuuToSleepEvent();
}