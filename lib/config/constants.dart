/// Application-wide constants
class Constants {
  // Storage Keys
  static const String storageKeyPrefix = 'chibikaijuu_';
  static const String storageKeyUserData = '${storageKeyPrefix}user_data';
  static const String storageKeyKaijuuState = '${storageKeyPrefix}kaijuu_state';
  static const String storageKeyInventory = '${storageKeyPrefix}inventory';
  static const String storageKeySettings = '${storageKeyPrefix}settings';
  static const String storageKeyLastSeen = '${storageKeyPrefix}last_seen';
  static const String storageKeyGachaPity = '${storageKeyPrefix}gacha_pity';
  
  // Firebase Collections (for future)
  static const String firebaseUsers = 'users';
  static const String firebaseKaijuuStates = 'kaijuu_states';
  static const String firebaseInventory = 'inventory';
  static const String firebaseGachaRolls = 'gacha_rolls';
  static const String firebaseMissions = 'missions';
  static const String firebaseLeaderboard = 'leaderboard';
  
  // Asset Paths
  static const String spritesPath = 'assets/sprites/';
  static const String kaijuuSpritesPath = '${spritesPath}kaijuu/';
  static const String envSpritesPath = '${spritesPath}env/';
  static const String citySpritesPath = '${spritesPath}city/';
  static const String uiSpritesPath = '${spritesPath}ui/';
  
  // Sprite Names (placeholders for now)
  static const String kaijuuIdleSprite = 'kaijuu_idle.png';
  static const String kaijuuHappySprite = 'kaijuu_happy.png';
  static const String kaijuuSadSprite = 'kaijuu_sad.png';
  static const String kaijuuSleepSprite = 'kaijuu_sleep.png';
  static const String kaijuuEatSprite = 'kaijuu_eat.png';
  static const String kaijuuPlaySprite = 'kaijuu_play.png';
  static const String kaijuuBathSprite = 'kaijuu_bath.png';
  
  // Parallax Layers
  static const String habitatSkyLayer = 'sky.png';
  static const String habitatCloudsLayer = 'clouds.png';
  static const String habitatHillsLayer = 'hills.png';
  static const String habitatTreesLayer = 'trees.png';
  static const String habitatPlatformLayer = 'platform.png';
  
  static const String citySkyLayer = 'city_sky.png';
  static const String cityFarLayer = 'city_far.png';
  static const String cityMidLayer = 'city_mid.png';
  static const String cityNearLayer = 'city_near.png';
  
  // UI Elements
  static const String buttonFeed = 'btn_feed.png';
  static const String buttonPlay = 'btn_play.png';
  static const String buttonBath = 'btn_bath.png';
  static const String buttonSleep = 'btn_sleep.png';
  static const String buttonInventory = 'btn_inventory.png';
  static const String buttonGacha = 'btn_gacha.png';
  
  // Sound Effects (for future)
  static const String sfxButtonTap = 'button_tap.mp3';
  static const String sfxKaijuuHappy = 'kaijuu_happy.mp3';
  static const String sfxKaijuuSad = 'kaijuu_sad.mp3';
  static const String sfxCoinCollect = 'coin_collect.mp3';
  static const String sfxGachaRoll = 'gacha_roll.mp3';
  static const String sfxGachaOpen = 'gacha_open.mp3';
  static const String sfxEvolve = 'evolve.mp3';
  static const String sfxWarning = 'warning.mp3';
  static const String sfxEscape = 'escape.mp3';
  
  // Music Tracks (for future)
  static const String musicHabitat = 'habitat_theme.mp3';
  static const String musicCity = 'city_theme.mp3';
  static const String musicGacha = 'gacha_theme.mp3';
  
  // Timing Constants
  static const Duration decayUpdateInterval = Duration(seconds: 10);
  static const Duration idleUpdateInterval = Duration(seconds: 1);
  static const Duration saveInterval = Duration(seconds: 30);
  static const Duration moodCheckInterval = Duration(milliseconds: 500);
  
  // Animation Tags
  static const String animationIdle = 'idle';
  static const String animationHappy = 'happy';
  static const String animationSad = 'sad';
  static const String animationSleep = 'sleep';
  static const String animationEat = 'eat';
  static const String animationPlay = 'play';
  static const String animationBath = 'bath';
  static const String animationEvolve = 'evolve';
  
  // Text Styles Keys
  static const String fontFamily = 'Roboto';
  static const double fontSizeSmall = 12.0;
  static const double fontSizeMedium = 16.0;
  static const double fontSizeLarge = 20.0;
  static const double fontSizeTitle = 24.0;
  
  // Z-Index Layers
  static const double zIndexBackground = 0.0;
  static const double zIndexParallaxFar = 1.0;
  static const double zIndexParallaxMid = 2.0;
  static const double zIndexParallaxNear = 3.0;
  static const double zIndexPlatform = 4.0;
  static const double zIndexShadow = 5.0;
  static const double zIndexKaijuu = 6.0;
  static const double zIndexEffects = 7.0;
  static const double zIndexUI = 8.0;
  static const double zIndexOverlay = 9.0;
  
  // Default Values
  static const int defaultStartingCoins = 100;
  static const int defaultStartingAffection = 0;
  static const int defaultStartingLevel = 1;
  static const int defaultStartingXp = 0;
  static const double defaultAttributeValue = 0.7; // 70%
  
  // Validation Limits
  static const int maxNameLength = 20;
  static const int maxCoins = 999999999;
  static const int maxLevel = 100;
  static const int maxInventorySlots = 100;
  
  // Error Messages
  static const String errorNoInternet = 'No internet connection';
  static const String errorSaveFailed = 'Failed to save game';
  static const String errorLoadFailed = 'Failed to load game';
  static const String errorInvalidData = 'Invalid game data';
  static const String errorFirebaseAuth = 'Authentication failed';
  
  // Success Messages
  static const String successSaved = 'Game saved!';
  static const String successEvolved = 'Your Kaijuu evolved!';
  static const String successGachaRare = 'Rare item obtained!';
  static const String successCityWin = 'City saved!';
  
  // Tutorial Keys
  static const String tutorialFirstFeed = 'tutorial_first_feed';
  static const String tutorialFirstPlay = 'tutorial_first_play';
  static const String tutorialFirstGacha = 'tutorial_first_gacha';
  static const String tutorialFirstEscape = 'tutorial_first_escape';
  static const String tutorialFirstEvolution = 'tutorial_first_evolution';
}