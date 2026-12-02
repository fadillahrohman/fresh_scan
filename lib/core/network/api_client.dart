import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../error/exceptions.dart';

Dio createApiClient({String? baseUrl}) {
  return Dio(
    BaseOptions(
      baseUrl: baseUrl ?? apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      responseType: ResponseType.json,
    ),
  );
}

/// Runs [request] and turns any network or HTTP error into a
/// [ServerException] with a message that can be shown to the user.
Future<T> guardedRequest<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (e) {
    throw ServerException(_messageFor(e));
  } on FormatException {
    throw const ServerException('Respons server tidak dapat dibaca.');
  } on TypeError {
    throw const ServerException('Respons server tidak sesuai format.');
  }
}

/// The `data` field of a `{"status": "success", "data": ...}` response.
dynamic unwrapData(Response<dynamic> response) {
  final body = response.data;
  if (body is Map && body.containsKey('data')) return body['data'];
  throw const ServerException('Respons server tidak sesuai format.');
}

String _messageFor(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return 'Server terlalu lama merespons. Coba lagi sebentar.';
    case DioExceptionType.connectionError:
      return 'Tidak dapat terhubung ke server. Pastikan internet aktif '
          'dan server sedang berjalan.';
    case DioExceptionType.cancel:
      return 'Permintaan dibatalkan.';
    case DioExceptionType.badCertificate:
      return 'Sertifikat server tidak valid.';
    default:
      final body = e.response?.data;
      if (body is Map && body['message'] is String) {
        return body['message'] as String;
      }
      final code = e.response?.statusCode;
      return code == null
          ? 'Terjadi kesalahan jaringan.'
          : 'Server mengalami kesalahan ($code).';
  }
}
