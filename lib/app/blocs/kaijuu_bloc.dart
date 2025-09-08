import 'dart:async';
import 'dart:developer';
import 'dart:math' as math;
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../config/game_config.dart';
import '../../config/constants.dart';
import '../../domain/models/kaijuu.dart';
import '../../domain/models/currency.dart';
import '../../domain/models/inventory_item.dart';
import '../../domain/services/game_save_service.dart';
import 'kaijuu_event.dart';
import 'kaijuu_state.dart';

/// Bloc that manages the main Kaijuu game state
class KaijuuBloc extends Bloc<KaijuuEvent, KaijuuState> {
  final GameSaveService _saveService;
  
  // Timers
  Timer? _autoUpdateTimer;
  Timer? _cityEventTimer;
  
  // City event state
  double _cityEventConfusion = 0.0;
  int _cityEventTimeRemaining = 0;
  Map<String, DateTime> _cityEventCooldowns = {};
  
  KaijuuBloc(this._saveService) : super(const KaijuuInitial()) {
    // Register event handlers
    on<InitializeKaijuuEvent>(_onInitialize);
    on<UpdateTimeEvent>(_onUpdateTime);
    on<SaveGameEvent>(_onSaveGame);
    on<LoadGameEvent>(_onLoadGame);
    on<FeedKaijuuEvent>(_onFeedKaijuu);
    on<PlayWithKaijuuEvent>(_onPlayWithKaijuu);
    on<BathKaijuuEvent>(_onBathKaijuu);
    on<SleepKaijuuEvent>(_onSleepKaijuu);
    on<WakeUpKaijuuEvent>(_onWakeUpKaijuu);
    on<KaijuuTappedEvent>(_onKaijuuTapped);
    on<EvolveKaijuuEvent>(_onEvolveKaijuu);
    on<UseItemEvent>(_onUseItem);
    on<TriggerEscapeEvent>(_onTriggerEscape);
    on<CityEventActionEvent>(_onCityEventAction);
    on<CompleteCityEventEvent>(_onCompleteCityEvent);
    on<AddItemEvent>(_onAddItem);
    on<RemoveItemEvent>(_onRemoveItem);
    on<ToggleItemEquipEvent>(_onToggleItemEquip);
    on<ApplyBuffEvent>(_onApplyBuff);
    on<ApplyDebuffEvent>(_onApplyDebuff);
    on<CreateNewKaijuuEvent>(_onCreateNewKaijuu);
    on<ResetGameEvent>(_onResetGame);
    on<HandleOfflineTimeEvent>(_onHandleOfflineTime);
  }
  
  /// Initialize the Kaijuu system
  Future<void> _onInitialize(InitializeKaijuuEvent event, Emitter<KaijuuState> emit) async {
    emit(const KaijuuInitial());
    
    try {
      log('Initializing KaijuuBloc...');
      
      // Load save data
      final saveData = await _saveService.loadAll();
      
      Kaijuu kaijuu;
      Currency currency = saveData.currency;
      
      if (saveData.kaijuu != null) {
        // Existing save data
        kaijuu = saveData.kaijuu!;
        
        // Handle offline time if applicable
        if (saveData.lastSeen != null) {
          final now = DateTime.now();
          final offlineMinutes = now.difference(saveData.lastSeen!).inMinutes;
          
          if (offlineMinutes > 0) {
            log('Handling offline time: $offlineMinutes minutes');
            
            // Update Kaijuu with offline time
            kaijuu = kaijuu.updateWithTime(now);
            
            // Calculate offline earnings
            final offlineCoins = currency.calculateIdleCoins(
              offlineMinutes.toDouble(),
              kaijuu.totalIdleMultiplier,
            );
            
            if (offlineCoins > 0) {
              currency = currency.addCoins(offlineCoins);
              
              // Show offline rewards if significant
              if (offlineMinutes >= 30) {
                emit(KaijuuShowingOfflineRewards(
                  kaijuu: kaijuu,
                  currency: currency,
                  inventory: saveData.inventory,
                  gachaPity: saveData.gachaPity,
                  offlineCoins: offlineCoins,
                  offlineTime: Duration(minutes: offlineMinutes),
                ));
                
                // Auto-transition to normal state after showing rewards
                await Future.delayed(const Duration(seconds: 3));
              }
            }
          }
        }
      } else {
        // No save data - create new Kaijuu
        log('No save data found, creating new Kaijuu');
        kaijuu = Kaijuu.create('My Kaijuu');
        currency = Currency.initial();
      }
      
      // Emit loaded state
      emit(KaijuuLoaded(
        kaijuu: kaijuu,
        currency: currency,
        inventory: saveData.inventory,
        gachaPity: saveData.gachaPity,
      ));
      
      // Start auto-update timer
      _startAutoUpdateTimer();
      
      log('KaijuuBloc initialized successfully');
      
    } catch (e, stackTrace) {
      log('Error initializing KaijuuBloc: $e', stackTrace: stackTrace);
      emit(KaijuuError('Failed to initialize: $e'));
    }
  }
  
  /// Update time-based systems
  Future<void> _onUpdateTime(UpdateTimeEvent event, Emitter<KaijuuState> emit) async {
    if (state is! KaijuuLoaded) return;
    
    final currentState = state as KaijuuLoaded;
    if (currentState.kaijuu == null) return;
    
    final now = DateTime.now();
    final updatedKaijuu = currentState.kaijuu!.updateWithTime(now);
    
    // Calculate idle earnings
    final minutesSinceUpdate = now.difference(currentState.kaijuu!.lastUpdated).inMinutes;
    var currency = currentState.currency;
    
    if (minutesSinceUpdate > 0) {
      final idleCoins = currency.calculateIdleCoins(
        minutesSinceUpdate.toDouble(),
        updatedKaijuu.totalIdleMultiplier,
      );
      
      if (idleCoins > 0) {
        currency = currency.addCoins(idleCoins);
      }
    }
    
    // Check for escape trigger
    if (updatedKaijuu.attributes.mood <= GameConfig.escapeMoodThreshold &&
        updatedKaijuu.canEscape()) {
      // Don't emit here - let MoodMonitor handle the escape trigger
      log('Low mood detected: ${updatedKaijuu.attributes.mood}');
    }
    
    emit(currentState.copyWith(
      kaijuu: updatedKaijuu,
      currency: currency,
    ));
  }
  
  /// Save game data
  Future<void> _onSaveGame(SaveGameEvent event, Emitter<KaijuuState> emit) async {
    if (state is! KaijuuLoaded) return;
    
    final currentState = state as KaijuuLoaded;
    if (currentState.kaijuu == null) return;
    
    try {
      emit(KaijuuSaving(
        kaijuu: currentState.kaijuu,
        currency: currentState.currency,
        inventory: currentState.inventory,
        gachaPity: currentState.gachaPity,
      ));
      
      await _saveService.saveAll(
        kaijuu: currentState.kaijuu!,
        currency: currentState.currency,
        inventory: currentState.inventory,
        gachaPity: currentState.gachaPity,
      );
      
      emit(currentState);
      log('Game saved successfully');
      
    } catch (e) {
      log('Error saving game: $e');
      emit(currentState.copyWith(error: 'Failed to save: $e'));
    }
  }
  
  /// Load game data
  Future<void> _onLoadGame(LoadGameEvent event, Emitter<KaijuuState> emit) async {
    add(const InitializeKaijuuEvent());
  }
  
  /// Feed the Kaijuu
  Future<void> _onFeedKaijuu(FeedKaijuuEvent event, Emitter<KaijuuState> emit) async {
    if (state is! KaijuuLoaded) return;
    
    final currentState = state as KaijuuLoaded;
    if (currentState.kaijuu == null) return;
    
    final kaijuu = currentState.kaijuu!;
    
    // Check if action is available
    if (!kaijuu.canFeed()) {
      log('Feed action on cooldown');
      return;
    }
    
    // Perform feed action
    final fedKaijuu = kaijuu.feed();
    
    // Award coins
    var currency = currentState.currency.addCoins(GameConfig.feedCoinsReward);
    
    emit(currentState.copyWith(
      kaijuu: fedKaijuu,
      currency: currency,
    ));
    
    log('Fed Kaijuu - Hunger: ${fedKaijuu.attributes.hungerPercent}%');
  }
  
  /// Play with the Kaijuu
  Future<void> _onPlayWithKaijuu(PlayWithKaijuuEvent event, Emitter<KaijuuState> emit) async {
    if (state is! KaijuuLoaded) return;
    
    final currentState = state as KaijuuLoaded;
    if (currentState.kaijuu == null) return;
    
    final kaijuu = currentState.kaijuu!;
    
    if (!kaijuu.canPlay()) {
      log('Play action on cooldown');
      return;
    }
    
    final playedKaijuu = kaijuu.play();
    var currency = currentState.currency.addCoins(GameConfig.playCoinsReward);
    
    emit(currentState.copyWith(
      kaijuu: playedKaijuu,
      currency: currency,
    ));
    
    log('Played with Kaijuu - Fun: ${playedKaijuu.attributes.funPercent}%');
  }
  
  /// Give Kaijuu a bath
  Future<void> _onBathKaijuu(BathKaijuuEvent event, Emitter<KaijuuState> emit) async {
    if (state is! KaijuuLoaded) return;
    
    final currentState = state as KaijuuLoaded;
    if (currentState.kaijuu == null) return;
    
    final kaijuu = currentState.kaijuu!;
    
    if (!kaijuu.canBath()) {
      log('Bath action on cooldown');
      return;
    }
    
    final bathedKaijuu = kaijuu.bath();
    var currency = currentState.currency.addCoins(GameConfig.bathCoinsReward);
    
    emit(currentState.copyWith(
      kaijuu: bathedKaijuu,
      currency: currency,
    ));
    
    log('Bathed Kaijuu - Hygiene: ${bathedKaijuu.attributes.hygienePercent}%');
  }
  
  /// Put Kaijuu to sleep
  Future<void> _onSleepKaijuu(SleepKaijuuEvent event, Emitter<KaijuuState> emit) async {
    if (state is! KaijuuLoaded) return;
    
    final currentState = state as KaijuuLoaded;
    if (currentState.kaijuu == null) return;
    
    final kaijuu = currentState.kaijuu!;
    
    if (!kaijuu.canSleep()) {
      log('Cannot sleep - already sleeping or energy too high');
      return;
    }
    
    final sleepingKaijuu = kaijuu.startSleep();
    
    emit(currentState.copyWith(kaijuu: sleepingKaijuu));
    log('Kaijuu went to sleep');
  }
  
  /// Wake up Kaijuu
  Future<void> _onWakeUpKaijuu(WakeUpKaijuuEvent event, Emitter<KaijuuState> emit) async {
    if (state is! KaijuuLoaded) return;
    
    final currentState = state as KaijuuLoaded;
    if (currentState.kaijuu == null || !currentState.kaijuu!.isSleeping) return;
    
    final awakeTEKaijuu = currentState.kaijuu!.wakeUp();
    
    emit(currentState.copyWith(kaijuu: awakeTEKaijuu));
    log('Kaijuu woke up');
  }
  
  /// Handle Kaijuu tap
  Future<void> _onKaijuuTapped(KaijuuTappedEvent event, Emitter<KaijuuState> emit) async {
    if (state is! KaijuuLoaded) return;
    
    final currentState = state as KaijuuLoaded;
    if (currentState.kaijuu == null) return;
    
    // Small mood boost from tapping
    final kaijuu = currentState.kaijuu!;
    final updatedAttributes = kaijuu.attributes.addFun(0.02); // +2% fun
    final updatedKaijuu = kaijuu.copyWith(attributes: updatedAttributes);
    
    emit(currentState.copyWith(kaijuu: updatedKaijuu));
    log('Kaijuu tapped - small mood boost');
  }
  
  /// Use item on Kaijuu
  Future<void> _onUseItem(UseItemEvent event, Emitter<KaijuuState> emit) async {
    if (state is! KaijuuLoaded) return;
    
    final currentState = state as KaijuuLoaded;
    if (currentState.kaijuu == null) return;
    
    // Find item in inventory
    final item = currentState.inventory.firstWhere(
      (item) => item.key == event.itemKey,
      orElse: () => throw Exception('Item not found: ${event.itemKey}'),
    );
    
    if (!item.isConsumable) {
      log('Item ${event.itemKey} is not consumable');
      return;
    }
    
    if (item.quantity <= 0) {
      log('Item ${event.itemKey} out of stock');
      return;
    }
    
    // Apply item effects
    var kaijuu = currentState.kaijuu!;
    var attributes = kaijuu.attributes;
    
    for (final entry in item.effects.entries) {
      switch (entry.key) {
        case 'hunger':
          attributes = attributes.addHunger(entry.value);
          break;
        case 'fun':
          attributes = attributes.addFun(entry.value);
          break;
        case 'hygiene':
          attributes = attributes.addHygiene(entry.value);
          break;
        case 'energy':
          attributes = attributes.addEnergy(entry.value);
          break;
        case 'affection':
          kaijuu = kaijuu.addAffection(entry.value);
          break;
      }
    }
    
    kaijuu = kaijuu.copyWith(attributes: attributes);
    
    // Remove item from inventory
    final updatedInventory = currentState.inventory.map((invItem) {
      if (invItem.key == event.itemKey) {
        return invItem.removeQuantity(1);
      }
      return invItem;
    }).where((item) => item.quantity > 0).toList();
    
    emit(currentState.copyWith(
      kaijuu: kaijuu,
      inventory: updatedInventory,
    ));
    
    log('Used item ${event.itemKey} on Kaijuu');
  }
  
  /// Trigger escape to city event
  Future<void> _onTriggerEscape(TriggerEscapeEvent event, Emitter<KaijuuState> emit) async {
    if (state is! KaijuuLoaded) return;
    
    final currentState = state as KaijuuLoaded;
    if (currentState.kaijuu == null) return;
    
    // Initialize city event
    _cityEventConfusion = 0.0;
    _cityEventTimeRemaining = GameConfig.cityEventDurationSeconds;
    _cityEventCooldowns = {};
    
    // Set escape cooldown
    final now = DateTime.now();
    final cooldownEnd = now.add(Duration(minutes: GameConfig.escapeCooldownMinutes));
    final kaijuu = currentState.kaijuu!.copyWith(escapeEventEndTime: cooldownEnd);
    
    emit(KaijuuInCityEvent(
      kaijuu: kaijuu,
      currency: currentState.currency,
      inventory: currentState.inventory,
      gachaPity: currentState.gachaPity,
      confusion: _cityEventConfusion,
      timeRemaining: _cityEventTimeRemaining,
      actionCooldowns: _cityEventCooldowns,
    ));
    
    // Start city event timer
    _startCityEventTimer();
    
    log('Escape to city event started');
  }
  
  /// Handle city event actions
  Future<void> _onCityEventAction(CityEventActionEvent event, Emitter<KaijuuState> emit) async {
    if (state is! KaijuuInCityEvent) return;
    
    final currentState = state as KaijuuInCityEvent;
    final now = DateTime.now();
    
    // Check cooldown
    final lastUsed = currentState.actionCooldowns[event.action];
    if (lastUsed != null) {
      final cooldownTime = switch (event.action) {
        'lullaby' => GameConfig.lullabyCooldownSeconds,
        _ => 0,
      };
      
      if (now.difference(lastUsed).inSeconds < cooldownTime) {
        log('Action ${event.action} on cooldown');
        return;
      }
    }
    
    // Apply action effects
    var kaijuu = currentState.kaijuu!;
    var confusion = currentState.confusion;
    var attributes = kaijuu.attributes;
    
    switch (event.action) {
      case 'calm':
        confusion = math.max(0, confusion - GameConfig.calmConfusionReduction);
        attributes = attributes.copyWith(
          fun: (attributes.fun + (GameConfig.calmMoodIncrease / 100)).clamp(0, 1),
        );
        break;
        
      case 'play':
        confusion = math.max(0, confusion - GameConfig.playConfusionReduction);
        attributes = attributes.addFun(GameConfig.playEventFunIncrease / 100);
        break;
        
      case 'snack':
        // Check if player has consumable items
        final hasSnack = currentState.inventory.any((item) => 
          item.type == ItemType.food && item.isConsumable && item.quantity > 0);
          
        if (!hasSnack) {
          log('No snacks available');
          return;
        }
        
        confusion = math.max(0, confusion - GameConfig.snackConfusionReduction);
        attributes = attributes.addHunger(GameConfig.snackHungerIncrease / 100);
        break;
        
      case 'lullaby':
        confusion = math.max(0, confusion - GameConfig.lullabyConfusionReduction);
        attributes = attributes.addEnergy(GameConfig.lullabyEnergyIncrease / 100);
        break;
    }
    
    kaijuu = kaijuu.copyWith(attributes: attributes);
    
    // Update cooldowns
    final updatedCooldowns = Map<String, DateTime>.from(currentState.actionCooldowns);
    updatedCooldowns[event.action] = now;
    
    emit(currentState.updateCityEvent(
      confusion: confusion,
      actionCooldowns: updatedCooldowns,
    ).copyWith(kaijuu: kaijuu));
    
    log('City event action ${event.action} - Confusion: $confusion');
  }
  
  /// Complete city event
  Future<void> _onCompleteCityEvent(CompleteCityEventEvent event, Emitter<KaijuuState> emit) async {
    if (state is! KaijuuInCityEvent) return;
    
    final currentState = state as KaijuuInCityEvent;
    _stopCityEventTimer();
    
    var kaijuu = currentState.kaijuu!;
    var currency = currentState.currency;
    
    if (event.won) {
      // Apply win rewards
      final coinReward = GameConfig.winCoinsMin + 
          math.Random().nextInt(GameConfig.winCoinsMax - GameConfig.winCoinsMin);
      
      currency = currency.addCoins(coinReward);
      kaijuu = kaijuu.addAffection(GameConfig.winAffection);
      
      // Apply win buff
      final buffExpiry = DateTime.now().add(Duration(minutes: GameConfig.winIdleBuffMinutes));
      kaijuu = kaijuu.copyWith(
        activeBuffs: [...kaijuu.activeBuffs, 'relief'],
        buffExpirations: {
          ...kaijuu.buffExpirations,
          'relief': buffExpiry,
        },
      );
      
      log('City event won - rewards applied');
    } else {
      // Apply loss penalties
      currency = currency.applyEscapePenalty();
      
      // Apply loss debuff
      final debuffExpiry = DateTime.now().add(Duration(minutes: GameConfig.loseIdleDebuffMinutes));
      kaijuu = kaijuu.copyWith(
        activeDebuffs: [...kaijuu.activeDebuffs, 'sulky'],
        debuffExpirations: {
          ...kaijuu.debuffExpirations,
          'sulky': debuffExpiry,
        },
      );
      
      log('City event lost - penalties applied');
    }
    
    emit(KaijuuLoaded(
      kaijuu: kaijuu,
      currency: currency,
      inventory: currentState.inventory,
      gachaPity: currentState.gachaPity,
    ));
  }
  
  /// Add item to inventory
  Future<void> _onAddItem(AddItemEvent event, Emitter<KaijuuState> emit) async {
    if (state is! KaijuuLoaded) return;
    
    final currentState = state as KaijuuLoaded;
    
    // Get item template
    final template = ItemTemplates.getByKey(event.itemKey);
    if (template == null) {
      log('Unknown item: ${event.itemKey}');
      return;
    }
    
    // Check if item already exists in inventory
    final existingIndex = currentState.inventory.indexWhere(
      (item) => item.key == event.itemKey,
    );
    
    List<InventoryItem> updatedInventory;
    
    if (existingIndex >= 0) {
      // Update existing item quantity
      updatedInventory = List.from(currentState.inventory);
      updatedInventory[existingIndex] = 
          updatedInventory[existingIndex].addQuantity(event.quantity);
    } else {
      // Add new item
      final newItem = template.copyWith(quantity: event.quantity);
      updatedInventory = [...currentState.inventory, newItem];
    }
    
    emit(currentState.copyWith(inventory: updatedInventory));
    log('Added ${event.quantity}x ${event.itemKey} to inventory');
  }
  
  /// Remove item from inventory
  Future<void> _onRemoveItem(RemoveItemEvent event, Emitter<KaijuuState> emit) async {
    if (state is! KaijuuLoaded) return;
    
    final currentState = state as KaijuuLoaded;
    
    final updatedInventory = currentState.inventory.map((item) {
      if (item.id == event.itemId) {
        return item.removeQuantity(event.quantity);
      }
      return item;
    }).where((item) => item.quantity > 0).toList();
    
    emit(currentState.copyWith(inventory: updatedInventory));
    log('Removed ${event.quantity} items with id ${event.itemId}');
  }
  
  /// Toggle item equip status
  Future<void> _onToggleItemEquip(ToggleItemEquipEvent event, Emitter<KaijuuState> emit) async {
    if (state is! KaijuuLoaded) return;
    
    final currentState = state as KaijuuLoaded;
    
    final updatedInventory = currentState.inventory.map((item) {
      if (item.id == event.itemId) {
        return item.isEquipped ? item.unequip() : item.equip();
      }
      return item;
    }).toList();
    
    emit(currentState.copyWith(inventory: updatedInventory));
  }
  
  /// Apply buff to Kaijuu
  Future<void> _onApplyBuff(ApplyBuffEvent event, Emitter<KaijuuState> emit) async {
    if (state is! KaijuuLoaded) return;
    
    final currentState = state as KaijuuLoaded;
    if (currentState.kaijuu == null) return;
    
    final expiry = DateTime.now().add(event.duration);
    final kaijuu = currentState.kaijuu!.copyWith(
      activeBuffs: [...currentState.kaijuu!.activeBuffs, event.buffType],
      buffExpirations: {
        ...currentState.kaijuu!.buffExpirations,
        event.buffType: expiry,
      },
    );
    
    emit(currentState.copyWith(kaijuu: kaijuu));
  }
  
  /// Apply debuff to Kaijuu
  Future<void> _onApplyDebuff(ApplyDebuffEvent event, Emitter<KaijuuState> emit) async {
    if (state is! KaijuuLoaded) return;
    
    final currentState = state as KaijuuLoaded;
    if (currentState.kaijuu == null) return;
    
    final expiry = DateTime.now().add(event.duration);
    final kaijuu = currentState.kaijuu!.copyWith(
      activeDebuffs: [...currentState.kaijuu!.activeDebuffs, event.debuffType],
      debuffExpirations: {
        ...currentState.kaijuu!.debuffExpirations,
        event.debuffType: expiry,
      },
    );
    
    emit(currentState.copyWith(kaijuu: kaijuu));
  }
  
  /// Evolve Kaijuu
  Future<void> _onEvolveKaijuu(EvolveKaijuuEvent event, Emitter<KaijuuState> emit) async {
    if (state is! KaijuuLoaded) return;
    
    final currentState = state as KaijuuLoaded;
    if (currentState.kaijuu == null) return;
    
    emit(KaijuuEvolving(
      kaijuu: currentState.kaijuu,
      currency: currentState.currency,
      inventory: currentState.inventory,
      gachaPity: currentState.gachaPity,
    ));
    
    // Simulate evolution time
    await Future.delayed(const Duration(seconds: 3));
    
    final evolvedKaijuu = currentState.kaijuu!.copyWith(stage: event.newStage);
    
    emit(KaijuuLoaded(
      kaijuu: evolvedKaijuu,
      currency: currentState.currency,
      inventory: currentState.inventory,
      gachaPity: currentState.gachaPity,
    ));
    
    log('Kaijuu evolved to ${event.newStage}');
  }
  
  /// Create new Kaijuu
  Future<void> _onCreateNewKaijuu(CreateNewKaijuuEvent event, Emitter<KaijuuState> emit) async {
    final kaijuu = Kaijuu.create(event.name);
    
    emit(KaijuuLoaded(
      kaijuu: kaijuu,
      currency: Currency.initial(),
      inventory: [],
      gachaPity: {},
    ));
    
    log('Created new Kaijuu: ${event.name}');
  }
  
  /// Reset game
  Future<void> _onResetGame(ResetGameEvent event, Emitter<KaijuuState> emit) async {
    try {
      await _saveService.deleteSaveData();
      add(const InitializeKaijuuEvent());
      log('Game reset completed');
    } catch (e) {
      log('Error resetting game: $e');
      emit(KaijuuError('Failed to reset game: $e'));
    }
  }
  
  /// Handle offline time
  Future<void> _onHandleOfflineTime(HandleOfflineTimeEvent event, Emitter<KaijuuState> emit) async {
    // This is handled in the initialize method
  }
  
  /// Start auto-update timer
  void _startAutoUpdateTimer() {
    _autoUpdateTimer?.cancel();
    _autoUpdateTimer = Timer.periodic(Constants.idleUpdateInterval, (_) {
      add(const UpdateTimeEvent());
    });
  }
  
  /// Start city event timer
  void _startCityEventTimer() {
    _cityEventTimer?.cancel();
    _cityEventTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state is KaijuuInCityEvent) {
        final currentState = state as KaijuuInCityEvent;
        
        // Increase confusion
        _cityEventConfusion += GameConfig.confusionBaseRatePerMin / 60; // per second
        
        // Increase faster if mood is very low
        if (currentState.kaijuu != null && currentState.kaijuu!.attributes.mood < 10) {
          _cityEventConfusion += (GameConfig.confusionBaseRatePerMin * GameConfig.confusionLowMoodMultiplier) / 60;
        }
        
        _cityEventTimeRemaining--;
        
        // Check win/lose conditions
        final confusion = _cityEventConfusion;
        final mood = currentState.kaijuu?.attributes.mood ?? 0;
        
        bool won = false;
        bool lost = false;
        
        // Win conditions
        if (confusion <= GameConfig.winConfusionThreshold || mood >= GameConfig.winMoodThreshold) {
          won = true;
        }
        
        // Lose conditions
        if (confusion >= GameConfig.loseConfusionThreshold || 
            (_cityEventTimeRemaining <= 0 && confusion > GameConfig.loseTimeEndConfusionThreshold)) {
          lost = true;
        }
        
        if (won || lost) {
          add(CompleteCityEventEvent(won: won, confusion: confusion.round()));
        } else {
          // Update state
          final updated = currentState.updateCityEvent(
            confusion: confusion,
            timeRemaining: _cityEventTimeRemaining,
          );
          emit(updated);
        }
      }
    });
  }
  
  /// Stop city event timer
  void _stopCityEventTimer() {
    _cityEventTimer?.cancel();
    _cityEventTimer = null;
  }
  
  /// Initialize the bloc (called from outside)
  Future<void> initialize() async {
    add(const InitializeKaijuuEvent());
  }
  
  @override
  Future<void> close() {
    _autoUpdateTimer?.cancel();
    _cityEventTimer?.cancel();
    return super.close();
  }
}