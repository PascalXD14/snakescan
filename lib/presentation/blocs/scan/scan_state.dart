import 'package:equatable/equatable.dart';
import '../../../domain/entities/prediction_result.dart';

abstract class ScanState extends Equatable {
  const ScanState();

  @override
  List<Object?> get props => [];
}

class ScanInitial extends ScanState {}

class ScanLoading extends ScanState {
  final String imagePath;
  final bool isAsset;

  const ScanLoading({
    required this.imagePath,
    this.isAsset = false,
  });

  @override
  List<Object?> get props => [imagePath, isAsset];
}

class ScanSuccess extends ScanState {
  final PredictionResult result;

  const ScanSuccess({required this.result});

  @override
  List<Object?> get props => [result];
}

class ScanLowConfidence extends ScanState {
  final PredictionResult result;

  const ScanLowConfidence({required this.result});

  @override
  List<Object?> get props => [result];
}

class ScanError extends ScanState {
  final String message;

  const ScanError({required this.message});

  @override
  List<Object?> get props => [message];
}
