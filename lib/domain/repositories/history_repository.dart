import '../core/result.dart';
import '../entities/prediction_result.dart';

abstract class HistoryRepository {
  Future<Result<List<PredictionResult>>> getHistory();
  Future<Result<void>> deleteHistory(int id);
  Future<Result<void>> clearAllHistory();
  Future<Result<bool>> syncHistoryWithServer();
  String getServerUrl();
  bool get isRemoteServerConfigured;
  Future<Result<String>> updateAndTestServerUrl(String newUrl);
}
