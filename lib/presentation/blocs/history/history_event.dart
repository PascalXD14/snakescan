import 'package:equatable/equatable.dart';

abstract class HistoryEvent extends Equatable {
  const HistoryEvent();

  @override
  List<Object?> get props => [];
}

class LoadHistoryEvent extends HistoryEvent {}

class FilterCategoryEvent extends HistoryEvent {
  final String? category;
  const FilterCategoryEvent({this.category});

  @override
  List<Object?> get props => [category];
}

class SearchHistoryEvent extends HistoryEvent {
  final String query;
  const SearchHistoryEvent({required this.query});

  @override
  List<Object?> get props => [query];
}

class DeleteHistoryItemEvent extends HistoryEvent {
  final int id;
  const DeleteHistoryItemEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

class ClearAllHistoryEvent extends HistoryEvent {}

class SyncWithServerEvent extends HistoryEvent {}

class TestAndSaveServerUrlEvent extends HistoryEvent {
  final String url;

  const TestAndSaveServerUrlEvent({required this.url});

  @override
  List<Object?> get props => [url];
}
