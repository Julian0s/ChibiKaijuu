import 'package:equatable/equatable.dart';
import '../../domain/models/kaijuu.dart';
import '../../domain/models/currency.dart';
import '../../domain/models/inventory_item.dart';

/// Base class for all Kaijuu states
abstract class KaijuuState extends Equatable {
  final Kaijuu? kaijuu;
  final Currency currency;
  final List<InventoryItem> inventory;
  final Map<String, int> gachaPity;
  final bool isLoading;
  final String? error;
  final Map<String, dynamic>? metadata;

  const KaijuuState({
    this.kaijuu,
    required this.currency,
    required this.inventory,
    this.gachaPity = const {},
    this.isLoading = false,
    this.error,
    this.metadata,
  });

  @override
  List<Object?> get props => [
    kaijuu,
    currency,
    inventory,
    gachaPity,
    isLoading,
    error,
    metadata,
  ];

  /// Create a copy of this state with optional overrides
  KaijuuState copyWith({
    Kaijuu? kaijuu,
    Currency? currency,
    List<InventoryItem>? inventory,
    Map<String, int>? gachaPity,
    bool? isLoading,
    String? error,
    Map<String, dynamic>? metadata,
  });
}

/// Initial state when the bloc is first created
class KaijuuInitial extends KaijuuState {
  const KaijuuInitial()
      : super(
          currency: const Currency(),
          inventory: const [],
          isLoading: true,
        );

  @override
  KaijuuState copyWith({
    Kaijuu? kaijuu,
    Currency? currency,
    List<InventoryItem>? inventory,
    Map<String, int>? gachaPity,
    bool? isLoading,
    String? error,
    Map<String, dynamic>? metadata,
  }) {
    return KaijuuLoaded(
      kaijuu: kaijuu ?? this.kaijuu,
      currency: currency ?? this.currency,
      inventory: inventory ?? this.inventory,
      gachaPity: gachaPity ?? this.gachaPity,
      isLoading: isLoading ?? false,
      error: error,
      metadata: metadata ?? this.metadata,
    );
  }
}

/// State when Kaijuu data is successfully loaded and available
class KaijuuLoaded extends KaijuuState {
  const KaijuuLoaded({
    required super.kaijuu,
    required super.currency,
    required super.inventory,
    super.gachaPity = const {},
    super.isLoading = false,
    super.error,
    super.metadata,
  });

  @override
  KaijuuState copyWith({
    Kaijuu? kaijuu,
    Currency? currency,
    List<InventoryItem>? inventory,
    Map<String, int>? gachaPity,
    bool? isLoading,
    String? error,
    Map<String, dynamic>? metadata,
  }) {
    return KaijuuLoaded(
      kaijuu: kaijuu ?? this.kaijuu,
      currency: currency ?? this.currency,
      inventory: inventory ?? this.inventory,
      gachaPity: gachaPity ?? this.gachaPity,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      metadata: metadata ?? this.metadata,
    );
  }
}

/// State when there's an error loading or managing Kaijuu data
class KaijuuError extends KaijuuState {
  const KaijuuError(String error)
      : super(
          currency: const Currency(),
          inventory: const [],
          error: error,
        );

  @override
  KaijuuState copyWith({
    Kaijuu? kaijuu,
    Currency? currency,
    List<InventoryItem>? inventory,
    Map<String, int>? gachaPity,
    bool? isLoading,
    String? error,
    Map<String, dynamic>? metadata,
  }) {
    return KaijuuError(error ?? this.error ?? 'Unknown error');
  }
}

/// State during save operation
class KaijuuSaving extends KaijuuState {
  const KaijuuSaving({
    required super.kaijuu,
    required super.currency,
    required super.inventory,
    super.gachaPity = const {},
    super.metadata,
  }) : super(isLoading: true);

  @override
  KaijuuState copyWith({
    Kaijuu? kaijuu,
    Currency? currency,
    List<InventoryItem>? inventory,
    Map<String, int>? gachaPity,
    bool? isLoading,
    String? error,
    Map<String, dynamic>? metadata,
  }) {
    return KaijuuLoaded(
      kaijuu: kaijuu ?? this.kaijuu,
      currency: currency ?? this.currency,
      inventory: inventory ?? this.inventory,
      gachaPity: gachaPity ?? this.gachaPity,
      isLoading: isLoading ?? false,
      error: error,
      metadata: metadata ?? this.metadata,
    );
  }
}

/// State during evolution process
class KaijuuEvolving extends KaijuuState {
  const KaijuuEvolving({
    required super.kaijuu,
    required super.currency,
    required super.inventory,
    super.gachaPity = const {},
    super.metadata,
  }) : super(isLoading: true);

  @override
  KaijuuState copyWith({
    Kaijuu? kaijuu,
    Currency? currency,
    List<InventoryItem>? inventory,
    Map<String, int>? gachaPity,
    bool? isLoading,
    String? error,
    Map<String, dynamic>? metadata,
  }) {
    return KaijuuLoaded(
      kaijuu: kaijuu ?? this.kaijuu,
      currency: currency ?? this.currency,
      inventory: inventory ?? this.inventory,
      gachaPity: gachaPity ?? this.gachaPity,
      isLoading: isLoading ?? false,
      error: error,
      metadata: metadata ?? this.metadata,
    );
  }
}

/// State during city event
class KaijuuInCityEvent extends KaijuuState {
  final double confusion;
  final int timeRemaining;
  final Map<String, DateTime> actionCooldowns;

  const KaijuuInCityEvent({
    required super.kaijuu,
    required super.currency,
    required super.inventory,
    super.gachaPity = const {},
    required this.confusion,
    required this.timeRemaining,
    this.actionCooldowns = const {},
    super.metadata,
  });

  @override
  KaijuuState copyWith({
    Kaijuu? kaijuu,
    Currency? currency,
    List<InventoryItem>? inventory,
    Map<String, int>? gachaPity,
    bool? isLoading,
    String? error,
    Map<String, dynamic>? metadata,
  }) {
    return KaijuuInCityEvent(
      kaijuu: kaijuu ?? this.kaijuu,
      currency: currency ?? this.currency,
      inventory: inventory ?? this.inventory,
      gachaPity: gachaPity ?? this.gachaPity,
      confusion: confusion,
      timeRemaining: timeRemaining,
      actionCooldowns: actionCooldowns,
      metadata: metadata ?? this.metadata,
    );
  }

  /// Update city event specific values
  KaijuuInCityEvent updateCityEvent({
    double? confusion,
    int? timeRemaining,
    Map<String, DateTime>? actionCooldowns,
  }) {
    return KaijuuInCityEvent(
      kaijuu: kaijuu,
      currency: currency,
      inventory: inventory,
      gachaPity: gachaPity,
      confusion: confusion ?? this.confusion,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      actionCooldowns: actionCooldowns ?? this.actionCooldowns,
      metadata: metadata,
    );
  }

  @override
  List<Object?> get props => [
    ...super.props,
    confusion,
    timeRemaining,
    actionCooldowns,
  ];
}

/// State when showing offline rewards
class KaijuuShowingOfflineRewards extends KaijuuState {
  final int offlineCoins;
  final Duration offlineTime;

  const KaijuuShowingOfflineRewards({
    required super.kaijuu,
    required super.currency,
    required super.inventory,
    super.gachaPity = const {},
    required this.offlineCoins,
    required this.offlineTime,
    super.metadata,
  });

  @override
  KaijuuState copyWith({
    Kaijuu? kaijuu,
    Currency? currency,
    List<InventoryItem>? inventory,
    Map<String, int>? gachaPity,
    bool? isLoading,
    String? error,
    Map<String, dynamic>? metadata,
  }) {
    return KaijuuLoaded(
      kaijuu: kaijuu ?? this.kaijuu,
      currency: currency ?? this.currency,
      inventory: inventory ?? this.inventory,
      gachaPity: gachaPity ?? this.gachaPity,
      isLoading: isLoading ?? false,
      error: error,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  List<Object?> get props => [
    ...super.props,
    offlineCoins,
    offlineTime,
  ];
}