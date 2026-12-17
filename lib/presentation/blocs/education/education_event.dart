import 'package:equatable/equatable.dart';

abstract class EducationEvent extends Equatable {
  const EducationEvent();

  @override
  List<Object?> get props => [];
}

class LoadEducationEvent extends EducationEvent {}

class FilterEducationCategoryEvent extends EducationEvent {
  final String? category;

  const FilterEducationCategoryEvent({this.category});

  @override
  List<Object?> get props => [category];
}
