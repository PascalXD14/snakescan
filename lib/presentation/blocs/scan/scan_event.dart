import 'package:equatable/equatable.dart';

abstract class ScanEvent extends Equatable {
  const ScanEvent();

  @override
  List<Object?> get props => [];
}

class StartScanEvent extends ScanEvent {
  final String imagePath;
  final bool isAsset;

  const StartScanEvent({
    required this.imagePath,
    this.isAsset = false,
  });

  @override
  List<Object?> get props => [imagePath, isAsset];
}

class ResetScanEvent extends ScanEvent {}
