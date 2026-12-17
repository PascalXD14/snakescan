import 'package:flutter_bloc/flutter_bloc.dart';
import 'history_event.dart';
import 'history_state.dart';
import '../../../domain/entities/prediction_result.dart';
import '../../../domain/usecases/history_usecases.dart';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  final GetHistoryUseCase getHistoryUseCase;
  final DeleteHistoryUseCase deleteHistoryUseCase;
  final ClearAllHistoryUseCase clearAllHistoryUseCase;
  final SyncHistoryUseCase syncHistoryUseCase;
  final GetServerUrlUseCase getServerUrlUseCase;
  final UpdateAndTestServerUrlUseCase updateAndTestServerUrlUseCase;

  HistoryBloc({
    required this.getHistoryUseCase,
    required this.deleteHistoryUseCase,
    required this.clearAllHistoryUseCase,
    required this.syncHistoryUseCase,
    required this.getServerUrlUseCase,
    required this.updateAndTestServerUrlUseCase,
  }) : super(HistoryInitial()) {
    on<LoadHistoryEvent>(_onLoadHistory);
    on<FilterCategoryEvent>(_onFilterCategory);
    on<SearchHistoryEvent>(_onSearch);
    on<DeleteHistoryItemEvent>(_onDeleteItem);
    on<ClearAllHistoryEvent>(_onClearAll);
    on<SyncWithServerEvent>(_onSyncWithServer);
    on<TestAndSaveServerUrlEvent>(_onTestAndSaveServerUrl);
  }

  Future<void> _onLoadHistory(
    LoadHistoryEvent event,
    Emitter<HistoryState> emit,
  ) async {
    emit(HistoryLoading());
    final res = await getHistoryUseCase();
    res.fold(
      onFailure: (failure) => emit(HistoryError(message: failure.message)),
      onSuccess: (items) {
        emit(HistoryLoaded(
          allItems: items,
          filteredItems: items,
          serverUrl: getServerUrlUseCase(),
        ));
      },
    );
  }

  void _onFilterCategory(
    FilterCategoryEvent event,
    Emitter<HistoryState> emit,
  ) {
    if (state is! HistoryLoaded) return;
    final current = state as HistoryLoaded;

    final filtered =
        _applyFilter(current.allItems, event.category, current.searchQuery);
    emit(current.copyWith(
      filteredItems: filtered,
      activeCategoryFilter: event.category,
      clearCategory: event.category == null,
    ));
  }

  void _onSearch(
    SearchHistoryEvent event,
    Emitter<HistoryState> emit,
  ) {
    if (state is! HistoryLoaded) return;
    final current = state as HistoryLoaded;

    final filtered =
        _applyFilter(current.allItems, current.activeCategoryFilter, event.query);
    emit(current.copyWith(
      filteredItems: filtered,
      searchQuery: event.query,
    ));
  }

  Future<void> _onDeleteItem(
    DeleteHistoryItemEvent event,
    Emitter<HistoryState> emit,
  ) async {
    if (state is! HistoryLoaded) return;
    final res = await deleteHistoryUseCase(event.id);
    res.fold(
      onFailure: (failure) => emit(HistoryError(message: failure.message)),
      onSuccess: (_) => add(LoadHistoryEvent()),
    );
  }

  Future<void> _onClearAll(
    ClearAllHistoryEvent event,
    Emitter<HistoryState> emit,
  ) async {
    final res = await clearAllHistoryUseCase();
    res.fold(
      onFailure: (failure) => emit(HistoryError(message: failure.message)),
      onSuccess: (_) {
        emit(HistoryLoaded(
          allItems: const [],
          filteredItems: const [],
          serverUrl: getServerUrlUseCase(),
        ));
      },
    );
  }

  Future<void> _onSyncWithServer(
    SyncWithServerEvent event,
    Emitter<HistoryState> emit,
  ) async {
    if (state is! HistoryLoaded) return;
    final current = state as HistoryLoaded;

    if (!syncHistoryUseCase.isRemoteServerConfigured) {
      emit(current.copyWith(
        syncMessage:
            'URL server hosting belum diatur. Tekan ikon Server di kanan atas untuk mengisi domain hosting Anda.',
      ));
      return;
    }

    emit(current.copyWith(isSyncing: true));

    final syncRes = await syncHistoryUseCase();
    final freshRes = await getHistoryUseCase();

    final freshItems = freshRes.fold(
      onFailure: (_) => current.allItems,
      onSuccess: (items) => items,
    );
    final filtered =
        _applyFilter(freshItems, current.activeCategoryFilter, current.searchQuery);

    syncRes.fold(
      onFailure: (failure) {
        emit(current.copyWith(
          allItems: freshItems,
          filteredItems: filtered,
          isSyncing: false,
          syncMessage: failure.message,
        ));
      },
      onSuccess: (_) {
        emit(current.copyWith(
          allItems: freshItems,
          filteredItems: filtered,
          isSyncing: false,
          syncMessage: 'Sinkronisasi riwayat ke server hosting berhasil!',
        ));
      },
    );
  }

  Future<void> _onTestAndSaveServerUrl(
    TestAndSaveServerUrlEvent event,
    Emitter<HistoryState> emit,
  ) async {
    if (state is! HistoryLoaded) return;
    final current = state as HistoryLoaded;

    emit(current.copyWith(
      isTestingServer: true,
      serverTestOk: false,
      serverTestMessage: 'Menghubungi server...',
    ));

    final res = await updateAndTestServerUrlUseCase(event.url);
    final latestState = state is HistoryLoaded ? state as HistoryLoaded : current;

    res.fold(
      onFailure: (failure) {
        emit(latestState.copyWith(
          serverUrl: getServerUrlUseCase(),
          isTestingServer: false,
          serverTestOk: false,
          serverTestMessage: failure.message,
        ));
      },
      onSuccess: (message) {
        emit(latestState.copyWith(
          serverUrl: getServerUrlUseCase(),
          isTestingServer: false,
          serverTestOk: true,
          serverTestMessage: message,
        ));
      },
    );
  }

  List<PredictionResult> _applyFilter(
    List<PredictionResult> items,
    String? category,
    String query,
  ) {
    return items.where((item) {
      if (category != null) {
        if (category == 'Berbisa' && !item.isVenomous) return false;
        if (category == 'Tidak Berbisa' && (item.isVenomous || item.isUnknown)) {
          return false;
        }
      }
      if (query.isNotEmpty) {
        final q = query.toLowerCase();
        final matchLabel = item.label.toLowerCase().contains(q);
        final matchPath = item.imagePath.toLowerCase().contains(q);
        return matchLabel || matchPath;
      }
      return true;
    }).toList();
  }
}
