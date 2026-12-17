import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/snake_info.dart';
import '../../../domain/usecases/education_usecases.dart';
import 'education_event.dart';
import 'education_state.dart';

class EducationBloc extends Bloc<EducationEvent, EducationState> {
  final GetSnakeEncyclopediaUseCase getSnakeEncyclopediaUseCase;

  EducationBloc({required this.getSnakeEncyclopediaUseCase})
      : super(EducationInitial()) {
    on<LoadEducationEvent>(_onLoadEducation);
    on<FilterEducationCategoryEvent>(_onFilterCategory);
  }

  Future<void> _onLoadEducation(
    LoadEducationEvent event,
    Emitter<EducationState> emit,
  ) async {
    emit(EducationLoading());
    final res = await getSnakeEncyclopediaUseCase();
    res.fold(
      onFailure: (failure) => emit(EducationError(message: failure.message)),
      onSuccess: (snakes) {
        emit(EducationLoaded(
          allSnakes: snakes,
          filteredSnakes: snakes,
        ));
      },
    );
  }

  void _onFilterCategory(
    FilterEducationCategoryEvent event,
    Emitter<EducationState> emit,
  ) {
    if (state is! EducationLoaded) return;
    final current = state as EducationLoaded;
    final filtered = _filterByCategory(current.allSnakes, event.category);
    emit(current.copyWith(
      filteredSnakes: filtered,
      activeCategory: event.category,
      clearCategory: event.category == null,
    ));
  }

  List<SnakeInfo> _filterByCategory(List<SnakeInfo> items, String? category) {
    if (category == null) return items;
    return items.where((s) => s.category == category).toList();
  }
}
