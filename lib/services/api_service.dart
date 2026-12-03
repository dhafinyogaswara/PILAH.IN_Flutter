import 'dart:async';
import 'dart:convert';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:path_provider/path_provider.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.0.185/pilahin/api';

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  Dio? _dio;
  bool _initialized = false;

  Future<Dio> get client async {
    if (!_initialized || _dio == null) {
      final dir = await getApplicationDocumentsDirectory();
      final jar = PersistCookieJar(storage: FileStorage('${dir.path}/.cookies/'));
      final dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
          responseType: ResponseType.plain,
        ),
      );
      dio.interceptors.add(CookieManager(jar));
      _dio = dio;
      _initialized = true;
    }
    return _dio!;
  }

  Map<String, dynamic> _parse(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is String && raw.trim().isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    }
    return {'status': 'error', 'message': 'Format respons server tidak valid'};
  }

  Future login({required String email, required String password}) async {
    final dio = await client;
    final res = await dio.post(
      '/auth.php',
      queryParameters: {'action': 'login'},
      data: {'email': email, 'password': password},
    );
    return _parse(res.data);
  }

  Future register({
    required String nama,
    required String email,
    required String password,
  }) async {
    final dio = await client;
    final res = await dio.post(
      '/auth.php',
      queryParameters: {'action': 'register'},
      data: {'nama': nama, 'email': email, 'password': password},
    );
    return _parse(res.data);
  }

  Future checkSession() async {
    final dio = await client;
    final res = await dio.get('/auth.php', queryParameters: {'action': 'check'});
    return _parse(res.data);
  }

  Future updateProfile({required String nama, String? fotoProfil}) async {
    final dio = await client;
    final body = {'nama': nama};
    if (fotoProfil != null) body['foto_profil'] = fotoProfil;
    final res = await dio.post(
      '/auth.php',
      queryParameters: {'action': 'update_profile'},
      data: body,
    );
    return _parse(res.data);
  }

  Future logout() async {
    final dio = await client;
    final res = await dio.post('/auth.php', queryParameters: {'action': 'logout'});
    return _parse(res.data);
  }

  Future getAllUserData() async {
    final dio = await client;
    final res = await dio.get('/user_data.php', queryParameters: {'action': 'get_all'});
    return _parse(res.data);
  }

  Future addHistory(String keyword) async {
    final dio = await client;
    final res = await dio.post(
      '/user_data.php',
      queryParameters: {'action': 'add_history'},
      data: {'keyword': keyword},
    );
    return _parse(res.data);
  }

  Future deleteHistory({String keyword = 'ALL'}) async {
    final dio = await client;
    final res = await dio.post(
      '/user_data.php',
      queryParameters: {'action': 'delete_history'},
      data: {'keyword': keyword},
    );
    return _parse(res.data);
  }

  Future toggleFavorite(String wasteName) async {
    final dio = await client;
    final res = await dio.post(
      '/user_data.php',
      queryParameters: {'action': 'toggle_favorite'},
      data: {'waste_name': wasteName},
    );
    return _parse(res.data);
  }

  Future addSorting({required String wasteName, required String actionType}) async {
    final dio = await client;
    final res = await dio.post(
      '/user_data.php',
      queryParameters: {'action': 'add_sorting'},
      data: {'waste_name': wasteName, 'action_type': actionType},
    );
    return _parse(res.data);
  }

  Future saveQuiz({required int level, required int score}) async {
    final dio = await client;
    final res = await dio.post(
      '/user_data.php',
      queryParameters: {'action': 'save_quiz'},
      data: {'level': level, 'score': score},
    );
    return _parse(res.data);
  }

  Future getWasteItems() async {
    final dio = await client;
    final res = await dio.get('/master_data.php', queryParameters: {'action': 'get_waste'});
    return _parse(res.data);
  }

  Future getQuizQuestions({int level = 0}) async {
    final dio = await client;
    final params = {'action': 'get_quiz'};
    if (level > 0) params['level'] = level.toString();
    final res = await dio.get('/master_data.php', queryParameters: params);
    return _parse(res.data);
  }

  Future getNotifications() async {
    final dio = await client;
    final res = await dio.get('/notifications.php', queryParameters: {'action': 'get'});
    return _parse(res.data);
  }
}