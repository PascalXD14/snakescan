import '../../core/database/database_helper.dart';
import '../../core/network/api_client.dart';
import '../../domain/core/result.dart';
import '../../domain/entities/prediction_result.dart';
import '../../domain/repositories/history_repository.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  final DatabaseHelper databaseHelper;
  final ApiClient apiClient;

  HistoryRepositoryImpl({
    required this.databaseHelper,
    required this.apiClient,
  });

  @override
  Future<Result<List<PredictionResult>>> getHistory() async {
    try {
      final items = await databaseHelper.getAllPredictions();
      return Success(items);
    } catch (e) {
      return FailureResult(
        DatabaseFailure('Gagal memuat riwayat dari SQLite: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<void>> deleteHistory(int id) async {
    try {
      await databaseHelper.deletePrediction(id);
      return const Success(null);
    } catch (e) {
      return FailureResult(
        DatabaseFailure('Gagal menghapus item riwayat: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<void>> clearAllHistory() async {
    try {
      await databaseHelper.clearPredictions();
      return const Success(null);
    } catch (e) {
      return FailureResult(
        DatabaseFailure('Gagal membersihkan semua riwayat: ${e.toString()}'),
      );
    }
  }

  @override
  String getServerUrl() => apiClient.baseUrl;

  @override
  bool get isRemoteServerConfigured => apiClient.isConfigured;

  @override
  Future<Result<String>> updateAndTestServerUrl(String newUrl) async {
    final trimmed = newUrl.trim();
    if (trimmed.isEmpty) {
      return const FailureResult(ValidationFailure('URL server tidak boleh kosong.'));
    }

    await apiClient.saveBaseUrl(trimmed);
    final check = await apiClient.checkRemoteServerHealth();
    if (check.ok) {
      return Success(check.message);
    }
    return FailureResult(ServerFailure(check.message));
  }

  @override
  Future<Result<bool>> syncHistoryWithServer() async {
    if (!apiClient.isConfigured) {
      return const FailureResult(
        ValidationFailure(
          'URL server hosting belum valid. Atur alamat domain hosting terlebih dahulu.',
        ),
      );
    }

    try {
      final all = await databaseHelper.getAllPredictions();
      final unsynced = all.where((e) => !e.isSynced).toList();
      if (unsynced.isEmpty) return const Success(true);

      final success = await apiClient.syncHistory(unsynced);
      if (!success) {
        return const FailureResult(
          ServerFailure(
            'Gagal menghubungi server hosting. Periksa URL domain atau koneksi internet.',
          ),
        );
      }

      for (final item in unsynced) {
        if (item.id != null) {
          await databaseHelper.markAsSynced(item.id!);
        }
      }
      return const Success(true);
    } catch (e) {
      return FailureResult(
        ServerFailure('Koneksi ke server gagal: ${e.toString()}'),
      );
    }
  }
}
