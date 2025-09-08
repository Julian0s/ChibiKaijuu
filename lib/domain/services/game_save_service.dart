import 'dart:developer';
import '../../config/constants.dart';
import '../models/kaijuu.dart';
import '../models/currency.dart';
import '../models/inventory_item.dart';
import 'storage_service.dart';

/// High-level service for saving and loading game data
class GameSaveService {
  final StorageService _storage;

  GameSaveService(this._storage);

  /// Initialize the save service
  Future<void> initialize() async {
    await _storage.initialize();
  }

  /// Save Kaijuu data
  Future<void> saveKaijuu(Kaijuu kaijuu) async {
    try {
      await _storage.save(Constants.storageKeyKaijuuState, kaijuu.toJson());
      log('Kaijuu data saved successfully');
    } catch (e) {
      log('Error saving Kaijuu data: $e');
      throw GameSaveException('Failed to save Kaijuu data: $e');
    }
  }

  /// Load Kaijuu data
  Future<Kaijuu?> loadKaijuu() async {
    try {
      final data = await _storage.load(Constants.storageKeyKaijuuState);
      if (data == null) return null;
      
      return Kaijuu.fromJson(data);
    } catch (e) {
      log('Error loading Kaijuu data: $e');
      return null;
    }
  }

  /// Save currency data
  Future<void> saveCurrency(Currency currency) async {
    try {
      await _storage.save(Constants.storageKeyUserData, {
        'currency': currency.toJson(),
        'lastSaved': DateTime.now().toIso8601String(),
      });
      log('Currency data saved successfully');
    } catch (e) {
      log('Error saving currency data: $e');
      throw GameSaveException('Failed to save currency data: $e');
    }
  }

  /// Load currency data
  Future<Currency> loadCurrency() async {
    try {
      final data = await _storage.load(Constants.storageKeyUserData);
      if (data == null) {
        return Currency.initial();
      }
      
      final currencyData = data['currency'] as Map<String, dynamic>?;
      if (currencyData == null) {
        return Currency.initial();
      }
      
      return Currency.fromJson(currencyData);
    } catch (e) {
      log('Error loading currency data: $e');
      return Currency.initial();
    }
  }

  /// Save inventory data
  Future<void> saveInventory(List<InventoryItem> items) async {
    try {
      final itemsData = items.map((item) => item.toJson()).toList();
      await _storage.save(Constants.storageKeyInventory, {
        'items': itemsData,
        'lastUpdated': DateTime.now().toIso8601String(),
      });
      log('Inventory data saved successfully (${items.length} items)');
    } catch (e) {
      log('Error saving inventory data: $e');
      throw GameSaveException('Failed to save inventory data: $e');
    }
  }

  /// Load inventory data
  Future<List<InventoryItem>> loadInventory() async {
    try {
      final data = await _storage.load(Constants.storageKeyInventory);
      if (data == null) return [];
      
      final itemsData = data['items'] as List<dynamic>?;
      if (itemsData == null) return [];
      
      return itemsData
          .cast<Map<String, dynamic>>()
          .map((itemData) => InventoryItem.fromJson(itemData))
          .toList();
    } catch (e) {
      log('Error loading inventory data: $e');
      return [];
    }
  }

  /// Save gacha pity counters
  Future<void> saveGachaPity(Map<String, int> pityCounters) async {
    try {
      await _storage.save(Constants.storageKeyGachaPity, {
        'counters': pityCounters,
        'lastUpdated': DateTime.now().toIso8601String(),
      });
      log('Gacha pity data saved successfully');
    } catch (e) {
      log('Error saving gacha pity data: $e');
      throw GameSaveException('Failed to save gacha pity data: $e');
    }
  }

  /// Load gacha pity counters
  Future<Map<String, int>> loadGachaPity() async {
    try {
      final data = await _storage.load(Constants.storageKeyGachaPity);
      if (data == null) return {};
      
      final counters = data['counters'] as Map<String, dynamic>?;
      if (counters == null) return {};
      
      return counters.map((key, value) => MapEntry(key, value as int));
    } catch (e) {
      log('Error loading gacha pity data: $e');
      return {};
    }
  }

  /// Save last seen timestamp
  Future<void> saveLastSeen(DateTime timestamp) async {
    try {
      await _storage.save(Constants.storageKeyLastSeen, {
        'timestamp': timestamp.toIso8601String(),
      });
    } catch (e) {
      log('Error saving last seen timestamp: $e');
    }
  }

  /// Load last seen timestamp
  Future<DateTime?> loadLastSeen() async {
    try {
      final data = await _storage.load(Constants.storageKeyLastSeen);
      if (data == null) return null;
      
      final timestampStr = data['timestamp'] as String?;
      if (timestampStr == null) return null;
      
      return DateTime.parse(timestampStr);
    } catch (e) {
      log('Error loading last seen timestamp: $e');
      return null;
    }
  }

  /// Save all game data
  Future<void> saveAll({
    required Kaijuu kaijuu,
    required Currency currency,
    required List<InventoryItem> inventory,
    required Map<String, int> gachaPity,
  }) async {
    try {
      // Use a batch operation to save all data
      await Future.wait([
        saveKaijuu(kaijuu),
        saveCurrency(currency),
        saveInventory(inventory),
        saveGachaPity(gachaPity),
        saveLastSeen(DateTime.now()),
      ]);
      log('All game data saved successfully');
    } catch (e) {
      log('Error saving all game data: $e');
      throw GameSaveException('Failed to save game data: $e');
    }
  }

  /// Load all game data
  Future<GameSaveData> loadAll() async {
    try {
      final results = await Future.wait([
        loadKaijuu(),
        loadCurrency(),
        loadInventory(),
        loadGachaPity(),
        loadLastSeen(),
      ]);

      return GameSaveData(
        kaijuu: results[0] as Kaijuu?,
        currency: results[1] as Currency,
        inventory: results[2] as List<InventoryItem>,
        gachaPity: results[3] as Map<String, int>,
        lastSeen: results[4] as DateTime?,
      );
    } catch (e) {
      log('Error loading all game data: $e');
      // Return default data on error
      return GameSaveData(
        kaijuu: null,
        currency: Currency.initial(),
        inventory: [],
        gachaPity: {},
        lastSeen: null,
      );
    }
  }

  /// Check if save data exists
  Future<bool> hasSaveData() async {
    try {
      return await _storage.exists(Constants.storageKeyKaijuuState);
    } catch (e) {
      return false;
    }
  }

  /// Delete all save data
  Future<void> deleteSaveData() async {
    try {
      await _storage.clear();
      log('All save data deleted');
    } catch (e) {
      log('Error deleting save data: $e');
      throw GameSaveException('Failed to delete save data: $e');
    }
  }

  /// Get save data size
  Future<int> getSaveDataSize() async {
    try {
      return await _storage.getStorageSize();
    } catch (e) {
      log('Error getting save data size: $e');
      return 0;
    }
  }

  /// Export save data as JSON string
  Future<String> exportSaveData() async {
    try {
      final data = await loadAll();
      return data.toJsonString();
    } catch (e) {
      log('Error exporting save data: $e');
      throw GameSaveException('Failed to export save data: $e');
    }
  }

  /// Import save data from JSON string
  Future<void> importSaveData(String jsonString) async {
    try {
      final data = GameSaveData.fromJsonString(jsonString);
      if (data.kaijuu != null) {
        await saveAll(
          kaijuu: data.kaijuu!,
          currency: data.currency,
          inventory: data.inventory,
          gachaPity: data.gachaPity,
        );
      }
      log('Save data imported successfully');
    } catch (e) {
      log('Error importing save data: $e');
      throw GameSaveException('Failed to import save data: $e');
    }
  }
}

/// Complete game save data structure
class GameSaveData {
  final Kaijuu? kaijuu;
  final Currency currency;
  final List<InventoryItem> inventory;
  final Map<String, int> gachaPity;
  final DateTime? lastSeen;

  const GameSaveData({
    required this.kaijuu,
    required this.currency,
    required this.inventory,
    required this.gachaPity,
    required this.lastSeen,
  });

  /// Convert to JSON string for export
  String toJsonString() {
    final Map<String, dynamic> data = {
      'kaijuu': kaijuu?.toJson(),
      'currency': currency.toJson(),
      'inventory': inventory.map((item) => item.toJson()).toList(),
      'gachaPity': gachaPity,
      'lastSeen': lastSeen?.toIso8601String(),
      'version': '1.0.0',
      'exportedAt': DateTime.now().toIso8601String(),
    };
    
    return data.toString(); // In real implementation, use proper JSON encoding
  }

  /// Create from JSON string for import
  static GameSaveData fromJsonString(String jsonString) {
    // In real implementation, parse the JSON properly
    throw UnimplementedError('JSON import not implemented yet');
  }
}

/// Custom exception for save/load operations
class GameSaveException implements Exception {
  final String message;
  
  const GameSaveException(this.message);
  
  @override
  String toString() => 'GameSaveException: $message';
}