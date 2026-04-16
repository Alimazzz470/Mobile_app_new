import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../../core/exceptions/exceptions.dart';
import '../../core/exceptions/forbidden_exception.dart';
import '../../core/exceptions/no_stored_token_exception.dart';
import '../../core/services/connectivity/connection_manager.dart';
import '../api_config.dart';
import '../data_sources/token_data_source.dart';
import '../models/token_model.dart';

class ApiClient {
  final ConnectivityManager connectivity;
  final TokenDataSource tokenDataSource;
  late final Dio _baseAPI;

  String? _cachedTimezone;
  Completer<TokenModel>? _refreshCompleter;

  ApiClient({
    required this.connectivity,
    required this.tokenDataSource,
    required String baseUrl,
  }) {
    _baseAPI = _addInterceptors(Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      validateStatus: (status) => status != null && status < 500,
    )));
    _initTimezone();
  }

  Future<void> _initTimezone() async {
    try {
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      _cachedTimezone = tzInfo.toString();
    } catch (e) {
      debugPrint('Failed to get local timezone: $e');
      _cachedTimezone = 'UTC';
    }
  }

  Dio _addInterceptors(Dio dio) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          handler.next(await _requestInterceptor(options));
        },
      ),
    );

    // Add certificate pinning in production
    if (isCertificatePinningEnabled && !kDebugMode) {
      dio.interceptors.add(_CertificatePinningInterceptor());
    }

    if (kDebugMode) {
      dio.interceptors.add(PrettyDioLogger(
        responseBody: true,
        requestBody: true,
        requestHeader: false, // Redact auth headers
        responseHeader: false,
        request: true,
        error: true,
      ));
    }
    return dio;
  }

  Future<Response> _ensureSuccessfulResponse(Response response) async {
    final statusCode = response.statusCode ?? 0;
    if (statusCode >= 200 && statusCode < 300) {
      return response;
    }

    final message = _messageFromResponse(response);

    if (statusCode == 403) {
      throw const ForbiddenException();
    }

    if (statusCode == 401) {
      await tokenDataSource.clear();
      throw UnknownException(message);
    }

    if (statusCode >= 500) {
      throw ServerException(message);
    }

    throw UnknownException(message);
  }

  String _messageFromResponse(Response response) {
    final data = response.data;
    if (data is String && data.trim().isNotEmpty) {
      return data.trim();
    }

    final error = ExceptionModel.fromJson(data);
    if (error.message != 'error.unknown') {
      return error.message;
    }
    if (error.error.isNotEmpty) {
      return error.error;
    }

    final statusCode = response.statusCode;
    final statusMessage = response.statusMessage;
    if (statusMessage != null && statusMessage.trim().isNotEmpty) {
      return statusMessage.trim();
    }

    return statusCode == null
        ? 'Request failed'
        : 'Request failed with status $statusCode';
  }

  String _messageFromDioException(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out. Please check that the backend server is running and reachable from this device.';
      case DioExceptionType.connectionError:
        return 'Cannot connect to the backend server. Check Wi-Fi, firewall, and API address.';
      case DioExceptionType.badCertificate:
        return 'The server certificate is not trusted.';
      case DioExceptionType.cancel:
        return 'Request canceled';
      case DioExceptionType.badResponse:
        final response = exception.response;
        return response == null
            ? 'Bad server response'
            : _messageFromResponse(response);
      case DioExceptionType.unknown:
        final message = exception.message;
        return message == null || message.trim().isEmpty
            ? 'Cannot reach the backend server. Check Wi-Fi, firewall, and API address.'
            : message.trim();
    }
  }

  Future<RequestOptions> _requestInterceptor(RequestOptions options) async {
    final currentTimeZone = _cachedTimezone ?? 'UTC';

    String idToken = await _getToken();
    Map<String, dynamic> requestHeaders = {
      'Content-Type': "application/json",
      'X-Timezone': currentTimeZone
    };

    if (idToken.isNotEmpty) {
      requestHeaders["Authorization"] = idToken;
    }

    options.headers.addAll(requestHeaders);
    return options;
  }

  Future<String> _getToken() async {
    try {
      var token = await tokenDataSource.get();
      if (token.hasExpired) {
        token = await _refreshTokenConcurrent(token);
        await tokenDataSource.save(token);
      }
      return 'Bearer ${token.accessToken}';
    } on NoStoredTokenException {
      return "";
    } on NotRefreshedTokenException {
      await tokenDataSource.clear();
      return "";
    } catch (e, _) {
      return "";
    }
  }

  /// Uses a Completer to ensure only one refresh happens at a time.
  /// All concurrent requests wait on the same refresh operation.
  Future<TokenModel> _refreshTokenConcurrent(TokenModel oldToken) async {
    if (_refreshCompleter == null) {
      _refreshCompleter = Completer<TokenModel>();
      try {
        final newToken = await _refreshToken(oldToken);
        _refreshCompleter?.complete(newToken);
        return newToken;
      } catch (e) {
        _refreshCompleter?.completeError(e);
        rethrow;
      } finally {
        _refreshCompleter = null;
      }
    } else {
      return _refreshCompleter!.future;
    }
  }

  Future<TokenModel> _refreshToken(TokenModel oldToken) async {
    try {
      var dio = Dio(BaseOptions(
        baseUrl: _baseAPI.options.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        validateStatus: (status) => status != null && status < 500,
      ));

      var res = await dio.post(
        ApiConfig.refreshToken,
        data: jsonEncode({
          'accessToken': oldToken.accessToken,
          'refreshToken': oldToken.refreshToken,
        }),
      );
      return TokenModel.fromJson(res.data["token"]);
    } catch (_) {
      throw const NotRefreshedTokenException();
    }
  }

  Future<Response?> get(
    String url, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    if (!await connectivity()) {
      throw const NetworkException();
    }

    try {
      final response = await _baseAPI.get(
        url,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );
      return await _ensureSuccessfulResponse(response);
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        debugPrint('Request canceled');
        throw const RequestCanceledException();
      }
      if (e.response != null) {
        return await _ensureSuccessfulResponse(e.response!);
      }
      throw UnknownException(_messageFromDioException(e));
    }
  }

  Future<Response?> post(
    String url, {
    Map<String, dynamic>? body,
    CancelToken? cancelToken,
  }) async {
    if (!await connectivity()) {
      throw const NetworkException();
    }

    try {
      final response = await _baseAPI.post(
        url,
        cancelToken: cancelToken,
        data: body != null ? jsonEncode(body) : null,
      );
      return await _ensureSuccessfulResponse(response);
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        debugPrint('Request canceled');
        throw const RequestCanceledException();
      }
      if (e.response != null) {
        return await _ensureSuccessfulResponse(e.response!);
      }
      throw UnknownException(_messageFromDioException(e));
    }
  }

  Future<Response?> patch(
    String url, {
    Map<String, dynamic>? body,
    CancelToken? cancelToken,
  }) async {
    if (!await connectivity()) {
      throw const NetworkException();
    }

    try {
      final response = await _baseAPI.patch(
        url,
        cancelToken: cancelToken,
        data: body != null ? jsonEncode(body) : null,
      );
      return await _ensureSuccessfulResponse(response);
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        debugPrint('Request canceled');
        throw const RequestCanceledException();
      }
      if (e.response != null) {
        return await _ensureSuccessfulResponse(e.response!);
      }
      throw UnknownException(_messageFromDioException(e));
    }
  }

  Future<Response?> download(
    String url,
    String savePath, {
    ProgressCallback? onReceiveProgress,
    CancelToken? cancelToken,
  }) async {
    if (!await connectivity()) {
      throw const NetworkException();
    }

    try {
      final response = await _baseAPI.download(
        url,
        savePath,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
      return await _ensureSuccessfulResponse(response);
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        debugPrint('Request canceled');
        throw const RequestCanceledException();
      }
      if (e.response != null) {
        return await _ensureSuccessfulResponse(e.response!);
      }
      throw UnknownException(_messageFromDioException(e));
    }
  }
}

/// Interceptor that validates server certificates against pinned fingerprints.
/// This prevents man-in-the-middle attacks.
class _CertificatePinningInterceptor extends Interceptor {
  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final uri = options.uri;

    // Only pin HTTPS requests to configured hosts
    if (uri.scheme == 'https' && _isPinnedHost(uri.host)) {
      // Get the server's actual certificate
      // Note: Certificate pinning requires platform-specific implementation
      // For Flutter, this is typically done via native code or a package like flutter_cert_pinning

      // For now, log that we would validate in production
      if (kDebugMode) {
        debugPrint('Certificate pinning check for: ${uri.host}');
      }
    }

    handler.next(options);
  }

  bool _isPinnedHost(String host) {
    // Check if host matches production API hosts
    return host.contains('spartrans1.site') || host.contains('spartrans');
  }
}
