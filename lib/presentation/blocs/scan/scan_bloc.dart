import 'package:flutter_bloc/flutter_bloc.dart';
import 'scan_event.dart';
import 'scan_state.dart';
import '../../../domain/usecases/classify_snake_usecase.dart';

class ScanBloc extends Bloc<ScanEvent, ScanState> {
  final ClassifySnakeUseCase classifySnakeUseCase;

  ScanBloc({required this.classifySnakeUseCase}) : super(ScanInitial()) {
    on<StartScanEvent>(_onStartScan);
    on<ResetScanEvent>(_onResetScan);
  }

  Future<void> _onStartScan(StartScanEvent event, Emitter<ScanState> emit) async {
    emit(ScanLoading(imagePath: event.imagePath, isAsset: event.isAsset));
    final res = await classifySnakeUseCase(
      event.imagePath,
      isAsset: event.isAsset,
    );

    res.fold(
      onFailure: (failure) => emit(ScanError(message: failure.message)),
      onSuccess: (result) {
        if (result.isLowConfidence) {
          emit(ScanLowConfidence(result: result));
        } else {
          emit(ScanSuccess(result: result));
        }
      },
    );
  }

  void _onResetScan(ResetScanEvent event, Emitter<ScanState> emit) {
    emit(ScanInitial());
  }
}
