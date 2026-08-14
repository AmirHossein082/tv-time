import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import 'network_exceptions.dart';

class ApiClient {
  ApiClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConstants.tmdbBaseUrl,
                connectTimeout: const Duration(seconds: 20),
                receiveTimeout: const Duration(seconds: 20),
                headers: {
                  'Accept': 'application/json',
                  'Authorization': 'Bearer ${ApiConstants.tmdbAccessToken}',
                },
              ),
            ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // هم Bearer و هم api_key برای اطمینان
          options.queryParameters = {
            ...options.queryParameters,
            'api_key': ApiConstants.tmdbApiKey,
            'language': 'fa-IR',
          };
          handler.next(options);
        },
        onError: (error, handler) {
          handler.next(error);
        },
      ),
    );
  }

  final Dio _dio;

  Dio get dio => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get<T>(path, queryParameters: queryParameters);
    } on DioException catch (error) {
      throw _mapDioError(error);
    }
  }

  NetworkException _mapDioError(DioException error) {
    if (error.error is NetworkException) {
      return error.error! as NetworkException;
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NoInternetException();
      default:
        break;
    }

    final statusCode = error.response?.statusCode;
    if (statusCode == 401) {
      return const InvalidApiKeyException();
    }
    if (statusCode == 404) return const NotFoundException();
    if (statusCode == 503) return const ServiceUnavailableException();
    return ServerException(
      error.response?.data?.toString() ??
          error.message ??
          'خطای ناشناخته رخ داد.',
    );
  }
}
