import '../../domain/entities/prediction_result.dart';

class AppConstants {
  static const String appName = 'SnakeScan';
  static const String appSubtitle =
      'Optimasi Klasifikasi Citra Ular Berbisa dan Tidak Berbisa Menggunakan PSO pada Model CNN';
  static const String appVersion = '1.0.0';
  static const String currentModelVersion = 'CNN-PSO 3-Kelas (MobileNetV2)';

  // Ambang batas keyakinan (diambil dari domain entity agar domain tidak bergantung ke core)
  static const double confidenceThreshold = PredictionResult.defaultConfidenceThreshold;
  // Ambang batas rasio berbisa r = p[2] / (p[2] + p[1]) >= 0.50 (mayoritas murni: p[2] >= p[1])
  // Agar ular tidak berbisa dengan skor aman lebih tinggi (51%-74%) tidak terbalik menjadi Berbisa.
  static const double venomousThreshold = 0.50;

  // Metadata Akademik (Proposal Proyek Akhir POLINDRA 2026)
  static const String campusName = 'Politeknik Negeri Indramayu';
  static const String department = 'Jurusan Teknik Informatika';
  static const String studyProgram = 'D4 Rekayasa Perangkat Lunak';
  static const String courseName = 'Tugas Besar Pemrograman Mobile 2';
  static const String projectYear = '2026';

  static const List<Map<String, String>> teamMembers = [
    {
      'name': 'Pascal Bazzany Da Silva',
      'nim': '2305048',
      'role': 'Ketua Tim: Dataset, Pelatihan CNN & Optimasi PSO',
    },
    {
      'name': 'Mohamad Guntur Firdaus',
      'nim': '2305042',
      'role': 'Pengembang Flutter: UI/UX, BLoC Pattern & Integrasi Model',
    },
    {
      'name': 'Dede Sopyan',
      'nim': '2305033',
      'role': 'Backend FastAPI: Sinkronisasi Riwayat, SQLite & Pengujian',
    },
  ];

  // Server API Configuration (Shared Hosting https://gntrfrds.web.id/ai)
  // Dapat diubah lewat --dart-define=API_BASE_URL=... atau ikon Server di halaman Riwayat.
  static const String defaultApiUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://gntrfrds.web.id/ai',
  );
  static const String prefsApiUrlKey = 'backend_api_base_url';
  static const Duration apiTimeout = Duration(seconds: 10);

  // Label Klasifikasi
  static const String labelVenomous = 'Berbisa';
  static const String labelNonVenomous = 'Tidak Berbisa';
  static const String labelUnknown = 'Objek Bukan Ular';
}
