import 'package:dio/dio.dart';

import '../storage/token_store.dart';
import 'api_exception.dart';

/// 登录失效回调，由 App 层设置：清 token、跳登录、提示
void Function(String message)? onUnauthorized;

/// 全局网络客户端。
/// 统一带 token、统一解包 code/message/data、统一处理 401。
class ApiClient {
  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: 'http://81.71.150.152:4096/admin',
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = TokenStore.token;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          if (error.response?.statusCode == 401) {
            TokenStore.clear();
            onUnauthorized?.call('登录已过期，请重新登录');
            handler.reject(DioException(
              requestOptions: error.requestOptions,
              error: UnauthorizedException(),
              type: error.type,
            ));
            return;
          }
          handler.next(error);
        },
      ),
    );
  }

  late final Dio _dio;

  Dio get raw => _dio;

  void setBaseUrl(String url) {
    _dio.options.baseUrl = url;
  }

  Future<T> get<T>(String path, {Map<String, dynamic>? query, T Function(dynamic)? parser}) async {
    final res = await _dio.get(path, queryParameters: query);
    return _unwrap<T>(res.data, parser);
  }

  Future<T> post<T>(String path, {Map<String, dynamic>? data, T Function(dynamic)? parser}) async {
    final res = await _dio.post(path, data: data);
    return _unwrap<T>(res.data, parser);
  }

  T _unwrap<T>(dynamic body, T Function(dynamic)? parser) {
    if (body is! Map) {
      throw ApiException('返回数据格式不正确');
    }
    final code = body['code'];
    if (code != 0) {
      final message = (body['message'] ?? '请求失败').toString();
      if (code == 401 || code == 61 || code == 10010) {
        // 401 / 未登录或登录失效 / 账号被踢下线
        TokenStore.clear();
        onUnauthorized?.call(message);
        throw UnauthorizedException(message);
      }
      throw ApiException(message, code: code is int ? code : -1);
    }
    final data = body['data'];
    if (parser != null) return parser(data);
    return data as T;
  }
}

final apiClient = ApiClient();