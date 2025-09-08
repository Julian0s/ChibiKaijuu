import 'package:flutter_test/flutter_test.dart';
import 'package:chibikaijuu/domain/models/attributes.dart';
import 'package:chibikaijuu/config/game_config.dart';

void main() {
  group('Attributes', () {
    test('should create initial attributes with 70% values', () {
      final attributes = Attributes.initial();
      
      expect(attributes.hunger, 0.7);
      expect(attributes.fun, 0.7);
      expect(attributes.hygiene, 0.7);
      expect(attributes.energy, 0.7);
    });

    test('should calculate mood correctly', () {
      final attributes = Attributes(
        hunger: 1.0,
        fun: 1.0,
        hygiene: 1.0,
        energy: 1.0,
      );
      
      // All attributes at 100% should give mood of 100
      expect(attributes.mood, 100.0);
      
      final lowAttributes = Attributes(
        hunger: 0.0,
        fun: 0.0,
        hygiene: 0.0,
        energy: 0.0,
      );
      
      // All attributes at 0% should give mood of 0
      expect(lowAttributes.mood, 0.0);
    });

    test('should calculate weighted mood correctly', () {
      final attributes = Attributes(
        hunger: 1.0,  // 30% weight
        fun: 0.5,     // 30% weight
        hygiene: 0.0, // 20% weight
        energy: 0.0,  // 20% weight
      );
      
      final expectedMood = (1.0 * 0.30 + 0.5 * 0.30 + 0.0 * 0.20 + 0.0 * 0.20) * 100;
      expect(attributes.mood, expectedMood);
    });

    test('should identify high mood correctly', () {
      final highMoodAttributes = Attributes(
        hunger: 0.9,
        fun: 0.95,
        hygiene: 0.85,
        energy: 0.95,
      );
      
      expect(highMoodAttributes.isHighMood, true);
      
      final lowMoodAttributes = Attributes(
        hunger: 0.8,
        fun: 0.8,
        hygiene: 0.8,
        energy: 0.8,
      );
      
      expect(lowMoodAttributes.isHighMood, false);
    });

    test('should identify low mood correctly', () {
      final lowMoodAttributes = Attributes(
        hunger: 0.1,
        fun: 0.2,
        hygiene: 0.3,
        energy: 0.1,
      );
      
      expect(lowMoodAttributes.isLowMood, true);
      
      final normalAttributes = Attributes.initial();
      expect(normalAttributes.isLowMood, false);
    });

    test('should apply decay correctly', () {
      final attributes = Attributes.initial();
      final decayed = attributes.decay(1.0); // 1 hour
      
      // Should decrease by decay rates
      expect(decayed.hunger, lessThan(attributes.hunger));
      expect(decayed.fun, lessThan(attributes.fun));
      expect(decayed.hygiene, lessThan(attributes.hygiene));
      expect(decayed.energy, lessThan(attributes.energy));
      
      // Check specific values
      final expectedHunger = 0.7 - GameConfig.hungerDecayPerHour;
      expect(decayed.hunger, closeTo(expectedHunger, 0.001));
    });

    test('should handle sleep correctly in decay', () {
      final attributes = Attributes(
        hunger: 0.7,
        fun: 0.7,
        hygiene: 0.7,
        energy: 0.3, // Low energy
      );
      
      final sleptDecayed = attributes.decay(1.0, isSleeping: true);
      
      // Energy should increase during sleep
      expect(sleptDecayed.energy, greaterThan(attributes.energy));
      
      // Other attributes should still decay
      expect(sleptDecayed.hunger, lessThan(attributes.hunger));
      expect(sleptDecayed.fun, lessThan(attributes.fun));
      expect(sleptDecayed.hygiene, lessThan(attributes.hygiene));
    });

    test('should not go below 0 or above 1', () {
      final attributes = Attributes(
        hunger: 0.01,
        fun: 0.01,
        hygiene: 0.01,
        energy: 0.01,
      );
      
      // Decay for many hours should not go below 0
      final overDecayed = attributes.decay(100.0);
      expect(overDecayed.hunger, greaterThanOrEqualTo(0.0));
      expect(overDecayed.fun, greaterThanOrEqualTo(0.0));
      expect(overDecayed.hygiene, greaterThanOrEqualTo(0.0));
      expect(overDecayed.energy, greaterThanOrEqualTo(0.0));
    });

    test('should update individual attributes', () {
      final attributes = Attributes.initial();
      
      final newHunger = attributes.addHunger(0.2);
      expect(newHunger.hunger, closeTo(0.9, 0.001));
      expect(newHunger.fun, 0.7); // Others unchanged
      
      final newFun = attributes.addFun(-0.3);
      expect(newFun.fun, closeTo(0.4, 0.001));
      expect(newFun.hunger, 0.7); // Others unchanged
    });

    test('should provide percentage values', () {
      final attributes = Attributes(
        hunger: 0.756,
        fun: 0.234,
        hygiene: 1.0,
        energy: 0.0,
      );
      
      expect(attributes.hungerPercent, 76);
      expect(attributes.funPercent, 23);
      expect(attributes.hygienePercent, 100);
      expect(attributes.energyPercent, 0);
    });

    test('should serialize to/from JSON', () {
      final original = Attributes(
        hunger: 0.85,
        fun: 0.65,
        hygiene: 0.45,
        energy: 0.25,
      );
      
      final json = original.toJson();
      final restored = Attributes.fromJson(json);
      
      expect(restored.hunger, original.hunger);
      expect(restored.fun, original.fun);
      expect(restored.hygiene, original.hygiene);
      expect(restored.energy, original.energy);
    });

    test('should identify most needed attribute', () {
      final attributes = Attributes(
        hunger: 0.9,  // Least needed (90%)
        fun: 0.2,     // Most needed (20%)
        hygiene: 0.7,
        energy: 0.5,
      );
      
      expect(attributes.mostNeededAttribute, 'fun');
    });
  });
}