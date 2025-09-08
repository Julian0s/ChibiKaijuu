import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flame/game.dart';
import '../../game/chibikaijuu_game.dart';
import '../../app/blocs/kaijuu_bloc.dart';
import '../../app/blocs/kaijuu_state.dart';
import '../../app/blocs/kaijuu_event.dart';
import '../../config/game_config.dart';
import '../overlays/main_hud_overlay.dart';
import '../overlays/loading_overlay.dart';

/// Main game screen that contains the Flame game and overlays
class GameScreen extends StatefulWidget {
  final ChibiKaijuuGame game;

  const GameScreen({
    super.key,
    required this.game,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  @override
  void initState() {
    super.initState();
    
    // Set preferred orientations for mobile
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Hide system UI for immersive experience
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
    );
  }

  @override
  void dispose() {
    // Reset system UI when leaving
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    );
    SystemChrome.setPreferredOrientations([]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: BlocListener<KaijuuBloc, KaijuuState>(
        listener: (context, state) {
          _handleStateChanges(state);
        },
        child: GameWidget<ChibiKaijuuGame>.controlled(
          gameFactory: () => widget.game,
          overlayBuilderMap: {
            'MainHUD': (context, game) => const MainHudOverlay(),
            'LoadingOverlay': (context, game) => const LoadingOverlay(),
            'PauseOverlay': (context, game) => _buildPauseOverlay(),
            'OfflineRewardsOverlay': (context, game) => _buildOfflineRewardsOverlay(),
            'CityEventOverlay': (context, game) => _buildCityEventOverlay(),
            'EvolutionOverlay': (context, game) => _buildEvolutionOverlay(),
            'GachaOverlay': (context, game) => _buildGachaOverlay(),
            'InventoryOverlay': (context, game) => _buildInventoryOverlay(),
            'SettingsOverlay': (context, game) => _buildSettingsOverlay(),
          },
          initialActiveOverlays: const ['LoadingOverlay'],
        ),
      ),
    );
  }

  /// Handle state changes from the BLoC
  void _handleStateChanges(KaijuuState state) {
    if (state is KaijuuLoaded) {
      // Remove loading overlay and show main HUD
      widget.game.hideOverlay('LoadingOverlay');
      widget.game.showOverlay('MainHUD');
    }

    if (state is KaijuuShowingOfflineRewards) {
      widget.game.showOverlay('OfflineRewardsOverlay');
    }

    if (state is KaijuuInCityEvent) {
      widget.game.showOverlay('CityEventOverlay');
      widget.game.hideOverlay('MainHUD');
    }

    if (state is KaijuuLoaded) {
      // Check if we should show any specific overlays based on Kaijuu state
      final kaijuu = state.kaijuu;
      if (kaijuu != null) {
        // Handle evolution state
        if (kaijuu.state == KaijuuAnimationState.evolving) {
          widget.game.showOverlay('EvolutionOverlay');
        } else {
          widget.game.hideOverlay('EvolutionOverlay');
        }

        // Handle city event
        if (kaijuu.escapeEventEndTime != null) {
          widget.game.showOverlay('CityEventOverlay');
          widget.game.hideOverlay('MainHUD');
        } else {
          widget.game.hideOverlay('CityEventOverlay');
          if (!widget.game.overlays.isActive('EvolutionOverlay')) {
            widget.game.showOverlay('MainHUD');
          }
        }
      }
    }
  }

  /// Build pause overlay
  Widget _buildPauseOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.pause_circle,
              color: Colors.white,
              size: 80,
            ),
            const SizedBox(height: 24),
            const Text(
              'Game Paused',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                widget.game.resumeGame();
                widget.game.hideOverlay('PauseOverlay');
              },
              child: const Text('Resume'),
            ),
          ],
        ),
      ),
    );
  }

  /// Build offline rewards overlay
  Widget _buildOfflineRewardsOverlay() {
    return BlocBuilder<KaijuuBloc, KaijuuState>(
      builder: (context, state) {
        if (state is! KaijuuShowingOfflineRewards) {
          return const SizedBox.shrink();
        }

        return Container(
          color: Colors.black.withOpacity(0.9),
          child: Center(
            child: Card(
              margin: const EdgeInsets.all(24),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.savings,
                      color: Colors.amber,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Welcome Back!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You were away for ${_formatDuration(state.offlineTime)}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'You earned:',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.monetization_on, color: Colors.amber),
                        const SizedBox(width: 8),
                        Text(
                          '${state.offlineCoins} coins',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        context.read<KaijuuBloc>().add(const ClaimOfflineRewardsEvent());
                        widget.game.hideOverlay('OfflineRewardsOverlay');
                      },
                      child: const Text('Collect Rewards'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Build city event overlay (placeholder)
  Widget _buildCityEventOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.9),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.location_city,
              color: Colors.orange,
              size: 80,
            ),
            SizedBox(height: 24),
            Text(
              'Escape to the City!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            Text(
              'City event implementation coming soon...',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build evolution overlay (placeholder)
  Widget _buildEvolutionOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.9),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.auto_awesome,
              color: Colors.amber,
              size: 80,
            ),
            SizedBox(height: 24),
            Text(
              'Evolution in Progress!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            CircularProgressIndicator(
              color: Colors.amber,
            ),
          ],
        ),
      ),
    );
  }

  /// Build gacha overlay (placeholder)
  Widget _buildGachaOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.9),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.casino,
              color: Colors.purple,
              size: 80,
            ),
            const SizedBox(height: 24),
            const Text(
              'Gacha Machine',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Gacha system coming soon...',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                widget.game.hideOverlay('GachaOverlay');
              },
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  /// Build inventory overlay (placeholder)
  Widget _buildInventoryOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.9),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.backpack,
              color: Colors.brown,
              size: 80,
            ),
            const SizedBox(height: 24),
            const Text(
              'Inventory',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Inventory system coming soon...',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                widget.game.hideOverlay('InventoryOverlay');
              },
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  /// Build settings overlay (placeholder)
  Widget _buildSettingsOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.9),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.settings,
              color: Colors.grey,
              size: 80,
            ),
            const SizedBox(height: 24),
            const Text(
              'Settings',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Settings coming soon...',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                widget.game.hideOverlay('SettingsOverlay');
              },
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  /// Format duration for display
  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else if (minutes > 0) {
      return '${minutes}m';
    } else {
      return '${duration.inSeconds}s';
    }
  }
}