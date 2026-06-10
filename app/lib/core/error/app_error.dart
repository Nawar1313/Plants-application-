import 'package:dio/dio.dart';

sealed class AppError {
  const AppError();
}

final class NetworkError extends AppError {
  const NetworkError();
}

final class ServerError extends AppError {
  const ServerError({required this.code, required this.message, this.messageAr});
  final String code;
  final String message;
  final String? messageAr;
}

final class UnknownError extends AppError {
  const UnknownError(this.cause);
  final Object cause;
}

AppError mapDioError(DioException e) {
  if (e.type == DioExceptionType.connectionError ||
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout) {
    return const NetworkError();
  }
  final data = e.response?.data;
  if (data is Map<String, dynamic>) {
    return ServerError(
      code: data['code'] as String? ?? 'unknown',
      message: data['message'] as String? ?? 'Something went wrong',
      messageAr: data['message_ar'] as String?,
    );
  }
  return UnknownError(e);
}
