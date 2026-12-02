import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'core/network/api_client.dart';
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/get_current_user.dart';
import 'features/auth/domain/usecases/sign_in_with_google.dart';
import 'features/auth/domain/usecases/sign_out.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/scan/data/datasources/scan_remote_data_source.dart';
import 'features/scan/data/repositories/scan_history_repository_impl.dart';
import 'features/scan/data/repositories/scan_repository_impl.dart';
import 'features/scan/domain/repositories/scan_history_repository.dart';
import 'features/scan/domain/repositories/scan_repository.dart';
import 'features/scan/domain/usecases/classify_fruit.dart';
import 'features/scan/domain/usecases/delete_scan.dart';
import 'features/scan/domain/usecases/get_scan_history.dart';
import 'features/scan/domain/usecases/save_scan.dart';
import 'features/scan/domain/usecases/send_feedback.dart';
import 'features/scan/presentation/bloc/feedback_bloc.dart';
import 'features/scan/presentation/bloc/history_bloc.dart';
import 'features/scan/presentation/bloc/save_scan_bloc.dart';
import 'features/scan/presentation/bloc/scan_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ---------- Auth ----------
  // BLoC
  sl.registerFactory(
    () => AuthBloc(signInWithGoogle: sl(), signOut: sl(), getCurrentUser: sl()),
  );

  // Use Cases
  sl.registerLazySingleton(() => SignInWithGoogle(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));

  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );

  // Data Sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(firebaseAuth: sl(), googleSignIn: sl()),
  );

  // ---------- Scan (Flask backend) ----------
  initScan();

  // ---------- External ----------
  // On the web, sign-in uses Firebase's popup instead of google_sign_in.
  if (!kIsWeb) await GoogleSignIn.instance.initialize();
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn.instance);
  sl.registerLazySingleton<Dio>(createApiClient);
}

/// Scan, history and feedback. Needs a [Dio] or a [ScanRemoteDataSource]
/// registered separately (tests register a fake data source).
void initScan() {
  // BLoC
  sl.registerFactory(() => ScanBloc(classifyFruit: sl()));
  sl.registerFactory(() => SaveScanBloc(saveScan: sl()));
  sl.registerFactory(() => HistoryBloc(getScanHistory: sl(), deleteScan: sl()));
  sl.registerFactory(() => FeedbackBloc(sendFeedback: sl()));

  // Use Cases
  sl.registerLazySingleton(() => ClassifyFruit(sl()));
  sl.registerLazySingleton(() => SaveScan(sl()));
  sl.registerLazySingleton(() => GetScanHistory(sl()));
  sl.registerLazySingleton(() => DeleteScan(sl()));
  sl.registerLazySingleton(() => SendFeedback(sl()));

  // Repository
  sl.registerLazySingleton<ScanRepository>(
    () => ScanRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<ScanHistoryRepository>(
    () => ScanHistoryRepositoryImpl(remoteDataSource: sl()),
  );

  // Data Sources
  if (!sl.isRegistered<ScanRemoteDataSource>()) {
    sl.registerLazySingleton<ScanRemoteDataSource>(
      () => ScanRemoteDataSourceImpl(dio: sl()),
    );
  }
}
