# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview
ChibiKaijuu is a modern tamagotchi + idle + gacha game built with Flutter/Flame. It features a virtual pet (Kaijuu) that requires care, generates idle coins, and can escape to the city if neglected.

## Commands

### Development
```bash
# Install dependencies
flutter pub get

# Run on different platforms
flutter run -d chrome    # Web preview
flutter run -d android   # Android device/emulator  
flutter run -d ios       # iOS (requires macOS + Xcode)
flutter run -d windows   # Windows desktop

# Run tests
flutter test

# Analyze code
flutter analyze

# Format code
dart format .
```

### Adding Flame Dependencies
The project requires Flame game engine packages. Add these to pubspec.yaml:
```yaml
dependencies:
  flame: ^1.15.0
  flame_parallax: ^0.3.0
  flame_bloc: ^1.7.0
  flame_behaviors: ^0.3.0
  flutter_bloc: ^8.1.0
  shared_preferences: ^2.2.3
```

## Architecture

### Project Structure
```
lib/
  game/
    chibikaijuu_game.dart      # Main game class extending FlameGame
    world/                      # Parallax backgrounds, scene management
  domain/
    entities/                   # Core game objects (Kaijuu, Items, Fragments)
    components/                 # Visual components (KaijuuComponent, Shadow, Platform)
    behaviors/                  # Game logic (Decays, MoodMonitor, EscapeController)
  app/
    blocs/                     # State management (KaijuuBloc, GachaBloc, CityEventBloc)
    ui/                        # Flutter overlays (HUD, Gacha UI, Inventory)
assets/
  sprites/
    kaijuu/                    # Character sprites and animations
    env/                       # Environment parallax layers
    city/                      # City escape event assets
    ui/                        # UI elements
```

### Core Systems

#### Mood System
- Mood is a weighted average of 4 attributes: Hunger (30%), Fun (30%), Hygiene (20%), Energy (20%)
- Attributes decay at 8%/hour (except Energy: -4%/h awake, +20%/h sleeping)
- Low mood (≤20 for 25s) triggers the Escape to the City event
- High mood (≥90) provides up to +20% idle bonus

#### Idle/Offline System
- Base earning: 6 coins/minute
- Formula: `idle_gain = base_per_min * (1 + bonuses) * minutes_offline`
- Offline cap: 480 minutes (8 hours)
- Bonuses from mood, upgrades, and evolution stages

#### Escape to the City Event
Critical event when Kaijuu mood drops too low:
1. Warning at mood ≤20 for 15s (Irritated state)
2. Escape triggers at mood ≤20 for 25s total
3. City scene with Confusion bar (0-100) and timer (45-60s)
4. Player actions: Calm (tap), Play (mini-game), Snack (item), Lullaby (skill)
5. Win: Confusion ≤10 or Mood ≥60 for 8s
6. Lose: Confusion =100 or timer ends with Confusion >50
7. 30-minute cooldown between escapes

#### Gacha System
- Rarities: Common 60%, Uncommon 25%, Rare 10%, Epic 4%, Legendary 1%
- Pity system: After 20 rolls without Epic/Legendary, odds increase by +0.5% Epic and +0.1% Legendary per roll
- Items include cosmetics, boosters, fragments, and mascots

## Key Parameters
All tuning constants should be centralized in a Config class:
- `base_per_min`: 6 coins/min
- `offline_cap_min`: 480 (8h)
- Decay rates: 8%/h for attributes
- Mood bonus max: +20%
- City event duration: 60s
- Confusion rate: +12/min
- Escape cooldown: 30 min

## Data Persistence
MVP uses SharedPreferences with these key fields:
- coins, affection, tickets, level, xp
- stage (baby/juvenile/adult/rare/legendary)
- hunger, fun, hygiene, energy, mood (0.0-1.0)
- idleBasePerMin, idleBonus
- sleeping (bool)
- lastSeen (timestamp)
- buffs, debuffs (arrays)
- inventory (item keys)
- pityCounter per banner
- escapeCooldownUntil

## Testing Focus Areas
- Animation state transitions (idle→eat→happy)
- Attribute decay calculations
- Evolution threshold checks
- Gacha pity counter logic
- City event timer and action effects
- Buff/debuff expiration
- Offline idle calculations

## Important Notes
- Canvas target: 360×640 logical pixels
- Export sprites at 2× resolution
- Kaijuu on-screen size: ~160×160 (export at 320×320)
- Use TexturePacker for sprite atlases with 6-8px padding
- Default Kaijuu color palette: Skin #66D27A, Belly #F2F7D8, Horn #FFD45E, Cheeks #FF9EB3