import 'package:flutter/material.dart';

/// Loading overlay displayed while the game initializes
class LoadingOverlay extends StatefulWidget {
  const LoadingOverlay({super.key});

  @override
  State<LoadingOverlay> createState() => _LoadingOverlayState();
}

class _LoadingOverlayState extends State<LoadingOverlay> 
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rotateController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotateAnimation;

  final List<String> loadingMessages = [
    'Hatching your Kaijuu...',
    'Preparing the habitat...',
    'Loading game data...',
    'Setting up behaviors...',
    'Almost ready...',
  ];

  int currentMessageIndex = 0;
  late AnimationController _messageController;
  late Animation<double> _messageAnimation;

  @override
  void initState() {
    super.initState();

    // Pulse animation for the main loading indicator
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    // Rotation animation for accent elements
    _rotateController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _rotateAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _rotateController,
      curve: Curves.linear,
    ));

    // Message fade animation
    _messageController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _messageAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _messageController,
      curve: Curves.easeInOut,
    ));

    // Start animations
    _pulseController.repeat(reverse: true);
    _rotateController.repeat();
    _messageController.forward();

    // Cycle through loading messages
    _startMessageCycle();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotateController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _startMessageCycle() {
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        _messageController.reverse().then((_) {
          if (mounted) {
            setState(() {
              currentMessageIndex = (currentMessageIndex + 1) % loadingMessages.length;
            });
            _messageController.forward();
            _startMessageCycle();
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1A1A2E),
            Color(0xFF16213E),
            Color(0xFF0F3460),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Background stars
          ..._buildStars(),
          
          // Main content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Main loading animation
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _pulseAnimation.value,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const RadialGradient(
                            colors: [
                              Color(0xFF8A2BE2),
                              Color(0xFF4B0082),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF8A2BE2).withOpacity(0.5),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.pets,
                          color: Colors.white,
                          size: 60,
                        ),
                      ),
                    );
                  },
                ),
                
                const SizedBox(height: 40),
                
                // Game title
                const Text(
                  'ChibiKaijuu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2.0,
                  ),
                ),
                
                const SizedBox(height: 8),
                
                const Text(
                  'Virtual Pet Adventure',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    letterSpacing: 1.0,
                  ),
                ),
                
                const SizedBox(height: 60),
                
                // Loading progress
                Container(
                  width: 200,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: AnimatedBuilder(
                    animation: _rotateController,
                    builder: (context, child) {
                      return LinearProgressIndicator(
                        backgroundColor: Colors.transparent,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color.lerp(
                            const Color(0xFF8A2BE2),
                            const Color(0xFF00BFFF),
                            _rotateAnimation.value,
                          )!,
                        ),
                      );
                    },
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Loading message
                AnimatedBuilder(
                  animation: _messageAnimation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _messageAnimation.value,
                      child: Text(
                        loadingMessages[currentMessageIndex],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          
          // Rotating accent elements
          ..._buildAccentElements(),
        ],
      ),
    );
  }

  /// Build background stars
  List<Widget> _buildStars() {
    return List.generate(20, (index) {
      final random = index * 123.456; // Pseudo-random based on index
      final x = (random * 1000) % MediaQuery.of(context).size.width;
      final y = (random * 789) % MediaQuery.of(context).size.height;
      final size = 2.0 + (random * 3) % 4;
      final opacity = 0.3 + (random * 0.7) % 0.7;
      
      return Positioned(
        left: x,
        top: y,
        child: AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            return Opacity(
              opacity: opacity * _pulseAnimation.value,
              child: Container(
                width: size,
                height: size,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            );
          },
        ),
      );
    });
  }

  /// Build rotating accent elements
  List<Widget> _buildAccentElements() {
    return [
      // Top-left accent
      Positioned(
        top: 80,
        left: 40,
        child: AnimatedBuilder(
          animation: _rotateController,
          builder: (context, child) {
            return Transform.rotate(
              angle: _rotateAnimation.value * 2 * 3.14159,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: const Color(0xFF8A2BE2).withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
              ),
            );
          },
        ),
      ),
      
      // Top-right accent
      Positioned(
        top: 120,
        right: 60,
        child: AnimatedBuilder(
          animation: _rotateController,
          builder: (context, child) {
            return Transform.rotate(
              angle: -_rotateAnimation.value * 2 * 3.14159,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: const Color(0xFF00BFFF).withOpacity(0.4),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            );
          },
        ),
      ),
      
      // Bottom-left accent
      Positioned(
        bottom: 100,
        left: 80,
        child: AnimatedBuilder(
          animation: _rotateController,
          builder: (context, child) {
            return Transform.rotate(
              angle: _rotateAnimation.value * 1.5 * 3.14159,
              child: Container(
                width: 25,
                height: 25,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B6B).withOpacity(0.3),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            );
          },
        ),
      ),
    ];
  }
}