import 'package:dio/dio.dart';
import '../core/constants/app_constants.dart';
import 'storage_service.dart';

class ApiService {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: AppConstants.baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {'Content-Type': 'application/json'},
  ));

  static void init() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await StorageService.getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) => handler.next(error),
    ));
  }

  // ── AUTH ──
  static Future<Map<String, dynamic>> register(String name, String email, String password) async {
    final r = await _dio.post('/auth/register', data: {'name': name, 'email': email, 'password': password});
    return r.data;
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final r = await _dio.post('/auth/login', data: {'email': email, 'password': password});
    return r.data;
  }

  // ── TRANSACTIONS ──
  static Future<List<dynamic>> getTransactions({String? category, String? month}) async {
    final r = await _dio.get('/transactions/', queryParameters: {
      if (category != null) 'category': category,
      if (month != null) 'month': month,
    });
    return r.data;
  }

  static Future<Map<String, dynamic>> addTransaction({
    required String label, required double amount,
    required String type, required String date, String? category,
  }) async {
    final r = await _dio.post('/transactions/', data: {
      'label': label, 'amount': amount, 'type': type, 'date': date,
      if (category != null) 'category': category,
    });
    return r.data;
  }

  // Modifier une transaction
  static Future<Map<String, dynamic>> updateTransaction({
    required int id, required String label, required double amount,
    required String type, required String category, required String date,
  }) async {
    final r = await _dio.put('/transactions/$id', data: {
      'label': label, 'amount': amount, 'type': type,
      'category': category, 'date': date,
    });
    return r.data;
  }

  static Future<void> deleteTransaction(int id) async {
    await _dio.delete('/transactions/$id');
  }

  static Future<Map<String, dynamic>> classifyTransaction(String label) async {
    final r = await _dio.post('/transactions/classify', data: {'label': label});
    return r.data;
  }

  // ── BUDGET ──
  static Future<Map<String, dynamic>> getBudget({String? month}) async {
    final r = await _dio.get('/budget/', queryParameters: {if (month != null) 'month': month});
    return r.data;
  }

  static Future<Map<String, dynamic>> setGlobalBudget(double amount, String month) async {
    final r = await _dio.post('/budget/', data: {'global_amount': amount, 'month': month});
    return r.data;
  }

  static Future<Map<String, dynamic>> setCategoryBudgets(List<Map<String, dynamic>> categories, String month) async {
    final r = await _dio.post('/budget/categories', data: {'categories': categories, 'month': month});
    return r.data;
  }

  static Future<Map<String, dynamic>> checkBudget(String category, String month) async {
    final r = await _dio.post('/budget/check', data: {'category': category, 'month': month});
    return r.data;
  }

  static Future<Map<String, dynamic>> getBudgetStatus({String? month}) async {
    final r = await _dio.get('/budget/status', queryParameters: {if (month != null) 'month': month});
    return r.data;
  }

  // ── STATS ──
  static Future<Map<String, dynamic>> getSummary({String? month}) async {
    final r = await _dio.get('/stats/summary', queryParameters: {if (month != null) 'month': month});
    return r.data;
  }

  static Future<List<dynamic>> getStatsByCategory({String? month}) async {
    final r = await _dio.get('/stats/by-category', queryParameters: {if (month != null) 'month': month});
    return r.data;
  }

  static Future<List<dynamic>> getMonthlyStats() async {
    final r = await _dio.get('/stats/monthly');
    return r.data;
  }
}
