/// Abstract interface for data persistence
abstract class StorageService {
  /// Initialize the storage service
  Future<void> initialize();

  /// Save data with key
  Future<void> save(String key, Map<String, dynamic> data);

  /// Load data by key
  Future<Map<String, dynamic>?> load(String key);

  /// Delete data by key
  Future<void> delete(String key);

  /// Check if key exists
  Future<bool> exists(String key);

  /// Get all keys
  Future<List<String>> getAllKeys();

  /// Clear all data
  Future<void> clear();

  /// Get storage size in bytes (if applicable)
  Future<int> getStorageSize();
}