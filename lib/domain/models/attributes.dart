import 'dart:math' as math;
import 'package:equatable/equatable.dart';
import '../../config/game_config.dart';

/// Represents the four main attributes of the Kaijuu
class Attributes extends Equatable {
  final double hunger;
  final double fun;
  final double hygiene;
  final double energy;

  const Attributes({
    required this.hunger,
    required this.fun,
    required this.hygiene,
    required this.energy,
  });

  /// Creates default attributes with 70% values
  factory Attributes.initial() {
    return const Attributes(
      hunger: 0.7,
      fun: 0.7,
      hygiene: 0.7,
      energy: 0.7,
    );
  }

  /// Creates attributes from JSON
  factory Attributes.fromJson(Map<String, dynamic> json) {
    return Attributes(
      hunger: (json['hunger'] as num?)?.toDouble() ?? 0.7,
      fun: (json['fun'] as num?)?.toDouble() ?? 0.7,
      hygiene: (json['hygiene'] as num?)?.toDouble() ?? 0.7,
      energy: (json['energy'] as num?)?.toDouble() ?? 0.7,
    );
  }

  /// Converts attributes to JSON
  Map<String, dynamic> toJson() {
    return {
      'hunger': hunger,
      'fun': fun,
      'hygiene': hygiene,
      'energy': energy,
    };
  }

  /// Calculates the mood based on weighted average
  double get mood {
    final weightedSum = (hunger * GameConfig.hungerWeight) +
        (fun * GameConfig.funWeight) +
        (hygiene * GameConfig.hygieneWeight) +
        (energy * GameConfig.energyWeight);
    
    // Convert to 0-100 scale
    return (weightedSum * 100).clamp(0.0, 100.0);
  }

  /// Checks if mood is high (≥90)
  bool get isHighMood => mood >= GameConfig.highMoodThreshold;

  /// Checks if mood is low (≤20)
  bool get isLowMood => mood <= GameConfig.lowMoodThreshold;

  /// Applies decay over time (in hours)
  Attributes decay(double hours, {bool isSleeping = false}) {
    return Attributes(
      hunger: math.max(0, hunger - (GameConfig.hungerDecayPerHour * hours)),
      fun: math.max(0, fun - (GameConfig.funDecayPerHour * hours)),
      hygiene: math.max(0, hygiene - (GameConfig.hygieneDecayPerHour * hours)),
      energy: isSleeping
          ? math.min(1.0, energy + (GameConfig.energySleepRecoveryPerHour * hours))
          : math.max(0, energy - (GameConfig.energyDecayAwakePerHour * hours)),
    );
  }

  /// Updates a specific attribute
  Attributes updateHunger(double value) {
    return copyWith(hunger: value.clamp(0.0, 1.0));
  }

  Attributes updateFun(double value) {
    return copyWith(fun: value.clamp(0.0, 1.0));
  }

  Attributes updateHygiene(double value) {
    return copyWith(hygiene: value.clamp(0.0, 1.0));
  }

  Attributes updateEnergy(double value) {
    return copyWith(energy: value.clamp(0.0, 1.0));
  }

  /// Adds to a specific attribute
  Attributes addHunger(double delta) {
    return updateHunger(hunger + delta);
  }

  Attributes addFun(double delta) {
    return updateFun(fun + delta);
  }

  Attributes addHygiene(double delta) {
    return updateHygiene(hygiene + delta);
  }

  Attributes addEnergy(double delta) {
    return updateEnergy(energy + delta);
  }

  /// Creates a copy with optional parameter overrides
  Attributes copyWith({
    double? hunger,
    double? fun,
    double? hygiene,
    double? energy,
  }) {
    return Attributes(
      hunger: hunger ?? this.hunger,
      fun: fun ?? this.fun,
      hygiene: hygiene ?? this.hygiene,
      energy: energy ?? this.energy,
    );
  }

  /// Gets the percentage value for display (0-100)
  int get hungerPercent => (hunger * 100).round();
  int get funPercent => (fun * 100).round();
  int get hygienePercent => (hygiene * 100).round();
  int get energyPercent => (energy * 100).round();
  int get moodPercent => mood.round();

  /// Gets the attribute that needs the most attention
  String get mostNeededAttribute {
    final Map<String, double> needs = {
      'hunger': 1.0 - hunger,
      'fun': 1.0 - fun,
      'hygiene': 1.0 - hygiene,
      'energy': 1.0 - energy,
    };
    
    return needs.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }

  @override
  List<Object?> get props => [hunger, fun, hygiene, energy];

  @override
  String toString() {
    return 'Attributes(hunger: $hungerPercent%, fun: $funPercent%, '
           'hygiene: $hygienePercent%, energy: $energyPercent%, mood: $moodPercent%)';
  }
}