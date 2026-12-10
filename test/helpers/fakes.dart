import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_scan/core/error/exceptions.dart';
import 'package:fresh_scan/core/error/failures.dart';
import 'package:fresh_scan/features/auth/domain/entities/user_entity.dart';
import 'package:fresh_scan/features/auth/domain/repositories/auth_repository.dart';
import 'package:fresh_scan/features/auth/domain/usecases/get_current_user.dart';
import 'package:fresh_scan/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:fresh_scan/features/auth/domain/usecases/sign_out.dart';
import 'package:fresh_scan/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:fresh_scan/features/scan/data/datasources/scan_remote_data_source.dart';
import 'package:fresh_scan/features/scan/data/models/scan_record_model.dart';
import 'package:fresh_scan/features/scan/data/models/scan_result_model.dart';
import 'package:fresh_scan/injection_container.dart' as di;

const testUser = UserEntity(
  uid: 'test-uid',
  email: 'fruitlover@example.com',
  displayName: 'Fruit Lover',
);

/// `data` of `POST /api/classify`, as the backend returns it.
Map<String, dynamic> classifyJson({
  String status = 'Segar',
  bool retake = false,
  List<Map<String, String>>? rules,
}) => {
  'scan_token': '4d27e6c9e36b4df687dda53ac94b18fd',
  'image_url': 'http://10.0.2.2:5000/api/uploads/4d27e6c9.jpg',
  'fruit': {
    'id': 1,
    'name': 'Apel',
    'slug': 'apel',
    'confidence': 0.98,
    'fresh_traits': 'Kulit kencang dan mulus.',
    'storage_tips': 'Simpan di lemari pendingin.',
  },
  'final_status': status,
  'recommendation': retake
      ? 'Hasil SVM dan Random Forest berbeda. Silakan ambil foto ulang.'
      : 'Layak dikonsumsi; simpan di tempat sejuk dan kering',
  'requires_retake': retake,
  'model_agreement': !retake,
  'combined_confidence': retake ? 0.0 : 1.0,
  'fired_rules':
      rules ??
      [
        {'code': 'R0-A', 'description': 'Prediksi SVM dan RF sepakat.'},
        {'code': 'R2', 'description': 'Prediksi segar dengan bercak < 10%.'},
        {'code': 'R6', 'description': 'Buah segar layak dikonsumsi.'},
      ],
  'fresh_percentage': 93,
  'rotten_percentage': 7,
  'svm': {
    'predicted_class': 'segar',
    'confidence': 0.9512,
    'probabilities': {'busuk': 0.0488, 'segar': 0.9512},
    'inference_time_ms': 1.2,
  },
  'random_forest': {
    'predicted_class': retake ? 'busuk' : 'segar',
    'confidence': 0.91,
    'probabilities': {'busuk': 0.09, 'segar': 0.91},
    'inference_time_ms': 9.8,
  },
  'features': {
    'dominant_color': 'merah',
    'dark_spot_ratio': 3.25,
    'looks_like_fruit_photo': true,
    'object_found': true,
  },
  'model_version': '1.0.0',
};

/// An item of `GET /api/history`.
Map<String, dynamic> historyJson({int id = 7, String status = 'Busuk'}) => {
  'id': id,
  'user_id': testUser.uid,
  'fruit': {
    'id': 3,
    'name': 'Pisang',
    'slug': 'pisang',
    'fresh_traits': 'Kulit kuning cerah merata.',
    'storage_tips': 'Simpan di suhu ruang.',
  },
  'final_status': status,
  'recommendation': 'Tidak layak dikonsumsi; buang',
  'fired_rules': [
    {'code': 'R0-A', 'description': 'Sepakat.'},
    {'code': 'R5', 'description': 'Model memprediksi buah busuk.'},
    {'code': 'R8', 'description': 'Buah busuk harus dibuang.'},
  ],
  'fresh_percentage': 2,
  'rotten_percentage': 98,
  'svm_class': 'busuk',
  'svm_confidence': 0.987,
  'svm_time_ms': 1.1,
  'rf_class': 'busuk',
  'rf_confidence': 0.97,
  'rf_time_ms': 8.0,
  'combined_confidence': 1.0,
  'dark_spot_ratio': 61.5,
  'dominant_color': 'cokelat',
  'image_url': 'http://10.0.2.2:5000/api/uploads/abc.jpg',
  'scanned_at': '2026-12-01T22:23:18.198453+07:00',
};

/// In-memory backend for widget and bloc tests.
class FakeScanRemoteDataSource implements ScanRemoteDataSource {
  Map<String, dynamic> nextClassify = classifyJson();
  String? classifyError;
  String? historyError;
  String? feedbackError;
  final List<ScanRecordModel> saved = [];
  final List<Map<String, String>> feedback = [];
  final List<String> savedTokens = [];

  @override
  Future<ScanResultModel> classify(String imagePath) async {
    final error = classifyError;
    if (error != null) throw ServerException(error);
    return ScanResultModel.fromJson(nextClassify);
  }

  @override
  Future<List<ScanRecordModel>> getHistory(String userId) async {
    final error = historyError;
    if (error != null) throw ServerException(error);
    return List.of(saved.reversed);
  }

  @override
  Future<ScanRecordModel> saveScan(String userId, String scanToken) async {
    savedTokens.add(scanToken);
    final record = ScanRecordModel.fromJson(
      historyJson(id: saved.length + 1, status: 'Segar'),
    );
    saved.add(record);
    return record;
  }

  @override
  Future<void> deleteScan(String userId, String scanId) async {
    saved.removeWhere((r) => r.id == scanId);
  }

  @override
  Future<void> sendFeedback({
    required String userId,
    required String scanId,
    required String correctStatus,
    String? correctFruit,
    String? notes,
  }) async {
    final error = feedbackError;
    if (error != null) throw ServerException(error);
    feedback.add({
      'user_id': userId,
      'scan_id': scanId,
      'correct_status': correctStatus,
      'correct_fruit': ?correctFruit,
    });
  }
}

class FakeAuthRepository implements AuthRepository {
  final UserEntity? savedUser;
  FakeAuthRepository({this.savedUser});

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle() async =>
      const Right(testUser);

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async =>
      Right(savedUser);

  @override
  Future<Either<Failure, void>> signOut() async => const Right(null);
}

/// Registers fakes in the service locator in place of Firebase and Dio.
Future<FakeScanRemoteDataSource> registerFakes({UserEntity? savedUser}) async {
  await di.sl.reset();
  final remote = FakeScanRemoteDataSource();

  di.sl.registerLazySingleton<AuthRepository>(
    () => FakeAuthRepository(savedUser: savedUser),
  );
  di.sl.registerLazySingleton(() => SignInWithGoogle(di.sl()));
  di.sl.registerLazySingleton(() => SignOut(di.sl()));
  di.sl.registerLazySingleton(() => GetCurrentUser(di.sl()));
  di.sl.registerFactory(
    () => AuthBloc(
      signInWithGoogle: di.sl(),
      signOut: di.sl(),
      getCurrentUser: di.sl(),
    ),
  );

  di.sl.registerLazySingleton<ScanRemoteDataSource>(() => remote);
  di.initScan();
  return remote;
}

/// The result page plays a sound; answer the audio plugin's channels so the
/// test does not fail on a missing plugin.
void silenceAudioPlugin() {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const codec = StandardMethodCodec();
  messenger.allMessagesHandler = (channel, handler, message) {
    if (channel.startsWith('xyz.luan/audioplayers')) {
      return Future.value(codec.encodeSuccessEnvelope(null));
    }
    return handler != null
        ? handler(message)
        : messenger.delegate.send(channel, message);
  };
}

void restoreAudioPlugin() {
  TestDefaultBinaryMessengerBinding
          .instance
          .defaultBinaryMessenger
          .allMessagesHandler =
      null;
}
