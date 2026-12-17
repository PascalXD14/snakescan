import '../../data/datasources/model_classifier_datasource.dart';
import '../../data/repositories/education_repository_impl.dart';
import '../../data/repositories/history_repository_impl.dart';
import '../../data/repositories/scan_repository_impl.dart';
import '../../domain/repositories/education_repository.dart';
import '../../domain/repositories/history_repository.dart';
import '../../domain/repositories/scan_repository.dart';
import '../../domain/usecases/classify_snake_usecase.dart';
import '../../domain/usecases/education_usecases.dart';
import '../../domain/usecases/history_usecases.dart';
import '../../presentation/blocs/education/education_bloc.dart';
import '../../presentation/blocs/education/education_event.dart';
import '../../presentation/blocs/history/history_bloc.dart';
import '../../presentation/blocs/scan/scan_bloc.dart';
import '../database/database_helper.dart';
import '../network/api_client.dart';

/// Modul Dependency Injection terpusat (Clean Architecture).
class AppInjection {
  final ClassifySnakeUseCase classifySnakeUseCase;
  final GetHistoryUseCase getHistoryUseCase;
  final DeleteHistoryUseCase deleteHistoryUseCase;
  final ClearAllHistoryUseCase clearAllHistoryUseCase;
  final SyncHistoryUseCase syncHistoryUseCase;
  final GetServerUrlUseCase getServerUrlUseCase;
  final UpdateAndTestServerUrlUseCase updateAndTestServerUrlUseCase;
  final GetSnakeEncyclopediaUseCase getSnakeEncyclopediaUseCase;

  AppInjection._({
    required this.classifySnakeUseCase,
    required this.getHistoryUseCase,
    required this.deleteHistoryUseCase,
    required this.clearAllHistoryUseCase,
    required this.syncHistoryUseCase,
    required this.getServerUrlUseCase,
    required this.updateAndTestServerUrlUseCase,
    required this.getSnakeEncyclopediaUseCase,
  });

  factory AppInjection.fromRepositories({
    required ScanRepository scanRepository,
    required HistoryRepository historyRepository,
    required EducationRepository educationRepository,
  }) {
    return AppInjection._(
      classifySnakeUseCase: ClassifySnakeUseCase(scanRepository),
      getHistoryUseCase: GetHistoryUseCase(historyRepository),
      deleteHistoryUseCase: DeleteHistoryUseCase(historyRepository),
      clearAllHistoryUseCase: ClearAllHistoryUseCase(historyRepository),
      syncHistoryUseCase: SyncHistoryUseCase(historyRepository),
      getServerUrlUseCase: GetServerUrlUseCase(historyRepository),
      updateAndTestServerUrlUseCase:
          UpdateAndTestServerUrlUseCase(historyRepository),
      getSnakeEncyclopediaUseCase:
          GetSnakeEncyclopediaUseCase(educationRepository),
    );
  }

  factory AppInjection._fromApiClient(ApiClient apiClient) {
    final databaseHelper = DatabaseHelper.instance;
    final classifierDataSource = ModelClassifierDataSource(apiClient: apiClient);

    return AppInjection.fromRepositories(
      scanRepository: ScanRepositoryImpl(
        classifierDataSource: classifierDataSource,
        databaseHelper: databaseHelper,
      ),
      historyRepository: HistoryRepositoryImpl(
        databaseHelper: databaseHelper,
        apiClient: apiClient,
      ),
      educationRepository: EducationRepositoryImpl(
        databaseHelper: databaseHelper,
        apiClient: apiClient,
      ),
    );
  }

  static Future<AppInjection> init({bool loadSavedPrefs = true}) async {
    final apiClient = ApiClient();
    if (loadSavedPrefs) {
      await apiClient.initFromPrefs();
    }
    return AppInjection._fromApiClient(apiClient);
  }

  /// Factory sinkron cadangan bila widget test memanggil SnakeScanApp() langsung.
  factory AppInjection.syncFallback() => AppInjection._fromApiClient(ApiClient());

  ScanBloc createScanBloc() => ScanBloc(
        classifySnakeUseCase: classifySnakeUseCase,
      );

  HistoryBloc createHistoryBloc() => HistoryBloc(
        getHistoryUseCase: getHistoryUseCase,
        deleteHistoryUseCase: deleteHistoryUseCase,
        clearAllHistoryUseCase: clearAllHistoryUseCase,
        syncHistoryUseCase: syncHistoryUseCase,
        getServerUrlUseCase: getServerUrlUseCase,
        updateAndTestServerUrlUseCase: updateAndTestServerUrlUseCase,
      );

  EducationBloc createEducationBloc() => EducationBloc(
        getSnakeEncyclopediaUseCase: getSnakeEncyclopediaUseCase,
      )..add(LoadEducationEvent());
}
