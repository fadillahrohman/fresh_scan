import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/exceptions.dart';
import '../models/scan_record_model.dart';

/// Keeps scan history on the device until the backend's `/api/history`
/// is ready. Records are stored per user as JSON in SharedPreferences, and
/// each photo is copied out of the temporary camera cache, which Android
/// may clear at any time.
abstract class ScanHistoryLocalDataSource {
  Future<List<ScanRecordModel>> getHistory(String userId);
  Future<ScanRecordModel> saveScan(String userId, ScanRecordModel record);
  Future<void> deleteScan(String userId, String recordId);
}

class ScanHistoryLocalDataSourceImpl implements ScanHistoryLocalDataSource {
  final SharedPreferences prefs;

  /// Keeps the history list from growing without limit.
  static const int maxRecords = 50;

  ScanHistoryLocalDataSourceImpl({required this.prefs});

  String _key(String userId) => 'scan_history_$userId';

  @override
  Future<List<ScanRecordModel>> getHistory(String userId) async {
    final raw = prefs.getString(_key(userId));
    if (raw == null || raw.isEmpty) return [];

    final List<dynamic> decoded;
    try {
      decoded = jsonDecode(raw) as List<dynamic>;
    } catch (_) {
      throw const CacheException('Data riwayat rusak dan tidak dapat dibaca.');
    }

    final records = <ScanRecordModel>[];
    for (final item in decoded) {
      try {
        records.add(ScanRecordModel.fromJson(item as Map<String, dynamic>));
      } catch (_) {
        // Skip a single broken entry instead of hiding the whole history.
      }
    }
    records.sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
    return records;
  }

  @override
  Future<ScanRecordModel> saveScan(
    String userId,
    ScanRecordModel record,
  ) async {
    try {
      final stored = ScanRecordModel.fromEntity(
        record.copyWith(imagePath: await _keepImage(record)),
      );

      final records = await getHistory(userId)
        ..removeWhere((r) => r.id == stored.id)
        ..insert(0, stored);

      final kept = records.take(maxRecords).toList();
      final removed = records.skip(maxRecords).toList();

      await _write(userId, kept);
      for (final r in removed) {
        await _deleteImage(r.imagePath);
      }
      return stored;
    } on CacheException {
      rethrow;
    } catch (_) {
      throw const CacheException('Gagal menyimpan hasil scan ke perangkat.');
    }
  }

  @override
  Future<void> deleteScan(String userId, String recordId) async {
    try {
      final records = await getHistory(userId);
      final index = records.indexWhere((r) => r.id == recordId);
      if (index == -1) return;
      final removed = records.removeAt(index);
      await _write(userId, records);
      await _deleteImage(removed.imagePath);
    } on CacheException {
      rethrow;
    } catch (_) {
      throw const CacheException('Gagal menghapus riwayat scan.');
    }
  }

  Future<void> _write(String userId, List<ScanRecordModel> records) async {
    final ok = await prefs.setString(
      _key(userId),
      jsonEncode(records.map((r) => r.toJson()).toList()),
    );
    if (!ok) throw const CacheException('Penyimpanan perangkat penuh.');
  }

  /// Copies the scanned photo into the app's documents folder.
  Future<String?> _keepImage(ScanRecordModel record) async {
    final source = record.imagePath;
    if (source == null || source.isEmpty) return null;

    final file = File(source);
    if (!await file.exists()) return null;

    final docs = await getApplicationDocumentsDirectory();
    final folder = Directory('${docs.path}${Platform.pathSeparator}scans');
    if (file.parent.path == folder.path) return source; // already kept
    await folder.create(recursive: true);

    final dot = source.lastIndexOf('.');
    final ext = dot == -1 ? '.jpg' : source.substring(dot);
    final copy = await file.copy(
      '${folder.path}${Platform.pathSeparator}${record.id}$ext',
    );
    return copy.path;
  }

  Future<void> _deleteImage(String? path) async {
    if (path == null) return;
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // The record is already gone; a leftover file is harmless.
    }
  }
}
