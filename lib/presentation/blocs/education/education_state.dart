import 'package:equatable/equatable.dart';
import '../../../domain/entities/snake_info.dart';

abstract class EducationState extends Equatable {
  const EducationState();

  @override
  List<Object?> get props => [];
}

class EducationInitial extends EducationState {}

class EducationLoading extends EducationState {}

class EducationLoaded extends EducationState {
  final List<SnakeInfo> allSnakes;
  final List<SnakeInfo> filteredSnakes;
  final String? activeCategory;

  const EducationLoaded({
    required this.allSnakes,
    required this.filteredSnakes,
    this.activeCategory,
  });

  int get venomousCount =>
      allSnakes.where((s) => s.category == 'Berbisa').length;

  int get nonVenomousCount =>
      allSnakes.where((s) => s.category == 'Tidak Berbisa').length;

  EducationLoaded copyWith({
    List<SnakeInfo>? allSnakes,
    List<SnakeInfo>? filteredSnakes,
    String? activeCategory,
    bool clearCategory = false,
  }) {
    return EducationLoaded(
      allSnakes: allSnakes ?? this.allSnakes,
      filteredSnakes: filteredSnakes ?? this.filteredSnakes,
      activeCategory:
          clearCategory ? null : (activeCategory ?? this.activeCategory),
    );
  }

  @override
  List<Object?> get props => [allSnakes, filteredSnakes, activeCategory];
}

class EducationError extends EducationState {
  final String message;

  const EducationError({required this.message});

  @override
  List<Object?> get props => [message];
}
