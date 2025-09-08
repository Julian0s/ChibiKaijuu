import 'package:flutter_test/flutter_test.dart';
import 'package:chibikaijuu/domain/models/currency.dart';
import 'package:chibikaijuu/config/game_config.dart';
import 'package:chibikaijuu/config/constants.dart';

void main() {
  group('Currency', () {
    test('should create initial currency with default values', () {
      final currency = Currency.initial();
      
      expect(currency.coins, Constants.defaultStartingCoins);
      expect(currency.affection, Constants.defaultStartingAffection);
      expect(currency.tickets, 0);
      expect(currency.gems, 0);
    });

    test('should add and spend coins correctly', () {
      final currency = Currency.initial();
      
      // Add coins
      final withCoins = currency.addCoins(500);
      expect(withCoins.coins, currency.coins + 500);
      
      // Spend coins
      final afterSpending = withCoins.spendCoins(200);
      expect(afterSpending.coins, withCoins.coins - 200);
      
      // Can't spend more than available
      final cantSpend = afterSpending.spendCoins(1000);
      expect(cantSpend.coins, afterSpending.coins); // Unchanged
    });

    test('should add and spend affection correctly', () {
      final currency = Currency.initial().addAffection(100);
      
      final afterSpending = currency.spendAffection(50);
      expect(afterSpending.affection, 50);
      
      // Can't spend more than available
      final cantSpend = afterSpending.spendAffection(100);
      expect(cantSpend.affection, afterSpending.affection); // Unchanged
    });

    test('should calculate idle coins correctly', () {
      final currency = Currency.initial();
      
      // 60 minutes with 1.5x multiplier
      final idleCoins = currency.calculateIdleCoins(60.0, 1.5);
      final expected = GameConfig.baseCoinsPerMin * 60 * 1.5;
      
      expect(idleCoins, expected.round());
    });

    test('should cap offline gains correctly', () {
      final currency = Currency.initial();
      
      // More than cap minutes
      final idleCoins = currency.calculateIdleCoins(1000.0, 1.0);
      final maxExpected = GameConfig.baseCoinsPerMin * GameConfig.offlineCapMinutes;
      
      expect(idleCoins, maxExpected);
    });

    test('should apply escape penalty correctly', () {
      final currency = Currency(coins: 1000);
      final penalized = currency.applyEscapePenalty();
      
      final expectedPenalty = (1000 * GameConfig.loseCoinsPenaltyPercent).round();
      expect(penalized.coins, 1000 - expectedPenalty);
    });

    test('should not exceed maximum penalty', () {
      final richCurrency = Currency(coins: 10000);
      final penalized = richCurrency.applyEscapePenalty();
      
      // Should not lose more than max penalty
      final maxPenalty = GameConfig.loseCoinsPenaltyMax;
      expect(richCurrency.coins - penalized.coins, lessThanOrEqualTo(maxPenalty));
    });

    test('should check affordability correctly', () {
      final currency = Currency(
        coins: 100,
        affection: 50,
        tickets: 5,
        gems: 2,
      );
      
      // Can afford
      expect(currency.canAffordItem(50, 25, 2, 1), true);
      
      // Can't afford (not enough coins)
      expect(currency.canAffordItem(150, 25, 2, 1), false);
      
      // Can't afford (not enough affection)
      expect(currency.canAffordItem(50, 75, 2, 1), false);
      
      // Can't afford (not enough tickets)
      expect(currency.canAffordItem(50, 25, 10, 1), false);
      
      // Can't afford (not enough gems)
      expect(currency.canAffordItem(50, 25, 2, 5), false);
    });

    test('should format display strings correctly', () {
      final smallCurrency = Currency(coins: 500, affection: 75);
      expect(smallCurrency.coinsDisplay, '500');
      expect(smallCurrency.affectionDisplay, '75');
      
      final mediumCurrency = Currency(coins: 2500, affection: 1500);
      expect(mediumCurrency.coinsDisplay, '2.5K');
      expect(mediumCurrency.affectionDisplay, '1.5K');
      
      final largeCurrency = Currency(coins: 2500000, affection: 50000);
      expect(largeCurrency.coinsDisplay, '2.5M');
      expect(largeCurrency.affectionDisplay, '50.0K');
    });

    test('should enforce coin maximum', () {
      final currency = Currency.initial();
      final maxedCurrency = currency.addCoins(Constants.maxCoins + 1000);
      
      expect(maxedCurrency.coins, Constants.maxCoins);
    });

    test('should serialize to/from JSON correctly', () {
      final original = Currency(
        coins: 1500,
        affection: 350,
        tickets: 12,
        gems: 8,
      );
      
      final json = original.toJson();
      final restored = Currency.fromJson(json);
      
      expect(restored.coins, original.coins);
      expect(restored.affection, original.affection);
      expect(restored.tickets, original.tickets);
      expect(restored.gems, original.gems);
    });

    test('should handle negative values gracefully', () {
      final currency = Currency(coins: 100);
      
      // Adding negative should still work
      final reduced = currency.addCoins(-50);
      expect(reduced.coins, 50);
      
      // But not go below 0
      final floored = reduced.addCoins(-100);
      expect(floored.coins, 0);
    });
  });

  group('Transaction', () {
    test('should create and serialize transaction correctly', () {
      final now = DateTime.now();
      final transaction = Transaction(
        id: 'test_transaction',
        type: TransactionType.earn,
        currencyType: CurrencyType.coins,
        amount: 100,
        description: 'Test earning',
        timestamp: now,
        metadata: {'source': 'idle'},
      );
      
      final json = transaction.toJson();
      final restored = Transaction.fromJson(json);
      
      expect(restored.id, transaction.id);
      expect(restored.type, transaction.type);
      expect(restored.currencyType, transaction.currencyType);
      expect(restored.amount, transaction.amount);
      expect(restored.description, transaction.description);
      expect(restored.timestamp, transaction.timestamp);
      expect(restored.metadata, transaction.metadata);
    });
  });
}