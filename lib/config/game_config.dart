/// Game configuration constants and parameters
/// All tuning values are centralized here for easy balancing
class GameConfig {
  // Canvas and Display
  static const double logicalWidth = 360;
  static const double logicalHeight = 640;
  
  // Kaijuu Visual Sizes (logical pixels)
  static const double kaijuuSize = 160;
  static const double shadowWidth = 120;
  static const double shadowHeight = 40;
  static const double platformWidth = 320;
  static const double platformHeight = 100;
  
  // Default Color Palette
  static const String skinColor = '#66D27A';
  static const String skinShadowColor = '#46B25E';
  static const String bellyColor = '#F2F7D8';
  static const String hornColor = '#FFD45E';
  static const String cheeksColor = '#FF9EB3';
  static const String eyesColor = '#1C1C1C';
  static const String eyesHighlight = '#FFFFFF';
  
  // Idle System
  static const int baseCoinsPerMin = 6;
  static const int baseCoinGeneration = 1; // Base coins per interval
  static const int idleCoinInterval = 30; // Seconds between coin generation
  static const int offlineCapMinutes = 480; // 8 hours
  static const int maxOfflineHours = 8; // Maximum offline time for rewards
  static const double maxMoodBonus = 0.20; // +20%
  static const double idleUpgradePerLevel = 0.05; // +5% per level
  static const double upgradeCostMultiplier = 1.25;
  static const int maxUpgradeLevel = 10;
  
  // Attribute Decay Rates (per hour)
  static const double attributeDecayRate = 0.06; // Base decay rate 6% per hour
  static const double hungerDecayPerHour = 0.08; // 8%
  static const double funDecayPerHour = 0.08;
  static const double hygieneDecayPerHour = 0.08;
  static const double energyDecayAwakePerHour = 0.04; // 4%
  static const double energySleepRecoveryPerHour = 0.20; // +20%
  
  // Mood Calculation Weights
  static const double hungerWeight = 0.30;
  static const double funWeight = 0.30;
  static const double hygieneWeight = 0.20;
  static const double energyWeight = 0.20;
  
  // Mood Thresholds
  static const double highMoodThreshold = 90.0;
  static const double lowMoodThreshold = 20.0;
  static const double escapeMoodThreshold = 20.0;
  
  // Escape Event Parameters
  static const int irritatedWarningSeconds = 15;
  static const int escapeTriggerseconds = 25;
  static const int escapeCooldownMinutes = 30;
  static const int noEscapeOnStartMinutes = 3;
  static const int cityEventDurationSeconds = 60;
  static const double confusionBaseRatePerMin = 12.0;
  static const double confusionLowMoodMultiplier = 1.5; // +50% if mood < 10
  
  // Escape Event Actions
  static const double calmConfusionReduction = 6.0;
  static const double calmMoodIncrease = 2.0;
  static const int calmTapsRequired = 5;
  static const int calmTimeWindowSeconds = 2;
  
  static const double playConfusionReduction = 12.0;
  static const double playEventFunIncrease = 4.0;
  static const int playBubblesRequired = 10;
  static const int playTimeLimit = 12;
  
  static const double snackConfusionReduction = 10.0;
  static const double snackHungerIncrease = 8.0;
  
  static const double lullabyConfusionReduction = 18.0;
  static const double lullabyEnergyIncrease = 10.0;
  static const int lullabyDurationSeconds = 8;
  static const int lullabyCooldownSeconds = 30;
  
  // Escape Event Win/Lose
  static const double winConfusionThreshold = 10.0;
  static const double winMoodThreshold = 60.0;
  static const int winMoodDurationSeconds = 8;
  static const double loseConfusionThreshold = 100.0;
  static const double loseTimeEndConfusionThreshold = 50.0;
  
  // Escape Event Rewards
  static const int winCoinsMin = 200;
  static const int winCoinsMax = 350;
  static const int winAffection = 40;
  static const double winRareFragmentChance = 0.10; // 10%
  static const double winIdleBuffPercent = 0.10; // +10%
  static const int winIdleBuffMinutes = 30;
  
  // Escape Event Penalties
  static const double loseCoinsPenaltyPercent = 0.05; // -5%
  static const int loseCoinsPenaltyMax = 400;
  static const double loseIdleDebuffPercent = 0.10; // -10%
  static const int loseIdleDebuffMinutes = 20;
  static const int loseMoodFloor = 25;
  static const int loseMoodFloorMinutes = 10;
  
  // Gacha System
  static const double gachaCommonOdds = 0.60;
  static const double gachaUncommonOdds = 0.25;
  static const double gachaRareOdds = 0.10;
  static const double gachaEpicOdds = 0.04;
  static const double gachaLegendaryOdds = 0.01;
  
  static const int gachaPityStart = 20;
  static const double gachaPityEpicStep = 0.005; // +0.5%
  static const double gachaPityLegendaryStep = 0.001; // +0.1%
  
  // Evolution Requirements
  static const int juvenileLevel = 5;
  static const int juvenileAffection = 80;
  static const int juvenileFragmentsCommon = 3;
  
  static const int adultLevel = 15;
  static const int adultAffection = 300;
  static const int adultFragmentsRare = 2;
  
  static const double evolutionIdleBonus = 0.15; // +15% per stage
  
  // Evolution level requirements (aliases for consistency)
  static const int evolutionLevelJuvenile = juvenileLevel;
  static const int evolutionAffectionJuvenile = juvenileAffection;
  static const int evolutionLevelAdult = adultLevel;
  static const int evolutionAffectionAdult = adultAffection;
  static const int evolutionLevelRare = 25;
  static const int evolutionAffectionRare = 600;
  static const int evolutionLevelLegendary = 40;
  static const int evolutionAffectionLegendary = 1000;
  
  // Animation Durations (milliseconds)
  static const int idleAnimationMs = 120; // 8 frames @ 0.12s
  static const int eatAnimationMs = 80; // 10 frames @ 0.08s
  static const int playAnimationMs = 80;
  static const int bathAnimationMs = 80;
  static const int sleepAnimationMs = 120;
  static const int happyAnimationMs = 80; // 6 frames
  static const int sadAnimationMs = 80;
  static const int evolveAnimationMs = 70; // 12 frames
  
  // Action Rewards
  static const int feedCoinsReward = 5;
  static const int feedAffectionReward = 3;
  static const int feedXpReward = 10;
  static const double feedHungerIncrease = 0.25;
  
  static const int playCoinsReward = 3;
  static const int playAffectionReward = 5;
  static const int playXpReward = 15;
  static const double playFunIncrease = 0.30;
  
  static const int bathCoinsReward = 2;
  static const int bathAffectionReward = 2;
  static const int bathXpReward = 8;
  static const double bathHygieneIncrease = 0.35;
  
  static const int sleepXpReward = 5;
  static const double sleepEnergyRecoveryRate = 0.20; // per hour
  
  // Action Cooldowns (seconds)
  static const int feedCooldown = 30;
  static const int playCooldown = 20;
  static const int bathCooldown = 60;
  static const int sleepMinimumDuration = 60;
  
  // Save System
  static const int autoSaveIntervalSeconds = 30;
  static const int maxSaveBackups = 3;
  
  // UI Parameters
  static const double buttonMinHitSize = 44.0;
  static const double iconSize = 24.0;
  static const double barHeight = 8.0;
  static const double hudPadding = 16.0;
  static const double animationSpeed = 1.0;
  
  // Mini-game: Tap Bubbles
  static const int bubbleGameDuration = 12; // seconds
  static const int bubbleTargetCount = 10;
  static const double bubbleMinSize = 40.0;
  static const double bubbleMaxSize = 60.0;
  static const double bubbleSpeed = 50.0; // pixels per second
}

/// Rarity levels for gacha and items
enum Rarity {
  common,
  uncommon,
  rare,
  epic,
  legendary,
}

/// Evolution stages
enum EvolutionStage {
  baby,
  juvenile,
  adult,
  rare,
  legendary,
}

/// Kaijuu emotional states
enum KaijuuAnimationState {
  idle,
  happy,
  sad,
  sleeping,
  eating,
  playing,
  bathing,
  irritated,
  escaped,
  evolving,
}

/// Buff and debuff types
enum BuffType {
  idleBoost,
  moodBoost,
  decayReduction,
  xpMultiplier,
  affectionMultiplier,
}

/// Item types for inventory
enum ItemType {
  food,
  toy,
  cosmetic,
  fragment,
  booster,
  catalyst,
  mascot,
}

/// Currency types
enum CurrencyType {
  coins,
  affection,
  tickets,
  gems, // premium currency for future
}