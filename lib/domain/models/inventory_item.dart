import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';
import '../../config/game_config.dart';

/// Represents an item in the player's inventory
class InventoryItem extends Equatable {
  final String id;
  final String key; // Unique identifier for the item type
  final String name;
  final String description;
  final ItemType type;
  final Rarity rarity;
  final int quantity;
  final Map<String, dynamic> effects; // Item-specific effects
  final String? iconPath;
  final bool isConsumable;
  final bool isEquippable;
  final bool isEquipped;

  const InventoryItem({
    required this.id,
    required this.key,
    required this.name,
    required this.description,
    required this.type,
    required this.rarity,
    this.quantity = 1,
    this.effects = const {},
    this.iconPath,
    this.isConsumable = false,
    this.isEquippable = false,
    this.isEquipped = false,
  });

  /// Creates an item from a template
  factory InventoryItem.create({
    required String key,
    required String name,
    required String description,
    required ItemType type,
    required Rarity rarity,
    int quantity = 1,
    Map<String, dynamic> effects = const {},
    String? iconPath,
    bool isConsumable = false,
    bool isEquippable = false,
  }) {
    return InventoryItem(
      id: const Uuid().v4(),
      key: key,
      name: name,
      description: description,
      type: type,
      rarity: rarity,
      quantity: quantity,
      effects: effects,
      iconPath: iconPath,
      isConsumable: isConsumable,
      isEquippable: isEquippable,
    );
  }

  /// Creates an item from JSON
  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'] as String,
      key: json['key'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      type: ItemType.values[json['type'] as int],
      rarity: Rarity.values[json['rarity'] as int],
      quantity: json['quantity'] as int? ?? 1,
      effects: Map<String, dynamic>.from(json['effects'] ?? {}),
      iconPath: json['iconPath'] as String?,
      isConsumable: json['isConsumable'] as bool? ?? false,
      isEquippable: json['isEquippable'] as bool? ?? false,
      isEquipped: json['isEquipped'] as bool? ?? false,
    );
  }

  /// Converts item to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'key': key,
      'name': name,
      'description': description,
      'type': type.index,
      'rarity': rarity.index,
      'quantity': quantity,
      'effects': effects,
      'iconPath': iconPath,
      'isConsumable': isConsumable,
      'isEquippable': isEquippable,
      'isEquipped': isEquipped,
    };
  }

  /// Gets the rarity color for UI display
  String get rarityColor {
    switch (rarity) {
      case Rarity.common:
        return '#B0B0B0'; // Gray
      case Rarity.uncommon:
        return '#4CAF50'; // Green
      case Rarity.rare:
        return '#2196F3'; // Blue
      case Rarity.epic:
        return '#9C27B0'; // Purple
      case Rarity.legendary:
        return '#FF9800'; // Orange
    }
  }

  /// Gets the value of this item (for selling/trading)
  int get value {
    int baseValue = 10;
    switch (rarity) {
      case Rarity.common:
        baseValue = 10;
        break;
      case Rarity.uncommon:
        baseValue = 25;
        break;
      case Rarity.rare:
        baseValue = 100;
        break;
      case Rarity.epic:
        baseValue = 500;
        break;
      case Rarity.legendary:
        baseValue = 2000;
        break;
    }
    return baseValue * quantity;
  }

  /// Adds quantity to the item
  InventoryItem addQuantity(int amount) {
    return copyWith(quantity: quantity + amount);
  }

  /// Removes quantity from the item
  InventoryItem removeQuantity(int amount) {
    return copyWith(quantity: (quantity - amount).clamp(0, 999));
  }

  /// Equips the item
  InventoryItem equip() {
    if (!isEquippable) return this;
    return copyWith(isEquipped: true);
  }

  /// Unequips the item
  InventoryItem unequip() {
    return copyWith(isEquipped: false);
  }

  /// Creates a copy with optional parameter overrides
  InventoryItem copyWith({
    String? id,
    String? key,
    String? name,
    String? description,
    ItemType? type,
    Rarity? rarity,
    int? quantity,
    Map<String, dynamic>? effects,
    String? iconPath,
    bool? isConsumable,
    bool? isEquippable,
    bool? isEquipped,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      key: key ?? this.key,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      rarity: rarity ?? this.rarity,
      quantity: quantity ?? this.quantity,
      effects: effects ?? this.effects,
      iconPath: iconPath ?? this.iconPath,
      isConsumable: isConsumable ?? this.isConsumable,
      isEquippable: isEquippable ?? this.isEquippable,
      isEquipped: isEquipped ?? this.isEquipped,
    );
  }

  @override
  List<Object?> get props => [
    id, key, name, description, type, rarity, quantity,
    effects, iconPath, isConsumable, isEquippable, isEquipped,
  ];
}

/// Predefined item templates
class ItemTemplates {
  // Food items
  static InventoryItem get basicFood => InventoryItem.create(
    key: 'food_basic',
    name: 'Basic Food',
    description: 'A simple meal for your Kaijuu',
    type: ItemType.food,
    rarity: Rarity.common,
    isConsumable: true,
    effects: {'hunger': 0.15},
  );

  static InventoryItem get deluxeFood => InventoryItem.create(
    key: 'food_deluxe',
    name: 'Deluxe Food',
    description: 'A delicious feast for your Kaijuu',
    type: ItemType.food,
    rarity: Rarity.uncommon,
    isConsumable: true,
    effects: {'hunger': 0.30, 'affection': 5},
  );

  // Toy items
  static InventoryItem get ball => InventoryItem.create(
    key: 'toy_ball',
    name: 'Bouncy Ball',
    description: 'A fun ball to play with',
    type: ItemType.toy,
    rarity: Rarity.common,
    isConsumable: true,
    effects: {'fun': 0.20},
  );

  static InventoryItem get teddyBear => InventoryItem.create(
    key: 'toy_teddy',
    name: 'Teddy Bear',
    description: 'A cuddly companion',
    type: ItemType.toy,
    rarity: Rarity.uncommon,
    isConsumable: false,
    isEquippable: true,
    effects: {'fun': 0.10, 'mood_bonus': 5},
  );

  // Fragments
  static InventoryItem get commonFragment => InventoryItem.create(
    key: 'fragment_common',
    name: 'Common Fragment',
    description: 'Used for basic evolution',
    type: ItemType.fragment,
    rarity: Rarity.common,
    isConsumable: false,
  );

  static InventoryItem get rareFragment => InventoryItem.create(
    key: 'fragment_rare',
    name: 'Rare Fragment',
    description: 'Used for advanced evolution',
    type: ItemType.fragment,
    rarity: Rarity.rare,
    isConsumable: false,
  );

  static InventoryItem get epicFragment => InventoryItem.create(
    key: 'fragment_epic',
    name: 'Epic Fragment',
    description: 'Used for special evolution',
    type: ItemType.fragment,
    rarity: Rarity.epic,
    isConsumable: false,
  );

  // Boosters
  static InventoryItem get idleBooster => InventoryItem.create(
    key: 'booster_idle',
    name: 'Idle Booster',
    description: 'Increases idle earnings by 50% for 1 hour',
    type: ItemType.booster,
    rarity: Rarity.uncommon,
    isConsumable: true,
    effects: {'idle_multiplier': 0.5, 'duration_minutes': 60},
  );

  static InventoryItem get xpBooster => InventoryItem.create(
    key: 'booster_xp',
    name: 'XP Booster',
    description: 'Doubles XP gain for 30 minutes',
    type: ItemType.booster,
    rarity: Rarity.rare,
    isConsumable: true,
    effects: {'xp_multiplier': 2.0, 'duration_minutes': 30},
  );

  // Cosmetics
  static InventoryItem get hatPumpkin => InventoryItem.create(
    key: 'hat_pumpkin',
    name: 'Pumpkin Hat',
    description: 'A festive pumpkin hat',
    type: ItemType.cosmetic,
    rarity: Rarity.uncommon,
    isEquippable: true,
  );

  static InventoryItem get bowTie => InventoryItem.create(
    key: 'cosmetic_bowtie',
    name: 'Fancy Bow Tie',
    description: 'Makes your Kaijuu look dapper',
    type: ItemType.cosmetic,
    rarity: Rarity.rare,
    isEquippable: true,
  );

  // Catalyst
  static InventoryItem get evolutionCatalyst => InventoryItem.create(
    key: 'catalyst_evolution',
    name: 'Evolution Catalyst',
    description: 'Required for rare evolution',
    type: ItemType.catalyst,
    rarity: Rarity.legendary,
    isConsumable: true,
  );

  // Get item by key
  static InventoryItem? getByKey(String key) {
    final Map<String, InventoryItem Function()> items = {
      'food_basic': () => basicFood,
      'food_deluxe': () => deluxeFood,
      'toy_ball': () => ball,
      'toy_teddy': () => teddyBear,
      'fragment_common': () => commonFragment,
      'fragment_rare': () => rareFragment,
      'fragment_epic': () => epicFragment,
      'booster_idle': () => idleBooster,
      'booster_xp': () => xpBooster,
      'hat_pumpkin': () => hatPumpkin,
      'cosmetic_bowtie': () => bowTie,
      'catalyst_evolution': () => evolutionCatalyst,
    };
    
    final getter = items[key];
    return getter?.call();
  }
}