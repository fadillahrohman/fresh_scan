import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_scan/core/error/failures.dart';
import 'package:fresh_scan/features/auth/domain/entities/user_entity.dart';
import 'package:fresh_scan/features/auth/domain/repositories/auth_repository.dart';
import 'package:fresh_scan/features/auth/domain/usecases/get_current_user.dart';
import 'package:fresh_scan/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:fresh_scan/features/auth/domain/usecases/sign_out.dart';
import 'package:fresh_scan/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:fresh_scan/features/scan/data/datasources/scan_history_local_data_source.dart';
import 'package:fresh_scan/features/scan/data/repositories/scan_history_repository_impl.dart';
import 'package:fresh_scan/features/scan/domain/repositories/scan_history_repository.dart';
import 'package:fresh_scan/features/scan/domain/usecases/delete_scan.dart';
import 'package:fresh_scan/features/scan/domain/usecases/get_scan_history.dart';
import 'package:fresh_scan/features/scan/domain/usecases/save_scan.dart';
import 'package:fresh_scan/features/scan/presentation/bloc/history_bloc.dart';
import 'package:fresh_scan/features/scan/presentation/bloc/save_scan_bloc.dart';
import 'package:fresh_scan/injection_container.dart' as di;
import 'package:fresh_scan/main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _user = UserEntity(
  uid: 'test-uid',
  email: 'fruitlover@example.com',
  displayName: 'Fruit Lover',
);

class FakeAuthRepository implements AuthRepository {
  final UserEntity? savedUser;
  FakeAuthRepository({this.savedUser});

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle() async =>
      const Right(_user);

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async =>
      Right(savedUser);

  @override
  Future<Either<Failure, void>> signOut() async => const Right(null);
}

Future<void> _register({UserEntity? savedUser}) async {
  await di.sl.reset();
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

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

  di.sl.registerLazySingleton<ScanHistoryLocalDataSource>(
    () => ScanHistoryLocalDataSourceImpl(prefs: prefs),
  );
  di.sl.registerLazySingleton<ScanHistoryRepository>(
    () => ScanHistoryRepositoryImpl(localDataSource: di.sl()),
  );
  di.sl.registerLazySingleton(() => GetScanHistory(di.sl()));
  di.sl.registerLazySingleton(() => SaveScan(di.sl()));
  di.sl.registerLazySingleton(() => DeleteScan(di.sl()));
  di.sl.registerFactory(
    () => HistoryBloc(getScanHistory: di.sl(), deleteScan: di.sl()),
  );
  di.sl.registerFactory(() => SaveScanBloc(saveScan: di.sl()));
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('without a saved session the app opens the login page', (
    tester,
  ) async {
    await _register();
    await tester.pumpWidget(const FreshoApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Langsung pake Google'), findsOneWidget);
  });

  testWidgets('a saved session skips login and shows the empty history', (
    tester,
  ) async {
    await _register(savedUser: _user);
    await tester.pumpWidget(const FreshoApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Hai, Fruit 👋'), findsOneWidget);
    expect(find.text('Belum ada aktivitas'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
