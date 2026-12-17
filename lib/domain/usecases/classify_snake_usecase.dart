import '../core/result.dart';
import '../entities/prediction_result.dart';
import '../repositories/scan_repository.dart';

class ClassifySnakeUseCase {
  final ScanRepository repository;

  ClassifySnakeUseCase(this.repository);

  Future<Result<PredictionResult>> call(
    String imagePath, {
    bool isAsset = false,
  }) {
    return repository.classifyImage(imagePath, isAsset: isAsset);
  }
}
