import 'package:equatable/equatable.dart';
import '../../config/game_config.dart';
import '../../config/constants.dart';

/// Represents the player's currencies
class Currency extends Equatable {
  final int coins;
  final int affection;
  final int tickets;
  final int gems; // Premium currency for future

  const Currency({
    this.coins = 0,
    this.affection = 0,
    this.tickets = 0,
    this.gems = 0,
  });

  /// Creates default currency with starting values
  factory Currency.initial() {
    return const Currency(
      coins: Constants.defaultStartingCoins,
      affection: Constants.defaultStartingAffection,
      tickets: 0,
      gems: 0,
    );
  }

  /// Creates currency from JSON
  factory Currency.fromJson(Map<String, dynamic> json) {
    return Currency(
      coins: json['coins'] as int? ?? 0,
      affection: json['affection'] as int? ?? 0,
      tickets: json['tickets'] as int? ?? 0,
      gems: json['gems'] as int? ?? 0,
    );
  }

  /// Converts currency to JSON
  Map<String, dynamic> toJson() {
    return {
      'coins': coins,
      'affection': affection,
      'tickets': tickets,
      'gems': gems,
    };
  }

  /// Adds coins with validation
  Currency addCoins(int amount) {
    return copyWith(coins: (coins + amount).clamp(0, Constants.maxCoins));
  }

  /// Spends coins if sufficient balance
  Currency spendCoins(int amount) {
    if (coins < amount) return this;
    return copyWith(coins: coins - amount);
  }

  /// Adds affection points
  Currency addAffection(int amount) {
    return copyWith(affection: affection + amount);
  }

  /// Spends affection points if sufficient balance
  Currency spendAffection(int amount) {
    if (affection < amount) return this;
    return copyWith(affection: affection - amount);
  }

  /// Adds tickets
  Currency addTickets(int amount) {
    return copyWith(tickets: tickets + amount);
  }

  /// Spends tickets if sufficient balance
  Currency spendTickets(int amount) {
    if (tickets < amount) return this;
    return copyWith(tickets: tickets - amount);
  }

  /// Adds gems (premium currency)
  Currency addGems(int amount) {
    return copyWith(gems: gems + amount);
  }

  /// Spends gems if sufficient balance
  Currency spendGems(int amount) {
    if (gems < amount) return this;
    return copyWith(gems: gems - amount);
  }

  /// Calculates idle coins earned over time
  int calculateIdleCoins(double minutes, double idleMultiplier) {
    final cappedMinutes = minutes.clamp(0.0, GameConfig.offlineCapMinutes.toDouble());
    final baseCoins = GameConfig.baseCoinsPerMin * cappedMinutes;
    return (baseCoins * idleMultiplier).round();
  }

  /// Applies escape event penalty (lose % of coins)
  Currency applyEscapePenalty() {
    final penalty = (coins * GameConfig.loseCoinsPenaltyPercent)
        .clamp(0, GameConfig.loseCoinsPenaltyMax.toDouble())
        .round();
    return copyWith(coins: coins - penalty);
  }

  /// Can afford gacha roll
  bool canAffordGacha(int cost) {
    return coins >= cost;
  }

  /// Can afford upgrade
  bool canAffordUpgrade(int cost) {
    return coins >= cost;
  }

  /// Can afford item purchase
  bool canAffordItem(int coinCost, int affectionCost, int ticketCost, int gemCost) {
    return coins >= coinCost &&
           affection >= affectionCost &&
           tickets >= ticketCost &&
           gems >= gemCost;
  }

  /// Gets display string for coins (with K/M formatting)
  String get coinsDisplay {
    if (coins >= 1000000) {
      return '${(coins / 1000000).toStringAsFixed(1)}M';
    } else if (coins >= 1000) {
      return '${(coins / 1000).toStringAsFixed(1)}K';
    }
    return coins.toString();
  }

  /// Gets display string for affection
  String get affectionDisplay {
    if (affection >= 1000) {
      return '${(affection / 1000).toStringAsFixed(1)}K';
    }
    return affection.toString();
  }

  /// Creates a copy with optional parameter overrides
  Currency copyWith({
    int? coins,
    int? affection,
    int? tickets,
    int? gems,
  }) {
    return Currency(
      coins: coins ?? this.coins,
      affection: affection ?? this.affection,
      tickets: tickets ?? this.tickets,
      gems: gems ?? this.gems,
    );
  }

  @override
  List<Object?> get props => [coins, affection, tickets, gems];

  @override
  String toString() {
    return 'Currency(coins: $coins, affection: $affection, tickets: $tickets, gems: $gems)';
  }
}

/// Transaction record for purchases/rewards
class Transaction extends Equatable {
  final String id;
  final TransactionType type;
  final CurrencyType currencyType;
  final int amount;
  final String description;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  const Transaction({
    required this.id,
    required this.type,
    required this.currencyType,
    required this.amount,
    required this.description,
    required this.timestamp,
    this.metadata,
  });

  /// Creates a transaction from JSON
  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      type: TransactionType.values[json['type'] as int],
      currencyType: CurrencyType.values[json['currencyType'] as int],
      amount: json['amount'] as int,
      description: json['description'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  /// Converts transaction to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.index,
      'currencyType': currencyType.index,
      'amount': amount,
      'description': description,
      'timestamp': timestamp.toIso8601String(),
      'metadata': metadata,
    };
  }

  @override
  List<Object?> get props => [id, type, currencyType, amount, description, timestamp, metadata];
}

enum TransactionType {
  earn,
  spend,
  reward,
  penalty,
  purchase,
  sale,
}