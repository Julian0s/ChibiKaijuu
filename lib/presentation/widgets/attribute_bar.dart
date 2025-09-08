import 'package:flutter/material.dart';

/// Widget that displays an attribute bar with label, icon, and progress
class AttributeBar extends StatelessWidget {
  final String label;
  final double value;
  final double maxValue;
  final Color color;
  final IconData icon;
  final bool showValue;

  const AttributeBar({
    super.key,
    required this.label,
    required this.value,
    required this.maxValue,
    required this.color,
    required this.icon,
    this.showValue = true,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (value / maxValue).clamp(0.0, 1.0);
    final isLow = progress < 0.3;
    final isCritical = progress < 0.15;
    
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(8),
        border: isCritical 
          ? Border.all(color: Colors.red, width: 2)
          : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon with warning color if low
          Icon(
            icon,
            color: isCritical 
              ? Colors.red 
              : isLow 
                ? Colors.orange 
                : color,
            size: 20,
          ),
          const SizedBox(width: 8),
          
          // Progress bar and label
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Label with value
              Row(
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (showValue) ...[
                    const SizedBox(width: 4),
                    Text(
                      '${value.toInt()}/${maxValue.toInt()}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              
              // Progress bar
              Container(
                width: 120,
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Stack(
                  children: [
                    // Background
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    
                    // Progress fill
                    FractionallySizedBox(
                      widthFactor: progress,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        decoration: BoxDecoration(
                          color: isCritical 
                            ? Colors.red 
                            : isLow 
                              ? Colors.orange 
                              : color,
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: isCritical || isLow 
                            ? [
                                BoxShadow(
                                  color: (isCritical ? Colors.red : Colors.orange).withOpacity(0.5),
                                  blurRadius: 4,
                                  spreadRadius: 1,
                                ),
                              ]
                            : null,
                        ),
                      ),
                    ),
                    
                    // Warning pulse animation for critical values
                    if (isCritical)
                      _PulseAnimation(color: Colors.red),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Pulse animation for critical attributes
class _PulseAnimation extends StatefulWidget {
  final Color color;
  
  const _PulseAnimation({required this.color});

  @override
  State<_PulseAnimation> createState() => _PulseAnimationState();
}

class _PulseAnimationState extends State<_PulseAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0.3,
      end: 0.8,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            color: widget.color.withOpacity(_animation.value),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      },
    );
  }
}