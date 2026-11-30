import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_scan/core/utils/date_label.dart';
import 'package:fresh_scan/features/scan/data/datasources/scan_history_local_data_source.dart';
import 'package:fresh_scan/features/scan/data/models/scan_record_model.dart';
import 'package:fresh_scan/features/scan/data/repositories/scan_history_repository_impl.dart';
import 'package:fresh_scan/features/scan/domain/entities/scan_record.dart';
import 'package:fresh_scan/features/scan/domain/usecases/delete_scan.dart';
import 'package:fresh_scan/features/scan/domain/usecases/get_scan_history.dart';
import 'package:fresh_scan/features/scan/presentation/bloc/history_bloc.dart';
import 'package:fresh_scan/features/scan/presentation/bloc/history_event.dart';
import 'package:fresh_scan/features/scan/presentation/bloc/history_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

ScanRecord _record(String id, DateTime at, {String status = 'Segar'}) =>
    ScanRecord(
      id: id,
      fruitName: 'Apel',
      finalStatus: status,
      freshPercentage: 90,
      rottenPercentage: 10,
      firedRules: const ['R0-A', 'R2', 'R6'],
      scannedAt: at,
      darkSpotRatio: 3.2,
    );

void main() {
  group('scanTimeLabel', () {
    final now = DateTime(2026, 11, 30, 18);

    test('today, yesterday and older dates', () {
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
  });

  test('ScanRecordModel survives a JSON round trip', () {
    final model = ScanRecordModel.fromEntity(
      _record('1', DateTime(2026, 11, 30, 10)),
    );
    expect(ScanRecordModel.fromJson(model.toJson()), model);
  });

  group('ScanHistoryLocalDataSource', () {
    late ScanHistoryLocalDataSourceImpl source;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      source = ScanHistoryLocalDataSourceImpl(
        prefs: await SharedPreferences.getInstance(),
      );
    });

    test('saves newest first, per user, and deletes', () async {
      final older = ScanRecordModel.fromEntity(
        _record('a', DateTime(2026, 11, 29)),
      );
      final newer = ScanRecordModel.fromEntity(
        _record('b', DateTime(2026, 11, 30), status: 'Busuk'),
      );
      await source.saveScan('u1', older);
      await source.saveScan('u1', newer);

      expect((await source.getHistory('u1')).map((r) => r.id), ['b', 'a']);
      expect(await source.getHistory('u2'), isEmpty);

      await source.deleteScan('u1', 'b');
      expect((await source.getHistory('u1')).map((r) => r.id), ['a']);
    });

    test('keeps at most maxRecords entries', () async {
      final start = DateTime(2026, 1, 1);
      for (var i = 0; i < ScanHistoryLocalDataSourceImpl.maxRecords + 3; i++) {
        await source.saveScan(
          'u1',
          ScanRecordModel.fromEntity(
            _record('$i', start.add(Duration(minutes: i))),
          ),
        );
      }
      final history = await source.getHistory('u1');
      expect(history.length, ScanHistoryLocalDataSourceImpl.maxRecords);
      expect(
        history.first.id,
        '${ScanHistoryLocalDataSourceImpl.maxRecords + 2}',
      );
    });
  });

  group('HistoryBloc', () {
    test('Loading then Loaded, and Error for unreadable data', () async {
      SharedPreferences.setMockInitialValues({
        'scan_history_ok': '[]',
        'scan_history_broken': 'not json',
      });
      final repo = ScanHistoryRepositoryImpl(
        localDataSource: ScanHistoryLocalDataSourceImpl(
          prefs: await SharedPreferences.getInstance(),
        ),
      );
      final bloc = HistoryBloc(
        getScanHistory: GetScanHistory(repo),
        deleteScan: DeleteScan(repo),
      );

      final states = <HistoryState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(const HistoryRequested('ok'));
      await bloc.stream.firstWhere((s) => s is HistoryLoaded);
      bloc.add(const HistoryRequested('broken'));
      await bloc.stream.firstWhere((s) => s is HistoryError);

      expect(states, [
        isA<HistoryLoading>(),
        const HistoryLoaded([]),
        isA<HistoryLoading>(),
        isA<HistoryError>(),
      ]);
      await sub.cancel();
      await bloc.close();
    });
  });
}
