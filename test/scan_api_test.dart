import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_scan/core/error/exceptions.dart';
import 'package:fresh_scan/core/network/api_client.dart';
import 'package:fresh_scan/core/utils/date_label.dart';
import 'package:fresh_scan/features/scan/data/datasources/scan_remote_data_source.dart';
import 'package:fresh_scan/features/scan/data/models/scan_record_model.dart';
import 'package:fresh_scan/features/scan/data/models/scan_result_model.dart';
import 'package:fresh_scan/features/scan/data/repositories/scan_history_repository_impl.dart';
import 'package:fresh_scan/features/scan/domain/usecases/delete_scan.dart';
import 'package:fresh_scan/features/scan/domain/usecases/get_scan_history.dart';
import 'package:fresh_scan/features/scan/presentation/bloc/history_bloc.dart';
import 'package:fresh_scan/features/scan/presentation/bloc/history_event.dart';
import 'package:fresh_scan/features/scan/presentation/bloc/history_state.dart';

import 'helpers/fakes.dart';

/// Answers Dio requests without a network.
class FakeAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  FakeAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    // Read the body like a real adapter, which also closes an uploaded file.
    await requestStream?.drain<void>();
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonBody(Object body, [int status = 200]) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

(ScanRemoteDataSourceImpl, FakeAdapter) remoteWith(
  Future<ResponseBody> Function(RequestOptions options) handler,
) {
  final dio = createApiClient(baseUrl: 'http://server.test/api');
  final adapter = FakeAdapter(handler);
  dio.httpClientAdapter = adapter;
  return (ScanRemoteDataSourceImpl(dio: dio), adapter);
}

void main() {
  test('scanTimeLabel: today, yesterday and older dates', () {
    final now = DateTime(2026, 11, 30, 18);
    expect(
      scanTimeLabel(DateTime(2026, 11, 30, 14, 5), now: now),
      'Hari ini, 14:05',
    );
    expect(
      scanTimeLabel(DateTime(2026, 11, 29, 9, 30), now: now),
      'Kemarin, 09:30',
    );
    expect(
      scanTimeLabel(DateTime(2026, 8, 3, 7, 0), now: now),
      '3 Agu 2026, 07:00',
    );
  });

  group('JSON from the backend', () {
    test('classify result', () {
      final result = ScanResultModel.fromJson(classifyJson());
      expect(result.fruitName, 'Apel');
      expect(result.finalStatus, 'Segar');
      expect(result.svmConfidence, 95);
      expect(result.rfConfidence, 91);
      expect(result.statusRule?.code, 'R2');
      expect(result.freshTraits, 'Kulit kencang dan mulus.');
      expect(result.requiresRetake, isFalse);
    });

    test('retake result keeps the deciding rule', () {
      final result = ScanResultModel.fromJson(
        classifyJson(
          status: 'Tidak pasti',
          retake: true,
          rules: [
            {'code': 'R0-B', 'description': 'SVM dan RF berbeda.'},
          ],
        ),
      );
      expect(result.requiresRetake, isTrue);
      expect(result.statusRule?.description, 'SVM dan RF berbeda.');
    });

    test('history record', () {
      final record = ScanRecordModel.fromJson(historyJson());
      expect(record.id, '7');
      expect(record.fruitName, 'Pisang');
      expect(record.firedRules, ['R0-A', 'R5', 'R8']);
      expect(record.reason, 'Model memprediksi buah busuk.');
      expect(record.svmConfidence, 99);
      expect(record.storageTips, 'Simpan di suhu ruang.');
      expect(
        record.scannedAt,
        DateTime.parse('2026-12-01T15:23:18.198453Z').toLocal(),
      );
    });
  });

  group('ScanRemoteDataSource', () {
    test('classify uploads the photo as multipart "image"', () async {
      final dir = await Directory.systemTemp.createTemp('fresh_scan_test');
      final photo = File('${dir.path}/apel.jpg')..writeAsBytesSync([1, 2, 3]);
      final (remote, adapter) = remoteWith(
        (_) async => jsonBody({'status': 'success', 'data': classifyJson()}),
      );

      final result = await remote.classify(photo.path);

      expect(result.scanToken, '4d27e6c9e36b4df687dda53ac94b18fd');
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.uri.toString(), 'http://server.test/api/classify');
      final form = request.data as FormData;
      expect(form.files.single.key, 'image');
      expect(form.files.single.value.filename, 'apel.jpg');
      await dir.delete(recursive: true);
    });

    test(
      'history, save, delete and feedback hit the right endpoints',
      () async {
        final (remote, adapter) = remoteWith(
          (options) async => jsonBody({
            'status': 'success',
            'data': switch (options.method) {
              'GET' => [historyJson()],
              'POST' when options.path == '/history' => historyJson(id: 8),
              _ => {'id': 1},
            },
          }, options.method == 'POST' ? 201 : 200),
        );

        expect((await remote.getHistory('u1')).single.id, '7');
        expect((await remote.saveScan('u1', 'tok')).id, '8');
        await remote.deleteScan('u1', '8');
        await remote.sendFeedback(
          userId: 'u1',
          scanId: '8',
          correctStatus: 'busuk',
          correctFruit: 'jeruk',
        );

        final [get, save, delete, feedback] = adapter.requests;
        expect(get.uri.queryParameters, {'user_id': 'u1', 'limit': '100'});
        expect(save.data, {'user_id': 'u1', 'scan_token': 'tok'});
        expect(delete.method, 'DELETE');
        expect(delete.uri.path, '/api/history/8');
        expect(feedback.data, {
          'scan_id': 8,
          'user_id': 'u1',
          'correct_status': 'busuk',
          'correct_fruit': 'jeruk',
        });
      },
    );

    test('shows the server message of an error response', () async {
      final (remote, _) = remoteWith(
        (_) async => jsonBody({
          'status': 'error',
          'message': 'Hasil scan tidak ditemukan atau sudah kedaluwarsa.',
        }, 404),
      );
      await expectLater(
        remote.saveScan('u1', 'old'),
        throwsA(
          isA<ServerException>().having(
            (e) => e.message,
            'message',
            'Hasil scan tidak ditemukan atau sudah kedaluwarsa.',
          ),
        ),
      );
    });

    test('explains a connection error', () async {
      final (remote, _) = remoteWith(
        (options) async => throw DioException.connectionError(
          requestOptions: options,
          reason: 'refused',
        ),
      );
      await expectLater(
        remote.getHistory('u1'),
        throwsA(
          isA<ServerException>().having(
            (e) => e.message,
            'message',
            startsWith('Tidak dapat terhubung ke server'),
          ),
        ),
      );
    });
  });

  test(
    'HistoryBloc: Loading then Loaded, and Error when the server fails',
    () async {
      final remote = FakeScanRemoteDataSource();
      final repo = ScanHistoryRepositoryImpl(remoteDataSource: remote);
      final bloc = HistoryBloc(
        getScanHistory: GetScanHistory(repo),
        deleteScan: DeleteScan(repo),
      );
      final states = <HistoryState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(const HistoryRequested('u1'));
      await bloc.stream.firstWhere((s) => s is HistoryLoaded);
      remote.historyError = 'Server mati';
      bloc.add(const HistoryRequested('u1'));
      await bloc.stream.firstWhere((s) => s is HistoryError);

      expect(states, [
        isA<HistoryLoading>(),
        const HistoryLoaded([]),
        isA<HistoryLoading>(),
        const HistoryError('Server mati'),
      ]);
      await sub.cancel();
      await bloc.close();
    },
  );
}
