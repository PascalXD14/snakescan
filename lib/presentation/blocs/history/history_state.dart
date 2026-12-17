import 'package:equatable/equatable.dart';
import '../../../domain/entities/prediction_result.dart';

abstract class HistoryState extends Equatable {
  const HistoryState();

  @override
  List<Object?> get props => [];
}

class HistoryInitial extends HistoryState {}

class HistoryLoading extends HistoryState {}

class HistoryLoaded extends HistoryState {
  final List<PredictionResult> allItems;
  final List<PredictionResult> filteredItems;
  final String? activeCategoryFilter; // null = semua, 'Berbisa', 'Tidak Berbisa'
  final String searchQuery;
  final bool isSyncing;
  final String? syncMessage;
  final String serverUrl;
  final bool isTestingServer;
  final bool serverTestOk;
  final String? serverTestMessage;

  const HistoryLoaded({
    required this.allItems,
    required this.filteredItems,
    this.activeCategoryFilter,
    this.searchQuery = '',
    this.isSyncing = false,
    this.syncMessage,
    this.serverUrl = '',
    this.isTestingServer = false,
    this.serverTestOk = false,
    this.serverTestMessage,
  });

  HistoryLoaded copyWith({
    List<PredictionResult>? allItems,
    List<PredictionResult>? filteredItems,
    String? activeCategoryFilter,
    bool clearCategory = false,
    String? searchQuery,
    bool? isSyncing,
    String? syncMessage,
    String? serverUrl,
    bool? isTestingServer,
    bool? serverTestOk,
    String? serverTestMessage,
    bool clearServerTestMessage = false,
  }) {
    return HistoryLoaded(
      allItems: allItems ?? this.allItems,
      filteredItems: filteredItems ?? this.filteredItems,
      activeCategoryFilter:
          clearCategory ? null : (activeCategoryFilter ?? this.activeCategoryFilter),
      searchQuery: searchQuery ?? this.searchQuery,
      isSyncing: isSyncing ?? this.isSyncing,
      syncMessage: syncMessage,
      serverUrl: serverUrl ?? this.serverUrl,
      isTestingServer: isTestingServer ?? this.isTestingServer,
      serverTestOk: serverTestOk ?? this.serverTestOk,
      serverTestMessage: clearServerTestMessage
          ? null
          : (serverTestMessage ?? this.serverTestMessage),
    );
  }

  @override
  List<Object?> get props => [
        allItems,
        filteredItems,
        activeCategoryFilter,
        searchQuery,
        isSyncing,
        syncMessage,
        serverUrl,
        isTestingServer,
        serverTestOk,
        serverTestMessage,
      ];
}

class HistoryError extends HistoryState {
  final String message;

  const HistoryError({required this.message});

  @override
  List<Object?> get props => [message];
}
