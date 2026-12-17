import '../core/result.dart';
import '../entities/prediction_result.dart';
import '../repositories/history_repository.dart';

class GetHistoryUseCase {
  final HistoryRepository repository;
  GetHistoryUseCase(this.repository);

  Future<Result<List<PredictionResult>>> call() {
    return repository.getHistory();
  }
}

class DeleteHistoryUseCase {
  final HistoryRepository repository;
  DeleteHistoryUseCase(this.repository);

  Future<Result<void>> call(int id) {
    return repository.deleteHistory(id);
  }
}

class ClearAllHistoryUseCase {
  final HistoryRepository repository;
  ClearAllHistoryUseCase(this.repository);

  Future<Result<void>> call() {
    return repository.clearAllHistory();
  }
}

class SyncHistoryUseCase {
  final HistoryRepository repository;
  SyncHistoryUseCase(this.repository);

  bool get isRemoteServerConfigured => repository.isRemoteServerConfigured;

  Future<Result<bool>> call() {
    return repository.syncHistoryWithServer();
  }
}

class GetServerUrlUseCase {
  final HistoryRepository repository;
  GetServerUrlUseCase(this.repository);

  String call() => repository.getServerUrl();
}

class UpdateAndTestServerUrlUseCase {
  final HistoryRepository repository;
  UpdateAndTestServerUrlUseCase(this.repository);

  Future<Result<String>> call(String newUrl) {
    return repository.updateAndTestServerUrl(newUrl);
  }
}
