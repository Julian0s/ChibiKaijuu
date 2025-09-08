import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';
import '../../config/game_config.dart';
import 'attributes.dart';

/// Main Kaijuu model representing the virtual pet
class Kaijuu extends Equatable {
  final String id;
  final String name;
  final Attributes attributes;
  final EvolutionStage stage;
  final KaijuuAnimationState state;
  final int level;
  final int xp;
  final int xpToNext;
  final int affection;
  final DateTime lastUpdated;
  final bool isSleeping;
  final DateTime? sleepStartTime;
  final DateTime? lastFeedTime;
  final DateTime? lastPlayTime;
  final DateTime? lastBathTime;
  final DateTime? escapeEventEndTime;
  final List<String> activeBuffs;
  final List<String> activeDebuffs;
  final Map<String, DateTime> buffExpirations;
  final Map<String, DateTime> debuffExpirations;

  const Kaijuu({
    required this.id,
    required this.name,
    required this.attributes,
    required this.stage,
    required this.state,
    required this.level,
    required this.xp,
    required this.xpToNext,
    required this.affection,
    required this.lastUpdated,
    this.isSleeping = false,
    this.sleepStartTime,
    this.lastFeedTime,
    this.lastPlayTime,
    this.lastBathTime,
    this.escapeEventEndTime,
    this.activeBuffs = const [],
    this.activeDebuffs = const [],
    this.buffExpirations = const {},
    this.debuffExpirations = const {},
  });

  /// Creates a new Kaijuu with default values
  factory Kaijuu.create(String name) {
    return Kaijuu(
      id: const Uuid().v4(),
      name: name,
      attributes: Attributes.initial(),
      stage: EvolutionStage.baby,
      state: KaijuuAnimationState.idle,
      level: 1,
      xp: 0,
      xpToNext: _calculateXpToNext(1),
      affection: 0,
      lastUpdated: DateTime.now(),
    );
  }

  /// Creates a Kaijuu from JSON
  factory Kaijuu.fromJson(Map<String, dynamic> json) {
    return Kaijuu(
      id: json['id'] as String,
      name: json['name'] as String,
      attributes: Attributes.fromJson(json['attributes'] as Map<String, dynamic>),
      stage: EvolutionStage.values[json['stage'] as int],
      state: KaijuuAnimationState.values[json['state'] as int],
      level: json['level'] as int,
      xp: json['xp'] as int,
      xpToNext: json['xpToNext'] as int,
      affection: json['affection'] as int,
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
      isSleeping: json['isSleeping'] as bool? ?? false,
      sleepStartTime: json['sleepStartTime'] != null 
          ? DateTime.parse(json['sleepStartTime'] as String)
          : null,
      lastFeedTime: json['lastFeedTime'] != null
          ? DateTime.parse(json['lastFeedTime'] as String)
          : null,
      lastPlayTime: json['lastPlayTime'] != null
          ? DateTime.parse(json['lastPlayTime'] as String)
          : null,
      lastBathTime: json['lastBathTime'] != null
          ? DateTime.parse(json['lastBathTime'] as String)
          : null,
      escapeEventEndTime: json['escapeEventEndTime'] != null
          ? DateTime.parse(json['escapeEventEndTime'] as String)
          : null,
      activeBuffs: List<String>.from(json['activeBuffs'] ?? []),
      activeDebuffs: List<String>.from(json['activeDebuffs'] ?? []),
      buffExpirations: _parseExpirations(json['buffExpirations']),
      debuffExpirations: _parseExpirations(json['debuffExpirations']),
    );
  }

  /// Converts Kaijuu to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'attributes': attributes.toJson(),
      'stage': stage.index,
      'state': state.index,
      'level': level,
      'xp': xp,
      'xpToNext': xpToNext,
      'affection': affection,
      'lastUpdated': lastUpdated.toIso8601String(),
      'isSleeping': isSleeping,
      'sleepStartTime': sleepStartTime?.toIso8601String(),
      'lastFeedTime': lastFeedTime?.toIso8601String(),
      'lastPlayTime': lastPlayTime?.toIso8601String(),
      'lastBathTime': lastBathTime?.toIso8601String(),
      'escapeEventEndTime': escapeEventEndTime?.toIso8601String(),
      'activeBuffs': activeBuffs,
      'activeDebuffs': activeDebuffs,
      'buffExpirations': _serializeExpirations(buffExpirations),
      'debuffExpirations': _serializeExpirations(debuffExpirations),
    };
  }

  /// Calculates XP needed for next level
  static int _calculateXpToNext(int level) {
    // Simple exponential curve: 100 * level^1.5
    return (100 * (level * level * level).toDouble().pow(0.5)).round();
  }

  /// Parses expiration dates from JSON
  static Map<String, DateTime> _parseExpirations(dynamic json) {
    if (json == null) return {};
    final Map<String, DateTime> result = {};
    (json as Map<String, dynamic>).forEach((key, value) {
      result[key] = DateTime.parse(value as String);
    });
    return result;
  }

  /// Serializes expiration dates to JSON
  static Map<String, String> _serializeExpirations(Map<String, DateTime> expirations) {
    final Map<String, String> result = {};
    expirations.forEach((key, value) {
      result[key] = value.toIso8601String();
    });
    return result;
  }

  /// Updates attributes and applies time-based changes
  Kaijuu updateWithTime(DateTime now) {
    final hoursPassed = now.difference(lastUpdated).inMinutes / 60.0;
    if (hoursPassed <= 0) return this;

    // Apply decay
    final newAttributes = attributes.decay(hoursPassed, isSleeping: isSleeping);

    // Remove expired buffs/debuffs
    final activeBuffsNew = activeBuffs.where((buff) {
      final expiration = buffExpirations[buff];
      return expiration != null && expiration.isAfter(now);
    }).toList();

    final activeDebuffsNew = activeDebuffs.where((debuff) {
      final expiration = debuffExpirations[debuff];
      return expiration != null && expiration.isAfter(now);
    }).toList();

    // Update state based on mood
    KaijuuAnimationState newState = state;
    if (newAttributes.mood <= GameConfig.escapeMoodThreshold && 
        state != KaijuuAnimationState.escaped) {
      // This will be handled by the MoodMonitor behavior
      newState = KaijuuAnimationState.irritated;
    } else if (isSleeping) {
      newState = KaijuuAnimationState.sleeping;
    } else if (newAttributes.mood >= 80) {
      newState = KaijuuAnimationState.happy;
    } else if (newAttributes.mood <= 40) {
      newState = KaijuuAnimationState.sad;
    } else {
      newState = KaijuuAnimationState.idle;
    }

    return copyWith(
      attributes: newAttributes,
      state: newState,
      lastUpdated: now,
      activeBuffs: activeBuffsNew,
      activeDebuffs: activeDebuffsNew,
    );
  }

  /// Adds XP and potentially levels up
  Kaijuu addXp(int amount) {
    int newXp = xp + amount;
    int newLevel = level;
    int newXpToNext = xpToNext;

    // Check for level up
    while (newXp >= newXpToNext) {
      newXp -= newXpToNext;
      newLevel++;
      newXpToNext = _calculateXpToNext(newLevel);
    }

    return copyWith(
      xp: newXp,
      level: newLevel,
      xpToNext: newXpToNext,
    );
  }

  /// Adds affection points
  Kaijuu addAffection(int amount) {
    return copyWith(affection: affection + amount);
  }

  /// Performs feeding action
  Kaijuu feed() {
    return copyWith(
      attributes: attributes.addHunger(GameConfig.feedHungerIncrease),
      state: KaijuuAnimationState.eating,
      lastFeedTime: DateTime.now(),
    ).addXp(GameConfig.feedXpReward)
     .addAffection(GameConfig.feedAffectionReward);
  }

  /// Performs play action
  Kaijuu play() {
    return copyWith(
      attributes: attributes.addFun(GameConfig.playFunIncrease),
      state: KaijuuAnimationState.playing,
      lastPlayTime: DateTime.now(),
    ).addXp(GameConfig.playXpReward)
     .addAffection(GameConfig.playAffectionReward);
  }

  /// Performs bath action
  Kaijuu bath() {
    return copyWith(
      attributes: attributes.addHygiene(GameConfig.bathHygieneIncrease),
      state: KaijuuAnimationState.bathing,
      lastBathTime: DateTime.now(),
    ).addXp(GameConfig.bathXpReward)
     .addAffection(GameConfig.bathAffectionReward);
  }

  /// Starts sleeping
  Kaijuu startSleep() {
    return copyWith(
      isSleeping: true,
      state: KaijuuAnimationState.sleeping,
      sleepStartTime: DateTime.now(),
    );
  }

  /// Wakes up from sleep
  Kaijuu wakeUp() {
    return copyWith(
      isSleeping: false,
      state: KaijuuAnimationState.idle,
      clearSleepStartTime: true,
    ).addXp(GameConfig.sleepXpReward);
  }

  /// Checks if an action is available (not on cooldown)
  bool canFeed() {
    if (lastFeedTime == null) return true;
    return DateTime.now().difference(lastFeedTime!).inSeconds >= 
           GameConfig.feedCooldown;
  }

  bool canPlay() {
    if (lastPlayTime == null) return true;
    return DateTime.now().difference(lastPlayTime!).inSeconds >= 
           GameConfig.playCooldown;
  }

  bool canBath() {
    if (lastBathTime == null) return true;
    return DateTime.now().difference(lastBathTime!).inSeconds >= 
           GameConfig.bathCooldown;
  }

  bool canSleep() {
    return !isSleeping && attributes.energy < 0.8;
  }

  /// Checks if can escape to city
  bool canEscape() {
    if (escapeEventEndTime == null) return true;
    return DateTime.now().isAfter(escapeEventEndTime!);
  }

  /// Calculates idle bonus from mood
  double get moodIdleBonus {
    if (attributes.isHighMood) {
      return GameConfig.maxMoodBonus;
    }
    // Linear scale from 0% at mood 50 to 20% at mood 90+
    if (attributes.mood > 50) {
      return ((attributes.mood - 50) / 40) * GameConfig.maxMoodBonus;
    }
    return 0;
  }

  /// Calculates total idle multiplier
  double get totalIdleMultiplier {
    double multiplier = 1.0 + moodIdleBonus;
    
    // Add evolution bonus
    switch (stage) {
      case EvolutionStage.juvenile:
        multiplier += GameConfig.evolutionIdleBonus;
        break;
      case EvolutionStage.adult:
        multiplier += GameConfig.evolutionIdleBonus * 2;
        break;
      case EvolutionStage.rare:
        multiplier += GameConfig.evolutionIdleBonus * 3;
        break;
      case EvolutionStage.legendary:
        multiplier += GameConfig.evolutionIdleBonus * 4;
        break;
      default:
        break;
    }
    
    // Apply buffs and debuffs
    if (activeBuffs.contains('idle_boost')) {
      multiplier += GameConfig.winIdleBuffPercent;
    }
    if (activeDebuffs.contains('idle_penalty')) {
      multiplier -= GameConfig.loseIdleDebuffPercent;
    }
    
    return multiplier;
  }

  /// Creates a copy with optional parameter overrides
  Kaijuu copyWith({
    String? id,
    String? name,
    Attributes? attributes,
    EvolutionStage? stage,
    KaijuuAnimationState? state,
    int? level,
    int? xp,
    int? xpToNext,
    int? affection,
    DateTime? lastUpdated,
    bool? isSleeping,
    DateTime? sleepStartTime,
    DateTime? lastFeedTime,
    DateTime? lastPlayTime,
    DateTime? lastBathTime,
    DateTime? escapeEventEndTime,
    List<String>? activeBuffs,
    List<String>? activeDebuffs,
    Map<String, DateTime>? buffExpirations,
    Map<String, DateTime>? debuffExpirations,
    bool clearSleepStartTime = false,
    bool clearLastFeedTime = false,
    bool clearLastPlayTime = false,
    bool clearLastBathTime = false,
    bool clearEscapeEventEndTime = false,
  }) {
    return Kaijuu(
      id: id ?? this.id,
      name: name ?? this.name,
      attributes: attributes ?? this.attributes,
      stage: stage ?? this.stage,
      state: state ?? this.state,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      xpToNext: xpToNext ?? this.xpToNext,
      affection: affection ?? this.affection,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      isSleeping: isSleeping ?? this.isSleeping,
      sleepStartTime: clearSleepStartTime ? null : (sleepStartTime ?? this.sleepStartTime),
      lastFeedTime: clearLastFeedTime ? null : (lastFeedTime ?? this.lastFeedTime),
      lastPlayTime: clearLastPlayTime ? null : (lastPlayTime ?? this.lastPlayTime),
      lastBathTime: clearLastBathTime ? null : (lastBathTime ?? this.lastBathTime),
      escapeEventEndTime: clearEscapeEventEndTime ? null : (escapeEventEndTime ?? this.escapeEventEndTime),
      activeBuffs: activeBuffs ?? this.activeBuffs,
      activeDebuffs: activeDebuffs ?? this.activeDebuffs,
      buffExpirations: buffExpirations ?? this.buffExpirations,
      debuffExpirations: debuffExpirations ?? this.debuffExpirations,
    );
  }

  @override
  List<Object?> get props => [
    id, name, attributes, stage, state, level, xp, xpToNext,
    affection, lastUpdated, isSleeping, sleepStartTime,
    lastFeedTime, lastPlayTime, lastBathTime, escapeEventEndTime,
    activeBuffs, activeDebuffs, buffExpirations, debuffExpirations,
  ];
}

extension on double {
  double pow(double exponent) {
    return this;
  }
}