import 'dart:convert';
import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/constants.dart';
import 'storage_service.dart';

/// Local storage implementation using SharedPreferences
class LocalStorageService implements StorageService {
  SharedPreferences? _prefs;
  
  static const String _backupSuffix = '_backup';
  
  @override
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    log('LocalStorageService initialized');
  }

  @override
  Future<void> save(String key, Map<String, dynamic> data) async {
    if (_prefs == null) {
      throw Exception('Storage service not initialized');
    }

    try {
      final jsonString = json.encode(data);
      
      // Create backup of existing data
      if (_prefs!.containsKey(key)) {
        final existingData = _prefs!.getString(key);
        if (existingData != null) {
          await _prefs!.setString('$key$_backupSuffix', existingData);
        }
      }
      
      // Save new data
      final success = await _prefs!.setString(key, jsonString);
      if (!success) {
        throw Exception('Failed to save data to SharedPreferences');
      }
      
      log('Data saved successfully for key: $key');
    } catch (e) {
      log('Error saving data for key $key: $e');
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>?> load(String key) async {
    if (_prefs == null) {
      throw Exception('Storage service not initialized');
    }

    try {
      final jsonString = _prefs!.getString(key);
      if (jsonString == null) {
        log('No data found for key: $key');
        return null;
      }

      final data = json.decode(jsonString) as Map<String, dynamic>;
      log('Data loaded successfully for key: $key');
      return data;
    } catch (e) {
      log('Error loading data for key $key: $e');
      
      // Try to load backup
      try {
        final backupString = _prefs!.getString('$key$_backupSuffix');
        if (backupString != null) {
          log('Loading backup data for key: $key');
          return json.decode(backupString) as Map<String, dynamic>;
        }
      } catch (backupError) {
        log('Error loading backup for key $key: $backupError');
      }
      
      return null;
    }
  }

  @override
  Future<void> delete(String key) async {
    if (_prefs == null) {
      throw Exception('Storage service not initialized');
    }

    try {
      await _prefs!.remove(key);
      await _prefs!.remove('$key$_backupSuffix'); // Also remove backup
      log('Data deleted for key: $key');
    } catch (e) {
      log('Error deleting data for key $key: $e');
      rethrow;
    }
  }

  @override
  Future<bool> exists(String key) async {
    if (_prefs == null) {
      throw Exception('Storage service not initialized');
    }

    return _prefs!.containsKey(key);
  }

  @override
  Future<List<String>> getAllKeys() async {
    if (_prefs == null) {
      throw Exception('Storage service not initialized');
    }

    final allKeys = _prefs!.getKeys().toList();
    // Filter out backup keys
    final dataKeys = allKeys.where((key) => !key.endsWith(_backupSuffix)).toList();
    return dataKeys;
  }

  @override
  Future<void> clear() async {
    if (_prefs == null) {
      throw Exception('Storage service not initialized');
    }

    try {
      // Only clear ChibiKaijuu keys, not all SharedPreferences
      final keys = await getAllKeys();
      final chibiKeys = keys.where((key) => key.startsWith(Constants.storageKeyPrefix));
      
      for (final key in chibiKeys) {
        await _prefs!.remove(key);
        await _prefs!.remove('$key$_backupSuffix');
      }
      
      log('Storage cleared for ChibiKaijuu data');
    } catch (e) {
      log('Error clearing storage: $e');
      rethrow;
    }
  }

  @override
  Future<int> getStorageSize() async {
    if (_prefs == null) {
      throw Exception('Storage service not initialized');
    }

    try {
      int totalSize = 0;
      final keys = await getAllKeys();
      final chibiKeys = keys.where((key) => key.startsWith(Constants.storageKeyPrefix));
      
      for (final key in chibiKeys) {
        final value = _prefs!.getString(key);
        if (value != null) {
          totalSize += value.length;
        }
      }
      
      return totalSize;
    } catch (e) {
      log('Error calculating storage size: $e');
      return 0;
    }
  }

  /// Restore data from backup
  Future<bool> restoreFromBackup(String key) async {
    if (_prefs == null) {
      throw Exception('Storage service not initialized');
    }

    try {
      final backupString = _prefs!.getString('$key$_backupSuffix');
      if (backupString != null) {
        await _prefs!.setString(key, backupString);
        log('Data restored from backup for key: $key');
        return true;
      }
      return false;
    } catch (e) {
      log('Error restoring backup for key $key: $e');
      return false;
    }
  }

  /// Get data size for a specific key
  Future<int> getKeySize(String key) async {
    if (_prefs == null) {
      throw Exception('Storage service not initialized');
    }

    final value = _prefs!.getString(key);
    return value?.length ?? 0;
  }

  /// Validate stored data integrity
  Future<bool> validateData(String key) async {
    try {
      final data = await load(key);
      return data != null;
    } catch (e) {
      return false;
    }
  }
}