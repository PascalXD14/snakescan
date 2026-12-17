import 'package:flutter_test/flutter_test.dart';
import 'package:snakescan/domain/core/result.dart';
import 'package:snakescan/domain/entities/prediction_result.dart';
import 'package:snakescan/domain/entities/snake_info.dart';
import 'package:snakescan/domain/repositories/education_repository.dart';
import 'package:snakescan/domain/repositories/history_repository.dart';
import 'package:snakescan/domain/repositories/scan_repository.dart';
import 'package:snakescan/domain/usecases/classify_snake_usecase.dart';
import 'package:snakescan/domain/usecases/education_usecases.dart';
import 'package:snakescan/domain/usecases/history_usecases.dart';
import 'package:snakescan/presentation/blocs/education/education_bloc.dart';
import 'package:snakescan/presentation/blocs/education/education_event.dart';
import 'package:snakescan/presentation/blocs/education/education_state.dart';
import 'package:snakescan/presentation/blocs/history/history_bloc.dart';
import 'package:snakescan/presentation/blocs/history/history_event.dart';
import 'package:snakescan/presentation/blocs/history/history_state.dart';
import 'package:snakescan/presentation/blocs/scan/scan_bloc.dart';
import 'package:snakescan/presentation/blocs/scan/scan_event.dart';
import 'package:snakescan/presentation/blocs/scan/scan_state.dart';

class _FakeScanRepository implements ScanRepository {
  Result<PredictionResult>? nextResult;

  @override
  Future<Result<PredictionResult>> classifyImage(
    String imagePath, {
    bool isAsset = false,
  }) async {
    return nextResult!;
  }
}

class _FakeHistoryRepository implements HistoryRepository {
  List<PredictionResult> items;
  String serverUrl;
  bool configured;
  bool syncShouldSucceed;

  _FakeHistoryRepository({
    required this.items,
    this.serverUrl = 'https://gntrfrds.web.id/ai',
    this.configured = true,
    this.syncShouldSucceed = true,
  });

  @override
  Future<Result<List<PredictionResult>>> getHistory() async => Success(items);

  @override
  Future<Result<void>> deleteHistory(int id) async {
    items = items.where((e) => e.id != id).toList();
    return const Success(null);
  }

  @override
  Future<Result<void>> clearAllHistory() async {
    items = [];
    return const Success(null);
  }

  @override
  String getServerUrl() => serverUrl;

  @override
  bool get isRemoteServerConfigured => configured;

  @override
  Future<Result<String>> updateAndTestServerUrl(String newUrl) async {
    if (newUrl.trim().isEmpty) {
      return const FailureResult(ValidationFailure('URL kosong'));
    }
    serverUrl = newUrl.trim();
    configured = true;
    return Success('Terhubung ke $serverUrl');
  }

  @override
  Future<Result<bool>> syncHistoryWithServer() async {
    if (!configured) {
      return const FailureResult(ValidationFailure('Server belum diatur'));
    }
    if (!syncShouldSucceed) {
      return const FailureResult(ServerFailure('Server error'));
    }
    return const Success(true);
  }
}

class _FakeEducationRepository implements EducationRepository {
  final List<SnakeInfo> snakes;
  _FakeEducationRepository(this.snakes);

  @override
  Future<Result<List<SnakeInfo>>> getSnakeEncyclopedia() async => Success(snakes);
}

void main() {
  group('ScanBloc & ClassifySnakeUseCase', () {
    test('emits ScanLoading then ScanSuccess when confidence >= 0.60', () async {
      final repo = _FakeScanRepository()
        ..nextResult = Success(PredictionResult(
          id: 1,
          imagePath: 'viper.jpg',
          label: 'Berbisa',
          confidence: 0.92,
          modelVersion: 'CNN-PSO 3-Kelas (MobileNetV2)',
          createdAt: DateTime(2026, 12, 8),
        ));
      final bloc = ScanBloc(classifySnakeUseCase: ClassifySnakeUseCase(repo));

      final states = <ScanState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(const StartScanEvent(imagePath: 'viper.jpg'));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(states.length, 2);
      expect(states[0], isA<ScanLoading>());
      expect(states[1], isA<ScanSuccess>());

      await sub.cancel();
      await bloc.close();
    });

    test('emits ScanLowConfidence when snake confidence < 0.60', () async {
      final repo = _FakeScanRepository()
        ..nextResult = Success(PredictionResult(
          id: 2,
          imagePath: 'blur.jpg',
          label: 'Tidak Berbisa',
          confidence: 0.54,
          modelVersion: 'CNN-PSO 3-Kelas (MobileNetV2)',
          createdAt: DateTime(2026, 12, 8),
        ));
      final bloc = ScanBloc(classifySnakeUseCase: ClassifySnakeUseCase(repo));

      final states = <ScanState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(const StartScanEvent(imagePath: 'blur.jpg'));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(states.last, isA<ScanLowConfidence>());

      await sub.cancel();
      await bloc.close();
    });

    test('emits ScanError when repository returns FailureResult', () async {
      final repo = _FakeScanRepository()
        ..nextResult = const FailureResult(ModelFailure('TFLite error'));
      final bloc = ScanBloc(classifySnakeUseCase: ClassifySnakeUseCase(repo));

      final states = <ScanState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(const StartScanEvent(imagePath: 'bad.jpg'));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(states.last, const ScanError(message: 'TFLite error'));

      await sub.cancel();
      await bloc.close();
    });
  });

  group('HistoryBloc', () {
    test('loads, filters, searches, and tests server URL cleanly', () async {
      final repo = _FakeHistoryRepository(
        items: [
          PredictionResult(
            id: 1,
            imagePath: 'kobra.jpg',
            label: 'Berbisa',
            confidence: 0.95,
            modelVersion: 'CNN-PSO',
            createdAt: DateTime(2026, 12, 8),
          ),
          PredictionResult(
            id: 2,
            imagePath: 'sanca.jpg',
            label: 'Tidak Berbisa',
            confidence: 0.88,
            modelVersion: 'CNN-PSO',
            createdAt: DateTime(2026, 12, 8),
          ),
          PredictionResult(
            id: 3,
            imagePath: 'kursi.jpg',
            label: 'Objek Bukan Ular',
            confidence: 0.99,
            modelVersion: 'CNN-PSO',
            createdAt: DateTime(2026, 12, 8),
          ),
        ],
      );

      final bloc = HistoryBloc(
        getHistoryUseCase: GetHistoryUseCase(repo),
        deleteHistoryUseCase: DeleteHistoryUseCase(repo),
        clearAllHistoryUseCase: ClearAllHistoryUseCase(repo),
        syncHistoryUseCase: SyncHistoryUseCase(repo),
        getServerUrlUseCase: GetServerUrlUseCase(repo),
        updateAndTestServerUrlUseCase: UpdateAndTestServerUrlUseCase(repo),
      );

      bloc.add(LoadHistoryEvent());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect((bloc.state as HistoryLoaded).filteredItems.length, 3);

      bloc.add(const FilterCategoryEvent(category: 'Tidak Berbisa'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final safeFiltered = (bloc.state as HistoryLoaded).filteredItems;
      expect(safeFiltered.length, 1);
      expect(safeFiltered.first.label, 'Tidak Berbisa');

      bloc.add(const FilterCategoryEvent(category: null));
      bloc.add(const SearchHistoryEvent(query: 'kobra'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect((bloc.state as HistoryLoaded).filteredItems.length, 1);

      bloc.add(const TestAndSaveServerUrlEvent(url: 'https://gntrfrds.web.id/ai'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final tested = bloc.state as HistoryLoaded;
      expect(tested.serverTestOk, true);
      expect(tested.serverUrl, 'https://gntrfrds.web.id/ai');

      bloc.add(SyncWithServerEvent());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(
        (bloc.state as HistoryLoaded).syncMessage,
        'Sinkronisasi riwayat ke server hosting berhasil!',
      );

      await bloc.close();

      // Uji kasus belum terkonfigurasi & gagal server
      final unconfiguredRepo = _FakeHistoryRepository(
        items: const [],
        serverUrl: '',
        configured: false,
        syncShouldSucceed: false,
      );
      final failBloc = HistoryBloc(
        getHistoryUseCase: GetHistoryUseCase(unconfiguredRepo),
        deleteHistoryUseCase: DeleteHistoryUseCase(unconfiguredRepo),
        clearAllHistoryUseCase: ClearAllHistoryUseCase(unconfiguredRepo),
        syncHistoryUseCase: SyncHistoryUseCase(unconfiguredRepo),
        getServerUrlUseCase: GetServerUrlUseCase(unconfiguredRepo),
        updateAndTestServerUrlUseCase: UpdateAndTestServerUrlUseCase(unconfiguredRepo),
      );
      failBloc.add(LoadHistoryEvent());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      failBloc.add(SyncWithServerEvent());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(
        (failBloc.state as HistoryLoaded).syncMessage,
        contains('URL server hosting belum diatur'),
      );
      await failBloc.close();
    });
  });

  group('EducationBloc', () {
    test('loads and filters encyclopedia entries by category', () async {
      final repo = _FakeEducationRepository(const [
        SnakeInfo(
          id: 1,
          commonName: 'Kobra Jawa',
          scientificName: 'Naja sputatrix',
          category: 'Berbisa',
          dangerLevel: 'Tinggi',
          venomType: 'Neurotoksik',
          visualFeatures: 'Sendok',
          habitat: 'Kebun',
          firstAid: 'IGD',
          imageAsset: 'assets/images/sample_venomous_6.jpg',
        ),
        SnakeInfo(
          id: 5,
          commonName: 'Sanca Kembang',
          scientificName: 'Malayopython reticulatus',
          category: 'Tidak Berbisa',
          dangerLevel: 'Menengah',
          venomType: 'Tidak Berbisa',
          visualFeatures: 'Pola jaring',
          habitat: 'Rawa',
          firstAid: 'Cuci luka',
          imageAsset: 'assets/images/sample_non_venomous_0.jpg',
        ),
      ]);

      final bloc = EducationBloc(
        getSnakeEncyclopediaUseCase: GetSnakeEncyclopediaUseCase(repo),
      );

      bloc.add(LoadEducationEvent());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final loaded = bloc.state as EducationLoaded;
      expect(loaded.allSnakes.length, 2);
      expect(loaded.venomousCount, 1);
      expect(loaded.nonVenomousCount, 1);

      bloc.add(const FilterEducationCategoryEvent(category: 'Berbisa'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect((bloc.state as EducationLoaded).filteredSnakes.length, 1);

      await bloc.close();
    });
  });
}
