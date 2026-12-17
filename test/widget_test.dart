import 'package:flutter_test/flutter_test.dart';
import 'package:snakescan/core/di/injection.dart';
import 'package:snakescan/domain/core/result.dart';
import 'package:snakescan/domain/entities/prediction_result.dart';
import 'package:snakescan/domain/entities/snake_info.dart';
import 'package:snakescan/domain/repositories/education_repository.dart';
import 'package:snakescan/domain/repositories/history_repository.dart';
import 'package:snakescan/domain/repositories/scan_repository.dart';
import 'package:snakescan/main.dart';

class _MockScanRepo implements ScanRepository {
  @override
  Future<Result<PredictionResult>> classifyImage(
    String imagePath, {
    bool isAsset = false,
  }) async {
    return Success(PredictionResult(
      imagePath: imagePath,
      label: 'Tidak Berbisa',
      confidence: 0.91,
      modelVersion: 'Test',
      createdAt: DateTime(2026, 12, 8),
    ));
  }
}

class _MockHistoryRepo implements HistoryRepository {
  @override
  Future<Result<void>> clearAllHistory() async => const Success(null);

  @override
  Future<Result<void>> deleteHistory(int id) async => const Success(null);

  @override
  Future<Result<List<PredictionResult>>> getHistory() async => const Success([]);

  @override
  String getServerUrl() => 'https://gntrfrds.web.id/ai';

  @override
  bool get isRemoteServerConfigured => true;

  @override
  Future<Result<bool>> syncHistoryWithServer() async => const Success(true);

  @override
  Future<Result<String>> updateAndTestServerUrl(String newUrl) async =>
      Success('OK: $newUrl');
}

class _MockEducationRepo implements EducationRepository {
  @override
  Future<Result<List<SnakeInfo>>> getSnakeEncyclopedia() async =>
      const Success([]);
}

void main() {
  testWidgets('SnakeScanApp smoke test with injected Clean Architecture DI',
      (WidgetTester tester) async {
    final testDi = AppInjection.fromRepositories(
      scanRepository: _MockScanRepo(),
      historyRepository: _MockHistoryRepo(),
      educationRepository: _MockEducationRepo(),
    );

    await tester.pumpWidget(SnakeScanApp(injection: testDi));
    await tester.pumpAndSettle();

    expect(find.text('SnakeScan'), findsWidgets);
  });
}
