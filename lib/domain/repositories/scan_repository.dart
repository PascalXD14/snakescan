import '../core/result.dart';
import '../entities/prediction_result.dart';

abstract class ScanRepository {
  Future<Result<PredictionResult>> classifyImage(
    String imagePath, {
    bool isAsset = false,
  });
}
