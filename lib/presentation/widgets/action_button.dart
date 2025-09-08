import 'package:flutter/material.dart';

/// Action button widget for game actions (Feed, Play, Bath, Sleep)
class ActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onPressed;
  final bool isEnabled;
  final bool isLoading;

  const ActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    this.onPressed,
    this.isEnabled = true,
    this.isLoading = false,
  });

  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.isEnabled && !widget.isLoading) {
      setState(() {
        _isPressed = true;
      });
      _animationController.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    _resetButton();
  }

  void _handleTapCancel() {
    _resetButton();
  }

  void _resetButton() {
    if (_isPressed) {
      setState(() {
        _isPressed = false;
      });
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = !widget.isEnabled || widget.isLoading;
    
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: _handleTapDown,
            onTapUp: _handleTapUp,
            onTapCancel: _handleTapCancel,
            onTap: isDisabled ? null : widget.onPressed,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: isDisabled 
                  ? Colors.grey.withOpacity(0.5)
                  : widget.color.withOpacity(_isPressed ? 0.8 : 1.0),
                borderRadius: BorderRadius.circular(16),
                boxShadow: isDisabled 
                  ? null
                  : [
                      BoxShadow(
                        color: widget.color.withOpacity(0.3),
                        blurRadius: _isPressed ? 8 : 12,
                        spreadRadius: _isPressed ? 2 : 4,
                        offset: Offset(0, _isPressed ? 2 : 4),
                      ),
                    ],
                border: _isPressed
                  ? Border.all(color: Colors.white.withOpacity(0.5), width: 2)
                  : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon or loading indicator
                  if (widget.isLoading)
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.white.withOpacity(0.8),
                        ),
                      ),
                    )
                  else
                    Icon(
                      widget.icon,
                      color: Colors.white.withOpacity(isDisabled ? 0.5 : 1.0),
                      size: 28,
                    ),
                  
                  const SizedBox(height: 4),
                  
                  // Label
                  Text(
                    widget.label,
                    style: TextStyle(
                      color: Colors.white.withOpacity(isDisabled ? 0.5 : 1.0),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Special action button with cooldown indicator
class ActionButtonWithCooldown extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onPressed;
  final bool isEnabled;
  final Duration? cooldownRemaining;
  final Duration? totalCooldown;

  const ActionButtonWithCooldown({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    this.onPressed,
    this.isEnabled = true,
    this.cooldownRemaining,
    this.totalCooldown,
  });

  @override
  Widget build(BuildContext context) {
    final hasCooldown = cooldownRemaining != null && 
                       totalCooldown != null && 
                       cooldownRemaining!.inMilliseconds > 0;
    
    double cooldownProgress = 0.0;
    if (hasCooldown && totalCooldown != null) {
      cooldownProgress = 1.0 - (cooldownRemaining!.inMilliseconds / 
                               totalCooldown!.inMilliseconds);
    }

    return Stack(
      children: [
        ActionButton(
          icon: icon,
          label: label,
          color: color,
          onPressed: hasCooldown ? null : onPressed,
          isEnabled: isEnabled && !hasCooldown,
        ),
        
        // Cooldown overlay
        if (hasCooldown)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 30,
                      height: 30,
                      child: CircularProgressIndicator(
                        value: cooldownProgress,
                        strokeWidth: 3,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${cooldownRemaining!.inSeconds}s',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Floating action button variant
class FloatingActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool mini;

  const FloatingActionButton({
    super.key,
    required this.icon,
    required this.color,
    this.onPressed,
    this.tooltip,
    this.mini = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      shape: const CircleBorder(),
      color: color,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Container(
          width: mini ? 40 : 56,
          height: mini ? 40 : 56,
          child: Icon(
            icon,
            color: Colors.white,
            size: mini ? 20 : 24,
          ),
        ),
      ),
    );
  }
}