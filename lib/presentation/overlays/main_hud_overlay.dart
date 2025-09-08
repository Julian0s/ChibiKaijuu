import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../app/blocs/kaijuu_bloc.dart';
import '../../app/blocs/kaijuu_state.dart';
import '../../app/blocs/kaijuu_event.dart';
import '../../config/game_config.dart';
import '../../domain/models/kaijuu.dart';
import '../widgets/attribute_bar.dart';
import '../widgets/action_button.dart';
import '../widgets/currency_display.dart';

/// Main HUD overlay that displays during gameplay
class MainHudOverlay extends StatelessWidget {
  const MainHudOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<KaijuuBloc, KaijuuState>(
      builder: (context, state) {
        if (state is! KaijuuLoaded) {
          return const SizedBox.shrink();
        }

        return Stack(
          children: [
            // Top bar with currency and settings
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              left: 16,
              right: 16,
              child: _buildTopBar(context, state),
            ),
            
            // Attribute bars on the left
            Positioned(
              top: MediaQuery.of(context).padding.top + 80,
              left: 16,
              child: _buildAttributeBars(state.kaijuu!),
            ),
            
            // Action buttons at the bottom
            Positioned(
              bottom: MediaQuery.of(context).padding.bottom + 20,
              left: 16,
              right: 16,
              child: _buildActionButtons(context),
            ),
            
            // Kaijuu info display
            Positioned(
              top: MediaQuery.of(context).padding.top + 80,
              right: 16,
              child: _buildKaijuuInfo(state.kaijuu!),
            ),
            
            // Status indicators
            if (state.kaijuu!.isSleeping)
              const Positioned(
                top: 200,
                left: 0,
                right: 0,
                child: Center(
                  child: _SleepIndicator(),
                ),
              ),
          ],
        );
      },
    );
  }

  /// Build top bar with currency and settings
  Widget _buildTopBar(BuildContext context, KaijuuLoaded state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Currency display
        CurrencyDisplay(currency: state.currency),
        
        // Settings and menu buttons
        Row(
          children: [
            IconButton(
              onPressed: () => _openInventory(context),
              icon: const Icon(Icons.backpack, color: Colors.white),
              style: IconButton.styleFrom(
                backgroundColor: Colors.black.withOpacity(0.5),
                shape: const CircleBorder(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () => _openGacha(context),
              icon: const Icon(Icons.casino, color: Colors.white),
              style: IconButton.styleFrom(
                backgroundColor: Colors.black.withOpacity(0.5),
                shape: const CircleBorder(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () => _openSettings(context),
              icon: const Icon(Icons.settings, color: Colors.white),
              style: IconButton.styleFrom(
                backgroundColor: Colors.black.withOpacity(0.5),
                shape: const CircleBorder(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Build attribute bars
  Widget _buildAttributeBars(Kaijuu kaijuu) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AttributeBar(
          label: 'Hunger',
          value: kaijuu.attributes.hunger,
          maxValue: 100,
          color: Colors.orange,
          icon: Icons.restaurant,
        ),
        const SizedBox(height: 8),
        AttributeBar(
          label: 'Fun',
          value: kaijuu.attributes.fun,
          maxValue: 100,
          color: Colors.pink,
          icon: Icons.toys,
        ),
        const SizedBox(height: 8),
        AttributeBar(
          label: 'Hygiene',
          value: kaijuu.attributes.hygiene,
          maxValue: 100,
          color: Colors.lightBlue,
          icon: Icons.bathtub,
        ),
        const SizedBox(height: 8),
        AttributeBar(
          label: 'Energy',
          value: kaijuu.attributes.energy,
          maxValue: 100,
          color: Colors.green,
          icon: Icons.battery_charging_full,
        ),
        const SizedBox(height: 16),
        // Mood indicator
        _buildMoodIndicator(kaijuu.attributes.mood),
      ],
    );
  }

  /// Build mood indicator
  Widget _buildMoodIndicator(double mood) {
    Color moodColor = Colors.green;
    IconData moodIcon = Icons.sentiment_very_satisfied;
    String moodText = 'Happy';

    if (mood <= 20) {
      moodColor = Colors.red;
      moodIcon = Icons.sentiment_very_dissatisfied;
      moodText = 'Very Sad';
    } else if (mood <= 40) {
      moodColor = Colors.orange;
      moodIcon = Icons.sentiment_dissatisfied;
      moodText = 'Sad';
    } else if (mood <= 60) {
      moodColor = Colors.yellow;
      moodIcon = Icons.sentiment_neutral;
      moodText = 'Okay';
    } else if (mood <= 80) {
      moodColor = Colors.lightGreen;
      moodIcon = Icons.sentiment_satisfied;
      moodText = 'Good';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: moodColor.withOpacity(0.2),
        border: Border.all(color: moodColor),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(moodIcon, color: moodColor, size: 16),
          const SizedBox(width: 4),
          Text(
            moodText,
            style: TextStyle(
              color: moodColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  /// Build action buttons
  Widget _buildActionButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ActionButton(
          icon: Icons.restaurant,
          label: 'Feed',
          color: Colors.orange,
          onPressed: () => _feedKaijuu(context),
        ),
        ActionButton(
          icon: Icons.toys,
          label: 'Play',
          color: Colors.pink,
          onPressed: () => _playWithKaijuu(context),
        ),
        ActionButton(
          icon: Icons.bathtub,
          label: 'Bath',
          color: Colors.lightBlue,
          onPressed: () => _bathKaijuu(context),
        ),
        ActionButton(
          icon: Icons.hotel,
          label: 'Sleep',
          color: Colors.indigo,
          onPressed: () => _toggleSleep(context),
        ),
      ],
    );
  }

  /// Build Kaijuu info display
  Widget _buildKaijuuInfo(Kaijuu kaijuu) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            kaijuu.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Level ${kaijuu.level}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _getStageDisplayName(kaijuu.stage),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          // XP Progress bar
          _buildXpBar(kaijuu),
        ],
      ),
    );
  }

  /// Build XP progress bar
  Widget _buildXpBar(Kaijuu kaijuu) {
    final progress = kaijuu.xpToNext > 0 ? kaijuu.xp / kaijuu.xpToNext : 1.0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'XP: ${kaijuu.xp}/${kaijuu.xpToNext}',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 2),
        Container(
          height: 6,
          width: 100,
          decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.3),
            borderRadius: BorderRadius.circular(3),
          ),
          child: FractionallySizedBox(
            widthFactor: progress.clamp(0.0, 1.0),
            alignment: Alignment.centerLeft,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Get display name for evolution stage
  String _getStageDisplayName(EvolutionStage stage) {
    switch (stage) {
      case EvolutionStage.baby:
        return 'Baby';
      case EvolutionStage.juvenile:
        return 'Juvenile';
      case EvolutionStage.adult:
        return 'Adult';
      case EvolutionStage.rare:
        return 'Rare';
      case EvolutionStage.legendary:
        return 'Legendary';
    }
  }

  // Action handlers
  void _feedKaijuu(BuildContext context) {
    context.read<KaijuuBloc>().add(const FeedKaijuuEvent());
  }

  void _playWithKaijuu(BuildContext context) {
    context.read<KaijuuBloc>().add(const PlayWithKaijuuEvent());
  }

  void _bathKaijuu(BuildContext context) {
    context.read<KaijuuBloc>().add(const BathKaijuuEvent());
  }

  void _toggleSleep(BuildContext context) {
    final state = context.read<KaijuuBloc>().state;
    if (state is KaijuuLoaded && state.kaijuu != null) {
      if (state.kaijuu!.isSleeping) {
        context.read<KaijuuBloc>().add(const WakeUpKaijuuEvent());
      } else {
        context.read<KaijuuBloc>().add(const PutKaijuuToSleepEvent());
      }
    }
  }

  void _openInventory(BuildContext context) {
    // TODO: Implement inventory overlay
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Inventory coming soon!')),
    );
  }

  void _openGacha(BuildContext context) {
    // TODO: Implement gacha overlay
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Gacha coming soon!')),
    );
  }

  void _openSettings(BuildContext context) {
    // TODO: Implement settings overlay
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings coming soon!')),
    );
  }
}

/// Sleep indicator widget
class _SleepIndicator extends StatelessWidget {
  const _SleepIndicator();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.indigo.withOpacity(0.8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bedtime, color: Colors.white, size: 16),
          SizedBox(width: 8),
          Text(
            'Sleeping... Zzz',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}