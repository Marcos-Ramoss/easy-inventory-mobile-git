import 'package:dio/dio.dart';

/// Exceção de domínio amigável para erros retornados pela API ou rede.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.code,
  });

  final String message;
  final int? statusCode;
  final String? code;

  factory ApiException.fromDioException(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return const ApiException(
        message: 'O servidor demorou para responder. Se estiver iniciando na nuvem, tente novamente em alguns segundos.',
      );
    }

    if (error.type == DioExceptionType.connectionError) {
      return const ApiException(
        message: 'Sem conexão com o servidor. Verifique sua internet.',
      );
    }

    final response = error.response;
    final data = response?.data;
    if (data is Map<String, dynamic>) {
      final apiMessage = data['message']?.toString();
      final apiCode = data['code']?.toString();
      if (apiMessage != null && apiMessage.trim().isNotEmpty) {
        return ApiException(
          message: apiMessage,
          statusCode: response?.statusCode,
          code: apiCode,
        );
      }
    }

    if (response?.statusCode == 401) {
      return const ApiException(
        message: 'Sessão expirada ou credenciais inválidas.',
        statusCode: 401,
      );
    }

    if (response?.statusCode == 403) {
      return const ApiException(
        message: 'Você não tem permissão para esta operação.',
        statusCode: 403,
      );
    }

    return ApiException(
      message: 'Erro inesperado ao comunicar com o servidor.',
      statusCode: response?.statusCode,
    );
  }

  @override
  String toString() => message;
}
