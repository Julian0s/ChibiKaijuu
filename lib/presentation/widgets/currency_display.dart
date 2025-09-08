import 'package:flutter/material.dart';
import '../../domain/models/currency.dart';

/// Widget that displays currency information
class CurrencyDisplay extends StatelessWidget {
  final Currency currency;
  final bool showDetails;

  const CurrencyDisplay({
    super.key,
    required this.currency,
    this.showDetails = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: showDetails 
        ? _buildDetailedDisplay() 
        : _buildCompactDisplay(),
    );
  }

  /// Build compact currency display (coins only)
  Widget _buildCompactDisplay() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.monetization_on,
          color: Colors.amber,
          size: 20,
        ),
        const SizedBox(width: 6),
        Text(
          _formatCurrency(currency.coins),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  /// Build detailed currency display (coins + gems + other currencies)
  Widget _buildDetailedDisplay() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Coins
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.monetization_on,
              color: Colors.amber,
              size: 18,
            ),
            const SizedBox(width: 4),
            Text(
              _formatCurrency(currency.coins),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        
        // Gems (if any)
        if (currency.gems > 0) ...[
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.diamond,
                color: Colors.cyan,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                _formatCurrency(currency.gems),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
        
        // Premium currency (if any)
        if (currency.gems > 0) ...[
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.star,
                color: Colors.purple,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                _formatCurrency(currency.gems),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  /// Format currency number with appropriate suffixes
  String _formatCurrency(int amount) {
    if (amount >= 1000000000) {
      return '${(amount / 1000000000).toStringAsFixed(1)}B';
    } else if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      return amount.toString();
    }
  }
}

/// Animated currency change indicator
class CurrencyChangeIndicator extends StatefulWidget {
  final int changeAmount;
  final Color color;
  final IconData icon;
  final String? prefix;

  const CurrencyChangeIndicator({
    super.key,
    required this.changeAmount,
    this.color = Colors.green,
    this.icon = Icons.monetization_on,
    this.prefix,
  });

  @override
  State<CurrencyChangeIndicator> createState() => _CurrencyChangeIndicatorState();
}

class _CurrencyChangeIndicatorState extends State<CurrencyChangeIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
    ));
    
    _slideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, -1),
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));
    
    _controller.forward().then((_) {
      if (mounted) {
        // Remove widget after animation
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller.isCompleted) {
      return const SizedBox.shrink();
    }
    
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return SlideTransition(
          position: _slideAnimation,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: widget.color.withOpacity(0.8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    widget.icon,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${widget.changeAmount >= 0 ? '+' : ''}${widget.changeAmount}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (widget.prefix != null) ...[
                    const SizedBox(width: 2),
                    Text(
                      widget.prefix!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Currency counter with animated counting
class AnimatedCurrencyCounter extends StatefulWidget {
  final int targetAmount;
  final Duration duration;
  final Color color;
  final IconData icon;
  final TextStyle? textStyle;

  const AnimatedCurrencyCounter({
    super.key,
    required this.targetAmount,
    this.duration = const Duration(milliseconds: 1000),
    this.color = Colors.amber,
    this.icon = Icons.monetization_on,
    this.textStyle,
  });

  @override
  State<AnimatedCurrencyCounter> createState() => _AnimatedCurrencyCounterState();
}

class _AnimatedCurrencyCounterState extends State<AnimatedCurrencyCounter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<int> _countAnimation;
  int _previousAmount = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    
    _updateAnimation(widget.targetAmount);
    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedCurrencyCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetAmount != widget.targetAmount) {
      _previousAmount = oldWidget.targetAmount;
      _updateAnimation(widget.targetAmount);
      _controller.reset();
      _controller.forward();
    }
  }

  void _updateAnimation(int target) {
    _countAnimation = IntTween(
      begin: _previousAmount,
      end: target,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _countAnimation,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              widget.icon,
              color: widget.color,
              size: 20,
            ),
            const SizedBox(width: 6),
            Text(
              _formatCurrency(_countAnimation.value),
              style: widget.textStyle ?? TextStyle(
                color: widget.color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        );
      },
    );
  }

  String _formatCurrency(int amount) {
    if (amount >= 1000000000) {
      return '${(amount / 1000000000).toStringAsFixed(1)}B';
    } else if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      return amount.toString();
    }
  }
}