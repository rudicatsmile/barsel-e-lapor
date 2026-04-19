import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:e_bayar_mobile/core/services/storage_service.dart';
import 'package:e_bayar_mobile/data/providers/api_provider.dart';

class _TestStorageService extends StorageService {
  String? _accessToken;
  String? _refreshToken;

  @override
  Future<void> writeToken(String token) async {
    _accessToken = token;
  }

  @override
  Future<String?> readToken() async {
    return _accessToken;
  }

  @override
  Future<void> removeToken() async {
    _accessToken = null;
  }

  @override
  Future<void> writeRefreshToken(String token) async {
    _refreshToken = token;
  }

  @override
  Future<String?> readRefreshToken() async {
    return _refreshToken;
  }

  @override
  Future<void> removeRefreshToken() async {
    _refreshToken = null;
  }

  @override
  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
  }
}

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options, String body)
      _handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = <int>[];
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        bytes.addAll(chunk);
      }
    }
    final body = bytes.isEmpty ? '' : utf8.decode(bytes);
    return _handler(options, body);
  }
}

void main() {
  setUp(() {
    Get.reset();
    Get.testMode = true;
  });

  test('auto refresh token lalu retry request sukses', () async {
    final storage = _TestStorageService();
    await storage.writeToken('old_access');
    await storage.writeRefreshToken('good_refresh');

    Get.put<StorageService>(storage);

    var refreshCalls = 0;
    var protectedCalls = 0;

    final dio = Dio(BaseOptions(baseUrl: 'http://example.test'));
    dio.httpClientAdapter = _FakeAdapter((options, body) async {
      if (options.path.endsWith('/refresh_token.php')) {
        refreshCalls += 1;
        final data = body.isEmpty ? {} : jsonDecode(body) as Map<String, dynamic>;
        if (data['refresh_token'] != 'good_refresh') {
          return ResponseBody.fromString(
            jsonEncode({'success': false}),
            401,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType]
            },
          );
        }
        return ResponseBody.fromString(
          jsonEncode({
            'success': true,
            'data': {
              'access_token': 'new_access',
              'refresh_token': 'new_refresh',
              'token_type': 'Bearer',
              'expires_in': 3600,
            }
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType]
          },
        );
      }

      if (options.path.endsWith('/protected')) {
        protectedCalls += 1;
        final auth = options.headers['Authorization'] as String?;
        if (auth == null || auth == 'Bearer old_access') {
          return ResponseBody.fromString(
            jsonEncode({'success': false, 'message': 'Unauthorized'}),
            401,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType]
            },
          );
        }
        return ResponseBody.fromString(
          jsonEncode({'success': true, 'payload': 'ok'}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType]
          },
        );
      }

      return ResponseBody.fromString(
        jsonEncode({'success': false}),
        404,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
      );
    });

    final apiProvider = ApiProvider(dio: dio);
    Get.put<ApiProvider>(apiProvider);

    final response = await dio.get('/protected');

    expect(response.statusCode, 200);
    expect(response.data['payload'], 'ok');
    expect(refreshCalls, 1);
    expect(protectedCalls, 2);
    expect(await storage.readToken(), 'new_access');
    expect(await storage.readRefreshToken(), 'new_refresh');
  });

  test('refresh token invalid menghapus token dan melempar 401', () async {
    final storage = _TestStorageService();
    await storage.writeToken('old_access');
    await storage.writeRefreshToken('expired_refresh');

    Get.put<StorageService>(storage);

    final dio = Dio(BaseOptions(baseUrl: 'http://example.test'));
    dio.httpClientAdapter = _FakeAdapter((options, body) async {
      if (options.path.endsWith('/refresh_token.php')) {
        return ResponseBody.fromString(
          jsonEncode({'success': false, 'message': 'Invalid refresh'}),
          401,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType]
          },
        );
      }

      if (options.path.endsWith('/protected')) {
        return ResponseBody.fromString(
          jsonEncode({'success': false, 'message': 'Unauthorized'}),
          401,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType]
          },
        );
      }

      return ResponseBody.fromString(
        jsonEncode({'success': false}),
        404,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
      );
    });

    final apiProvider = ApiProvider(dio: dio);
    Get.put<ApiProvider>(apiProvider);

    try {
      await dio.get('/protected');
      fail('expected DioException');
    } on DioException catch (e) {
      expect(e.response?.statusCode, 401);
    }

    expect(await storage.readToken(), isNull);
    expect(await storage.readRefreshToken(), isNull);
  });
}
