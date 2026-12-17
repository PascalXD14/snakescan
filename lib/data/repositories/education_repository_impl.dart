import '../../core/database/database_helper.dart';
import '../../core/network/api_client.dart';
import '../../domain/core/result.dart';
import '../../domain/entities/snake_info.dart';
import '../../domain/repositories/education_repository.dart';
import '../datasources/snake_info_datasource.dart';

class EducationRepositoryImpl implements EducationRepository {
  final DatabaseHelper databaseHelper;
  final ApiClient apiClient;

  EducationRepositoryImpl({
    required this.databaseHelper,
    required this.apiClient,
  });

  @override
  Future<Result<List<SnakeInfo>>> getSnakeEncyclopedia() async {
    try {
      // 1. Baca dari SQLite lokal; jika kosong, isi dulu dengan 8 data bawaan
      var localList = await databaseHelper.getAllSnakeInfo();
      if (localList.isEmpty) {
        for (final info in SnakeInfoDataSource.defaultSnakes) {
          await databaseHelper.insertSnakeInfo(info);
        }
        localList = await databaseHelper.getAllSnakeInfo();
      }

      // 2. Sinkronisasi opsional dari backend jika online (upsert tanpa menimpa data lokal saat offline)
      try {
        final remoteList = await apiClient.fetchSnakeInfo();
        if (remoteList != null && remoteList.isNotEmpty) {
          for (final item in remoteList) {
            await databaseHelper.insertSnakeInfo(item);
          }
          localList = await databaseHelper.getAllSnakeInfo();
        }
      } catch (_) {}

      return Success(localList.isNotEmpty ? localList : SnakeInfoDataSource.defaultSnakes);
    } catch (_) {
      // Tetap kembalikan katalog bawaan agar aplikasi tetap tangguh secara offline
      return Success(SnakeInfoDataSource.defaultSnakes);
    }
  }
}
