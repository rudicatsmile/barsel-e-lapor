import 'dart:async';
import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;
import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/storage_service.dart';

class ApiProvider {
  static const String baseUrl = String.fromEnvironment('API_BASE_URL',
      defaultValue: AppConstants.baseUrl);

  late final Dio _dio;

  Completer<void>? _refreshCompleter;
  int _refreshFailureCount = 0;
  DateTime? _lastRefreshAttemptAt;

  ApiProvider({Dio? dio}) {
    _dio = dio ??
        Dio(BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final skipAuth = options.extra['skipAuth'] == true;
        try {
          if (!skipAuth && Get.isRegistered<StorageService>()) {
            final storage = Get.find<StorageService>();
            final token = await storage.readToken();
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
        } catch (e) {}
        return handler.next(options);
      },
      onResponse: (response, handler) {
        return handler.next(response);
      },
      onError: (DioException e, handler) async {
        final statusCode = e.response?.statusCode;
        final requestOptions = e.requestOptions;

        final isUnauthorized = statusCode == 401;
        final isRetry = requestOptions.extra['__isRetry'] == true;
        final skipAuth = requestOptions.extra['skipAuth'] == true;
        final path = requestOptions.path;
        final isAuthEndpoint =
            path.endsWith('/login.php') || path.endsWith('/refresh_token.php');

        if (!isUnauthorized || isRetry || skipAuth || isAuthEndpoint) {
          return handler.next(e);
        }

        try {
          await _refreshAccessTokenWithBackoff();
          final storage = Get.find<StorageService>();
          final newToken = await storage.readToken();

          final retryOptions = requestOptions.copyWith(
            headers: {
              ...requestOptions.headers,
              if (newToken != null) 'Authorization': 'Bearer $newToken',
            },
            extra: {
              ...requestOptions.extra,
              '__isRetry': true,
            },
          );

          final response = await _dio.fetch(retryOptions);
          return handler.resolve(response);
        } catch (_) {
          await _handleRefreshTokenExpired();
          return handler.next(e);
        }
      },
    ));

    _dio.interceptors.add(LogInterceptor(
      requestHeader: false,
      requestBody: true,
      responseHeader: false,
      responseBody: true,
    ));
  }

  Future<Response> refreshAccessToken(String refreshToken) async {
    return await _dio.post(
      '/refresh_token.php',
      data: {'refresh_token': refreshToken},
      options: Options(extra: {'skipAuth': true}),
    );
  }

  Future<void> _refreshAccessTokenWithBackoff() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    _refreshCompleter = Completer<void>();
    _refreshCompleter!.future.catchError((_) {});

    try {
      final now = DateTime.now();
      final backoffMs =
          (500 * (1 << _refreshFailureCount)).clamp(500, 8000) as int;
      final lastAttempt = _lastRefreshAttemptAt;
      if (lastAttempt != null) {
        final elapsed = now.difference(lastAttempt).inMilliseconds;
        if (elapsed < backoffMs) {
          await Future.delayed(Duration(milliseconds: backoffMs - elapsed));
        }
      }
      _lastRefreshAttemptAt = DateTime.now();

      final storage = Get.find<StorageService>();
      final refreshToken = await storage.readRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        throw StateError('Missing refresh token');
      }

      final response = await refreshAccessToken(refreshToken);
      final data = response.data is Map ? response.data['data'] : null;
      final accessToken = data?['access_token'];
      final newRefreshToken = data?['refresh_token'];

      if (accessToken is String && accessToken.isNotEmpty) {
        await storage.writeToken(accessToken);
      } else {
        throw StateError('Refresh did not return access_token');
      }

      if (newRefreshToken is String && newRefreshToken.isNotEmpty) {
        await storage.writeRefreshToken(newRefreshToken);
      }

      _refreshFailureCount = 0;
      _refreshCompleter?.complete();
    } catch (e) {
      _refreshFailureCount = (_refreshFailureCount + 1).clamp(0, 5);
      _refreshCompleter?.completeError(e);
      rethrow;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<void> _handleRefreshTokenExpired() async {
    if (Get.isRegistered<StorageService>()) {
      await Get.find<StorageService>().clear();
    }
    try {
      if (Get.currentRoute != AppRoutes.login) {
        Get.offAllNamed(AppRoutes.login);
      }
    } catch (_) {}
  }

  Future<Response> login(
      String username, String password, bool rememberMe) async {
    return await _dio.post('/login.php', data: {
      'username': username,
      'password': password,
      'remember_me': rememberMe,
    });
  }

  // Example method for fetching user profile
  Future<Response> getProfile() async {
    // Assuming there is a profile endpoint
    return await _dio.get('/profile.php');
  }

  Future<Response> getPrograms({
    int page = 1,
    int limit = 20,
    String search = '',
    String? year,
    String? kdunit,
  }) async {
    final params = {
      'page': page,
      'limit': limit,
      'search': search,
      'year': year ?? DateTime.now().year.toString(),
    };

    if (kdunit != null && kdunit.isNotEmpty) {
      params['kdunit'] = kdunit;
    }

    return await _dio.get('/program.php', queryParameters: params);
  }

  Future<Response> getUnitKerja({
    int page = 1,
    int limit = 20,
    String search = '',
    CancelToken? cancelToken,
  }) async {
    return await _dio.get(
      '/units_admin.php',
      queryParameters: {
        'page': page,
        'limit': limit,
        'search': search,
      },
      cancelToken: cancelToken,
    );
  }

  Future<Response> getJenisSppSpm({
    int page = 1,
    int limit = 20,
    String search = '',
    CancelToken? cancelToken,
  }) async {
    return await _dio.get(
      '/jenis_sppspm.php',
      queryParameters: {
        'page': page,
        'limit': limit,
        'search': search,
      },
      cancelToken: cancelToken,
    );
  }

  Future<Response> getUnits(
      {String search = '', int limit = 20, CancelToken? cancelToken}) async {
    return await _dio.get('/units.php',
        queryParameters: {
          'search': search,
          'limit': limit,
        },
        cancelToken: cancelToken);
  }

  Future<Response> getKegiatan({
    int page = 1,
    int limit = 20,
    String search = '',
    String? year,
    String? kdprogram,
  }) async {
    return await _dio.get('/kegiatan.php', queryParameters: {
      'page': page,
      'limit': limit,
      'search': search,
      'year': year ?? DateTime.now().year.toString(),
      'kdprogram': kdprogram,
    });
  }

  Future<Response> getSyaratKelengkapan({
    int page = 1,
    int limit = 10,
    String search = '',
    String kodeJenis = 'S01',
    CancelToken? cancelToken,
  }) async {
    return await _dio.get('/syarat_kelengkapan.php',
        queryParameters: {
          'page': page,
          'limit': limit,
          'search': search,
          'kode_jenis': kodeJenis,
        },
        cancelToken: cancelToken);
  }

  Future<Response> getRealisasiApbdFilters({
    CancelToken? cancelToken,
  }) async {
    return await _dio.get(
      '/realisasi_apbd_filters.php',
      cancelToken: cancelToken,
    );
  }

  Future<Response> getRealisasiApbd({
    required String tahun,
    required String periode,
    int page = 1,
    int limit = 20,
    CancelToken? cancelToken,
  }) async {
    return await _dio.get(
      '/realisasi_apbd.php',
      queryParameters: {
        'tahun': tahun,
        'periode': periode,
        'page': page,
        'limit': limit,
      },
      cancelToken: cancelToken,
    );
  }

  Future<Response> getRealisasiBelanja({
    required String tahun,
    required String periode,
    int page = 1,
    int limit = 40,
    CancelToken? cancelToken,
  }) async {
    return await _dio.get(
      '/realisasi_belanja.php',
      queryParameters: {
        'tahun': tahun,
        'periode': periode,
        'page': page,
        'limit': limit,
      },
      cancelToken: cancelToken,
    );
  }

  Future<Response> getRealisasiApbdDetail({
    required String kdunit,
    required String tahun,
    required String periode,
    CancelToken? cancelToken,
  }) async {
    return await _dio.get(
      '/get_apbd_detail.php',
      queryParameters: {
        'kdunit': kdunit,
        'tahun': tahun,
        'periode': periode,
      },
      cancelToken: cancelToken,
    );
  }

  Future<Response> getRealisasiBelanjaDetail({
    required String kdunit,
    required String tahun,
    required String periode,
    CancelToken? cancelToken,
  }) async {
    return await _dio.get(
      '/get_belanja_detail.php',
      queryParameters: {
        'kdunit': kdunit,
        'tahun': tahun,
        'periode': periode,
      },
      cancelToken: cancelToken,
    );
  }
}
