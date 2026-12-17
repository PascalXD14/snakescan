import 'package:equatable/equatable.dart';

class PredictionResult extends Equatable {
  static const double defaultConfidenceThreshold = 0.60;

  final int? id;
  final String imagePath;
  final String label;
  final double confidence;
  final String modelVersion;
  final DateTime createdAt;
  final bool isSynced;
  final String? notes;

  const PredictionResult({
    this.id,
    required this.imagePath,
    required this.label,
    required this.confidence,
    required this.modelVersion,
    required this.createdAt,
    this.isSynced = false,
    this.notes,
  });

  bool get isUnknown {
    final lower = label.toLowerCase();
    return lower.contains('bukan ular') || lower.contains('tidak dikenali');
  }

  bool get isVenomous {
    if (isUnknown) return false;
    final lower = label.toLowerCase();
    return lower.contains('berbisa') && !lower.contains('tidak');
  }

  bool get isLowConfidence => !isUnknown && confidence < defaultConfidenceThreshold;

  String get formattedConfidence => '${(confidence * 100).toStringAsFixed(1)}%';

  String get recommendation {
    if (isUnknown) {
      return 'Objek pada citra tidak terdeteksi sebagai ular. Pastikan foto menampilkan ular dengan jelas, pencahayaan cukup, dan jarak tidak terlalu jauh.';
    }
    if (isVenomous) {
      final lowWarn = isLowConfidence
          ? '⚠️ Tidak yakin / arahkan kamera lebih dekat (keyakinan < 60%) — tetap perlakukan sebagai kondisi berisiko.\n\n'
          : '';
      return '${lowWarn}Tingkat Risiko: Tinggi (Berbisa)\n'
          '• Segera menjauh ke jarak yang aman dan jangan mencoba menangkap, memukul, atau menyentuh ular.\n'
          '• Jaga korban tetap tenang serta batasi pergerakan bagian tubuh yang terkena gigitan.\n'
          '• Segera hubungi layanan darurat atau bawa ke fasilitas kesehatan terdekat yang memiliki penanganan gigitan ular berbisa.\n'
          '• Hindari tindakan berisiko seperti menyayat luka, menghisap bisa dengan mulut, atau mengikat terlalu kencang hingga menghambat aliran darah.\n\n'
          'Catatan: Identifikasi berbasis citra bersifat pendukung informasi; utamakan keselamatan diri dan pertolongan medis profesional.';
    }
    final lowWarn = isLowConfidence
        ? '⚠️ Tidak yakin / arahkan kamera lebih dekat (keyakinan < 60%) untuk memastikan.\n\n'
        : '';
    return '${lowWarn}Tingkat Risiko: Rendah–Sedang (Tidak Berbisa)\n'
        '• Tetap jaga jarak aman dan beri ruang agar ular dapat bergerak menjauh tanpa merasa terancam.\n'
        '• Jangan memegang atau memprovokasi ular secara langsung karena gigitan ular tidak berbisa tetap dapat menimbulkan luka atau infeksi.\n'
        '• Jika terjadi gigitan atau goresan, bersihkan luka dengan air mengalir dan sabun serta periksa ke tenaga medis bila diperlukan.\n\n'
        'Catatan: Meski tergolong tidak berbisa, hindari kontak langsung dan tetap utamakan kehati-hatian.';
  }

  PredictionResult copyWith({
    int? id,
    String? imagePath,
    String? label,
    double? confidence,
    String? modelVersion,
    DateTime? createdAt,
    bool? isSynced,
    String? notes,
  }) {
    return PredictionResult(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      label: label ?? this.label,
      confidence: confidence ?? this.confidence,
      modelVersion: modelVersion ?? this.modelVersion,
      createdAt: createdAt ?? this.createdAt,
      isSynced: isSynced ?? this.isSynced,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [
        id,
        imagePath,
        label,
        confidence,
        modelVersion,
        createdAt,
        isSynced,
        notes,
      ];
}
