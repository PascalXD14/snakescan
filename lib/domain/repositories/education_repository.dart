import '../core/result.dart';
import '../entities/snake_info.dart';

abstract class EducationRepository {
  Future<Result<List<SnakeInfo>>> getSnakeEncyclopedia();
}
