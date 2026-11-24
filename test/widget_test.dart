import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_scan/core/error/failures.dart';
import 'package:fresh_scan/features/auth/domain/entities/user_entity.dart';
import 'package:fresh_scan/features/auth/domain/repositories/auth_repository.dart';
import 'package:fresh_scan/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:fresh_scan/features/auth/domain/usecases/sign_out.dart';
import 'package:fresh_scan/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:fresh_scan/injection_container.dart' as di;
import 'package:fresh_scan/main.dart';

class FakeAuthRepository implements AuthRepository {
  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle() async {
    return const Right(
      UserEntity(
        uid: 'test-uid',
        email: 'fruitlover@fresho.app',
        displayName: 'Fruit Lover',
      ),
    );
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    return const Right(null);
  }
}

void main() {
  setUp(() async {
    await di.sl.reset();

    final fakeRepository = FakeAuthRepository();
    di.sl.registerLazySingleton<AuthRepository>(() => fakeRepository);
    di.sl.registerLazySingleton(() => SignInWithGoogle(di.sl()));
    di.sl.registerLazySingleton(() => SignOut(di.sl()));
    di.sl.registerFactory(
      () => AuthBloc(
        signInWithGoogle: di.sl(),
        signOut: di.sl(),
      ),
    );
  });

  testWidgets('FRESHO login smoke test & navigasi ke Beranda',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FreshoApp());
    await tester.pump();

    expect(find.text('FRESHO'), findsOneWidget);
    expect(find.text('Lanjutkan dengan Google'), findsOneWidget);

    await tester.tap(find.text('Masuk sebagai Tamu (Preview UI)'));
    await tester.pumpAndSettle();

    expect(find.text('Hai, Fruit Lover! 👋'), findsOneWidget);
    expect(find.text('Mulai Pindai'), findsOneWidget);
  });
}