import '../core/result.dart';
import '../entities/snake_info.dart';
import '../repositories/education_repository.dart';

class GetSnakeEncyclopediaUseCase {
  final EducationRepository repository;
  GetSnakeEncyclopediaUseCase(this.repository);

  Future<Result<List<SnakeInfo>>> call() {
    return repository.getSnakeEncyclopedia();
  }
}
