import '../../core/database/database_helper.dart';
import '../../domain/core/result.dart';
import '../../domain/entities/prediction_result.dart';
import '../../domain/repositories/scan_repository.dart';
import '../datasources/model_classifier_datasource.dart';

class ScanRepositoryImpl implements ScanRepository {
  final ModelClassifierDataSource classifierDataSource;
  final DatabaseHelper databaseHelper;

  ScanRepositoryImpl({
    required this.classifierDataSource,
    required this.databaseHelper,
  });

  @override
  Future<Result<PredictionResult>> classifyImage(
    String imagePath, {
    bool isAsset = false,
  }) async {
    try {
      final result = await classifierDataSource.classify(
        imagePath: imagePath,
        isAsset: isAsset,
      );
      try {
        final id = await databaseHelper.insertPrediction(result);
        return Success(result.copyWith(id: id));
      } catch (_) {
        // Jika penyimpanan SQLite lokal gagal, tetap kembalikan hasil klasifikasi
        return Success(result);
      }
    } catch (e) {
      return FailureResult(
        ModelFailure('Gagal memproses citra ular: ${e.toString()}'),
      );
    }
  }
}
