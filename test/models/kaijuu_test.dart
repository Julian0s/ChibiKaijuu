import 'package:flutter_test/flutter_test.dart';
import 'package:chibikaijuu/domain/models/kaijuu.dart';
import 'package:chibikaijuu/domain/models/attributes.dart';
import 'package:chibikaijuu/config/game_config.dart';

void main() {
  group('Kaijuu', () {
    test('should create a new Kaijuu with default values', () {
      final kaijuu = Kaijuu.create('TestKaijuu');
      
      expect(kaijuu.name, 'TestKaijuu');
      expect(kaijuu.stage, EvolutionStage.baby);
      expect(kaijuu.state, KaijuuState.idle);
      expect(kaijuu.level, 1);
      expect(kaijuu.xp, 0);
      expect(kaijuu.affection, 0);
      expect(kaijuu.attributes.hunger, 0.7);
    });

    test('should update with time and apply decay', () {
      final kaijuu = Kaijuu.create('TestKaijuu');
      final now = DateTime.now();
      final oneHourLater = now.add(const Duration(hours: 1));
      
      final updatedKaijuu = kaijuu.copyWith(lastUpdated: now)
                                  .updateWithTime(oneHourLater);
      
      // Attributes should have decayed
      expect(updatedKaijuu.attributes.hunger, lessThan(kaijuu.attributes.hunger));
      expect(updatedKaijuu.lastUpdated, oneHourLater);
    });

    test('should add XP and level up', () {
      final kaijuu = Kaijuu.create('TestKaijuu');
      
      // Add enough XP to level up
      final leveledKaijuu = kaijuu.addXp(150);
      
      expect(leveledKaijuu.level, greaterThan(kaijuu.level));
      expect(leveledKaijuu.xp, lessThan(150)); // Some XP consumed for level up
    });

    test('should perform feed action correctly', () {
      final kaijuu = Kaijuu.create('TestKaijuu');
      final fedKaijuu = kaijuu.feed();
      
      expect(fedKaijuu.state, KaijuuState.eating);
      expect(fedKaijuu.attributes.hunger, greaterThan(kaijuu.attributes.hunger));
      expect(fedKaijuu.xp, kaijuu.xp + GameConfig.feedXpReward);
      expect(fedKaijuu.affection, kaijuu.affection + GameConfig.feedAffectionReward);
      expect(fedKaijuu.lastFeedTime, isNotNull);
    });

    test('should perform play action correctly', () {
      final kaijuu = Kaijuu.create('TestKaijuu');
      final playedKaijuu = kaijuu.play();
      
      expect(playedKaijuu.state, KaijuuState.playing);
      expect(playedKaijuu.attributes.fun, greaterThan(kaijuu.attributes.fun));
      expect(playedKaijuu.xp, kaijuu.xp + GameConfig.playXpReward);
      expect(playedKaijuu.affection, kaijuu.affection + GameConfig.playAffectionReward);
      expect(playedKaijuu.lastPlayTime, isNotNull);
    });

    test('should perform bath action correctly', () {
      final kaijuu = Kaijuu.create('TestKaijuu');
      final bathedKaijuu = kaijuu.bath();
      
      expect(bathedKaijuu.state, KaijuuState.bathing);
      expect(bathedKaijuu.attributes.hygiene, greaterThan(kaijuu.attributes.hygiene));
      expect(bathedKaijuu.xp, kaijuu.xp + GameConfig.bathXpReward);
      expect(bathedKaijuu.affection, kaijuu.affection + GameConfig.bathAffectionReward);
      expect(bathedKaijuu.lastBathTime, isNotNull);
    });

    test('should handle sleep correctly', () {
      final kaijuu = Kaijuu.create('TestKaijuu');
      final sleepingKaijuu = kaijuu.startSleep();
      
      expect(sleepingKaijuu.isSleeping, true);
      expect(sleepingKaijuu.state, KaijuuState.sleeping);
      expect(sleepingKaijuu.sleepStartTime, isNotNull);
      
      final awakeKaijuu = sleepingKaijuu.wakeUp();
      expect(awakeKaijuu.isSleeping, false);
      expect(awakeKaijuu.state, KaijuuState.idle);
      expect(awakeKaijuu.sleepStartTime, isNull);
      expect(awakeKaijuu.xp, sleepingKaijuu.xp + GameConfig.sleepXpReward);
    });

    test('should calculate mood idle bonus correctly', () {
      // High mood Kaijuu
      final highMoodKaijuu = Kaijuu.create('TestKaijuu').copyWith(
        attributes: const Attributes(
          hunger: 0.95,
          fun: 0.95,
          hygiene: 0.90,
          energy: 0.90,
        ),
      );
      
      expect(highMoodKaijuu.moodIdleBonus, GameConfig.maxMoodBonus);
      
      // Low mood Kaijuu
      final lowMoodKaijuu = Kaijuu.create('TestKaijuu').copyWith(
        attributes: const Attributes(
          hunger: 0.3,
          fun: 0.3,
          hygiene: 0.3,
          energy: 0.3,
        ),
      );
      
      expect(lowMoodKaijuu.moodIdleBonus, 0.0);
    });

    test('should calculate total idle multiplier with evolution bonus', () {
      final babyKaijuu = Kaijuu.create('TestKaijuu').copyWith(
        stage: EvolutionStage.baby,
        attributes: const Attributes(
          hunger: 0.95,
          fun: 0.95,
          hygiene: 0.95,
          energy: 0.95,
        ),
      );
      
      final juvenileKaijuu = babyKaijuu.copyWith(stage: EvolutionStage.juvenile);
      
      expect(juvenileKaijuu.totalIdleMultiplier, 
             greaterThan(babyKaijuu.totalIdleMultiplier));
    });

    test('should handle action cooldowns', () {
      final now = DateTime.now();
      final kaijuu = Kaijuu.create('TestKaijuu').copyWith(
        lastFeedTime: now.subtract(const Duration(seconds: 15)),
      );
      
      // Should not be able to feed yet (30s cooldown)
      expect(kaijuu.canFeed(), false);
      
      final cooledDownKaijuu = kaijuu.copyWith(
        lastFeedTime: now.subtract(const Duration(seconds: 35)),
      );
      
      // Should be able to feed now
      expect(cooledDownKaijuu.canFeed(), true);
    });

    test('should serialize to/from JSON correctly', () {
      final original = Kaijuu.create('TestKaijuu').copyWith(
        level: 5,
        xp: 250,
        affection: 150,
        attributes: const Attributes(
          hunger: 0.8,
          fun: 0.6,
          hygiene: 0.7,
          energy: 0.9,
        ),
      );
      
      final json = original.toJson();
      final restored = Kaijuu.fromJson(json);
      
      expect(restored.name, original.name);
      expect(restored.level, original.level);
      expect(restored.xp, original.xp);
      expect(restored.affection, original.affection);
      expect(restored.attributes.hunger, original.attributes.hunger);
      expect(restored.attributes.fun, original.attributes.fun);
      expect(restored.attributes.hygiene, original.attributes.hygiene);
      expect(restored.attributes.energy, original.attributes.energy);
    });

    test('should handle state changes based on mood', () {
      final lowMoodKaijuu = Kaijuu.create('TestKaijuu').copyWith(
        attributes: const Attributes(
          hunger: 0.1,
          fun: 0.1,
          hygiene: 0.1,
          energy: 0.1,
        ),
      );
      
      final now = DateTime.now();
      final updated = lowMoodKaijuu.copyWith(lastUpdated: now.subtract(const Duration(minutes: 1)))
                                   .updateWithTime(now);
      
      // Should be irritated due to low mood
      expect(updated.state, KaijuuState.irritated);
      
      final highMoodKaijuu = Kaijuu.create('TestKaijuu').copyWith(
        attributes: const Attributes(
          hunger: 0.9,
          fun: 0.9,
          hygiene: 0.8,
          energy: 0.8,
        ),
      );
      
      final happyUpdated = highMoodKaijuu.copyWith(lastUpdated: now.subtract(const Duration(minutes: 1)))
                                         .updateWithTime(now);
      
      // Should be happy due to high mood
      expect(happyUpdated.state, KaijuuState.happy);
    });

    test('should handle buffs and debuffs expiration', () {
      final now = DateTime.now();
      final kaijuu = Kaijuu.create('TestKaijuu').copyWith(
        activeBuffs: ['idle_boost'],
        activeDebuffs: ['idle_penalty'],
        buffExpirations: {
          'idle_boost': now.subtract(const Duration(minutes: 1)), // Expired
        },
        debuffExpirations: {
          'idle_penalty': now.add(const Duration(minutes: 30)), // Still active
        },
      );
      
      final updated = kaijuu.copyWith(lastUpdated: now.subtract(const Duration(minutes: 2)))
                           .updateWithTime(now);
      
      // Expired buff should be removed
      expect(updated.activeBuffs, isEmpty);
      // Active debuff should remain
      expect(updated.activeDebuffs, contains('idle_penalty'));
    });
  });
}