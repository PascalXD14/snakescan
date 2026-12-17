import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../../data/models/prediction_result_model.dart';
import '../../data/models/snake_info_model.dart';

class ApiClient {
  late final Dio _dio;
  String _baseUrl = AppConstants.defaultApiUrl;

  ApiClient({String? baseUrl}) {
    _baseUrl = _normalizeUrl(baseUrl ?? AppConstants.defaultApiUrl);
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: AppConstants.apiTimeout,
        receiveTimeout: AppConstants.apiTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
  }

  String _normalizeUrl(String raw) {
    var trimmed = raw.trim();
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  bool get isConfigured {
    if (_baseUrl.isEmpty) return false;
    final uri = Uri.tryParse(_baseUrl);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return false;
    final host = uri.host.toLowerCase();
    return host != 'localhost' && host != '127.0.0.1' && host != '0.0.0.0';
  }

  String get baseUrl => _baseUrl;

  Future<void> initFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(AppConstants.prefsApiUrlKey);
      if (saved != null && saved.trim().isNotEmpty) {
        updateBaseUrl(saved);
      }
    } catch (_) {}
  }

  void updateBaseUrl(String newUrl) {
    _baseUrl = _normalizeUrl(newUrl);
    _dio.options.baseUrl = _baseUrl;
  }

  Future<void> saveBaseUrl(String newUrl) async {
    final normalized = _normalizeUrl(newUrl);
    updateBaseUrl(normalized);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefsApiUrlKey, normalized);
  }

  Future<({bool ok, String message})> checkRemoteServerHealth() async {
    if (!isConfigured) {
      return (
        ok: false,
        message: 'URL harus berupa domain/IP hosting (https://... atau http://...), bukan localhost.',
      );
    }
    try {
      final response = await _dio.get('/health');
      if (response.statusCode == 200) {
        final data = response.data;
        final dbType = data is Map ? (data['database'] ?? 'mysql') : 'mysql';
        return (ok: true, message: 'Terhubung ke backend ($dbType) di $_baseUrl');
      }
      return (ok: false, message: 'Server merespons status ${response.statusCode}.');
    } catch (e) {
      return (ok: false, message: 'Gagal terhubung ke $_baseUrl: $e');
    }
  }

  Future<bool> checkServerHealth() async {
    if (!isConfigured) return false;
    try {
      final response = await _dio.get('/health');
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> syncHistory(List<PredictionResultModel> unsyncedItems) async {
    if (!isConfigured) return false;
    try {
      final payload = unsyncedItems.map((e) => e.toJson()).toList();
      final response = await _dio.post('/history/sync', data: {'items': payload});
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<List<SnakeInfoModel>?> fetchSnakeInfo() async {
    if (!isConfigured) return null;
    try {
      final response = await _dio.get('/snake-info');
      if (response.statusCode == 200 && response.data != null) {
        final list = response.data['data'] as List;
        return list.map((item) => SnakeInfoModel.fromMap(item)).toList();
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>?> uploadImageForPrediction(String filePath) async {
    if (!isConfigured) return null;
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
      });
      final response = await _dio.post('/predict', data: formData);
      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }
}
