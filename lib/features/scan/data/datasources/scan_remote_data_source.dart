import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../../../../core/network/api_client.dart';
import '../models/scan_record_model.dart';
import '../models/scan_result_model.dart';

/// Calls the Flask backend. Every method throws ServerException on failure.
abstract class ScanRemoteDataSource {
  /// `POST /api/classify` with the photo at [imagePath].
  Future<ScanResultModel> classify(String imagePath);

  /// `GET /api/history`, newest first.
  Future<List<ScanRecordModel>> getHistory(String userId);

  /// `POST /api/history`: saves the classify result behind [scanToken].
  Future<ScanRecordModel> saveScan(String userId, String scanToken);

  /// `DELETE /api/history/<id>`.
  Future<void> deleteScan(String userId, String scanId);

  /// `POST /api/feedback`. [correctStatus] is `segar`, `kurang_segar` or
  /// `busuk`; [correctFruit] is `apel`, `jeruk` or `pisang`.
  Future<void> sendFeedback({
    required String userId,
    required String scanId,
    required String correctStatus,
    String? correctFruit,
    String? notes,
  });
}

class ScanRemoteDataSourceImpl implements ScanRemoteDataSource {
  final Dio dio;

  ScanRemoteDataSourceImpl({required this.dio});

  @override
  Future<ScanResultModel> classify(String imagePath) {
    return guardedRequest(() async {
      // XFile reads a file path on the phone and a blob URL in the browser.
      final bytes = await XFile(imagePath).readAsBytes();
      final name = imagePath.split(RegExp(r'[\\/]')).last;
      final form = FormData.fromMap({
        'image': MultipartFile.fromBytes(
          bytes,
          filename: name.contains('.') ? name : 'photo.jpg',
        ),
      });
      final response = await dio.post<dynamic>('/classify', data: form);
      return ScanResultModel.fromJson(
        unwrapData(response) as Map<String, dynamic>,
      );
    });
  }

  @override
  Future<List<ScanRecordModel>> getHistory(String userId) {
    return guardedRequest(() async {
      final response = await dio.get<dynamic>(
        '/history',
        queryParameters: {'user_id': userId, 'limit': 100},
      );
      return [
        for (final item in unwrapData(response) as List)
          ScanRecordModel.fromJson(item as Map<String, dynamic>),
      ];
    });
  }

  @override
  Future<ScanRecordModel> saveScan(String userId, String scanToken) {
    return guardedRequest(() async {
      final response = await dio.post<dynamic>(
        '/history',
        data: {'user_id': userId, 'scan_token': scanToken},
      );
      return ScanRecordModel.fromJson(
        unwrapData(response) as Map<String, dynamic>,
      );
    });
  }

  @override
  Future<void> deleteScan(String userId, String scanId) {
    return guardedRequest(() async {
      await dio.delete<dynamic>(
        '/history/$scanId',
        queryParameters: {'user_id': userId},
      );
    });
  }

  @override
  Future<void> sendFeedback({
    required String userId,
    required String scanId,
    required String correctStatus,
    String? correctFruit,
    String? notes,
  }) {
    return guardedRequest(() async {
      await dio.post<dynamic>(
        '/feedback',
        data: {
          'scan_id': int.parse(scanId),
          'user_id': userId,
          'correct_status': correctStatus,
          'correct_fruit': ?correctFruit,
          'notes': ?notes,
        },
      );
    });
  }
}
