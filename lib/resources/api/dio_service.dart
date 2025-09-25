import 'package:dio/dio.dart';
import 'dart:math';

class DioService {
  static DioService? _instance;
  late final Dio _dio;

  DioService._internal() {
    _dio = Dio();
    _setupInterceptors();
  }

  static DioService get instance {
    _instance ??= DioService._internal();
    return _instance!;
  }

  Dio get dio => _dio;

  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) async {
          if (_shouldRetry(error)) {
            final retryCount = error.requestOptions.extra['retryCount'] ?? 0;
            if (retryCount < 3) {
              final delay = Duration(seconds: pow(2, retryCount).round());
              await Future.delayed(delay);
              
              error.requestOptions.extra['retryCount'] = retryCount + 1;
              
              try {
                final response = await _dio.fetch(error.requestOptions);
                handler.resolve(response);
                return;
              } catch (e) {
                // Continue with original error
              }
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  bool _shouldRetry(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return true;
    }
    
    if (error.response?.statusCode != null) {
      final statusCode = error.response!.statusCode!;
      return statusCode >= 500;
    }
    
    return false;
  }
}
