import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flame/game.dart';
import '../config/game_config.dart';
import 'blocs/kaijuu_bloc.dart';
import '../domain/services/game_save_service.dart';
import '../domain/services/local_storage_service.dart';
import '../game/chibikaijuu_game.dart';
import '../presentation/screens/game_screen.dart';

/// Main application widget
class ChibiKaijuuApp extends StatelessWidget {
  const ChibiKaijuuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ChibiKaijuu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.purple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.purple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      themeMode: ThemeMode.system,
      home: const GameWrapper(),
    );
  }
}

/// Wrapper widget that provides BLoC and initializes the game
class GameWrapper extends StatefulWidget {
  const GameWrapper({super.key});

  @override
  State<GameWrapper> createState() => _GameWrapperState();
}

class _GameWrapperState extends State<GameWrapper> with WidgetsBindingObserver {
  late KaijuuBloc kaijuuBloc;
  late GameSaveService saveService;
  late ChibiKaijuuGame game;
  bool isInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeGame();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    kaijuuBloc.close();
    super.dispose();
  }

  /// Initialize game services and BLoC
  Future<void> _initializeGame() async {
    try {
      // Initialize services
      final storage = LocalStorageService();
      saveService = GameSaveService(storage);
      await saveService.initialize();

      // Initialize BLoC
      kaijuuBloc = KaijuuBloc(saveService);
      await kaijuuBloc.initialize();

      // Create game instance
      game = ChibiKaijuuGame();

      setState(() {
        isInitialized = true;
      });
    } catch (e) {
      debugPrint('Failed to initialize game: $e');
      // Show error dialog or fallback UI
      _showErrorDialog(e.toString());
    }
  }

  /// Show error dialog
  void _showErrorDialog(String error) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Initialization Error'),
        content: Text('Failed to initialize game: $error'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _initializeGame(); // Retry
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    if (isInitialized) {
      game.onAppLifecycleStateChanged(state);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Colors.purple),
              SizedBox(height: 16),
              Text(
                'Initializing ChibiKaijuu...',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return BlocProvider<KaijuuBloc>.value(
      value: kaijuuBloc,
      child: GameScreen(game: game),
    );
  }
}