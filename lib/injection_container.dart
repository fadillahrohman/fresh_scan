import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/get_current_user.dart';
import 'features/auth/domain/usecases/sign_in_with_google.dart';
import 'features/auth/domain/usecases/sign_out.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/scan/data/datasources/scan_history_local_data_source.dart';
import 'features/scan/data/repositories/scan_history_repository_impl.dart';
import 'features/scan/domain/repositories/scan_history_repository.dart';
import 'features/scan/domain/usecases/delete_scan.dart';
import 'features/scan/domain/usecases/get_scan_history.dart';
import 'features/scan/domain/usecases/save_scan.dart';
import 'features/scan/presentation/bloc/history_bloc.dart';
import 'features/scan/presentation/bloc/save_scan_bloc.dart';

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

  // ---------- Scan history (stored on device until /api/history exists) ----------
  // BLoC
  sl.registerFactory(() => HistoryBloc(getScanHistory: sl(), deleteScan: sl()));
  sl.registerFactory(() => SaveScanBloc(saveScan: sl()));

  // Use Cases
  sl.registerLazySingleton(() => GetScanHistory(sl()));
  sl.registerLazySingleton(() => SaveScan(sl()));
  sl.registerLazySingleton(() => DeleteScan(sl()));

  // Repository
  sl.registerLazySingleton<ScanHistoryRepository>(
    () => ScanHistoryRepositoryImpl(localDataSource: sl()),
  );

  // Data Sources
  sl.registerLazySingleton<ScanHistoryLocalDataSource>(
    () => ScanHistoryLocalDataSourceImpl(prefs: sl()),
  );

  // ---------- External ----------
  await GoogleSignIn.instance.initialize();
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn.instance);
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => prefs);
}
