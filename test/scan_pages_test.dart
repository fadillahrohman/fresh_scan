import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_scan/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:fresh_scan/features/auth/presentation/bloc/auth_event.dart';
import 'package:fresh_scan/features/auth/presentation/pages/recommendation_page.dart';
import 'package:fresh_scan/features/auth/presentation/pages/scan_result_page.dart';
import 'package:fresh_scan/features/scan/data/models/scan_record_model.dart';
import 'package:fresh_scan/features/scan/presentation/bloc/history_bloc.dart';
import 'package:fresh_scan/features/scan/presentation/components/retake_notice_card.dart';
import 'package:fresh_scan/injection_container.dart' as di;
import 'package:google_fonts/google_fonts.dart';

import 'helpers/fakes.dart';

Future<void> pumpPage(WidgetTester tester, Widget page) async {
  final auth = di.sl<AuthBloc>()..add(AuthCheckRequested());
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: auth),
        BlocProvider(create: (_) => di.sl<HistoryBloc>()),
      ],
      child: MaterialApp(home: page),
    ),
  );
}

/// Lets the pipeline steps, the request and the reveal animation finish.
Future<void> finishScan(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(silenceAudioPlugin);
  tearDown(restoreAudioPlugin);

  testWidgets('a new scan shows the server result and saves on "Simpan"', (
    tester,
  ) async {
    final remote = await registerFakes(savedUser: testUser);
    await pumpPage(tester, const ScanResultPage(imagePath: '/no/photo.jpg'));
    await finishScan(tester);

    expect(find.text('Aturan terpicu R2'), findsOneWidget);
    expect(find.text('Prediksi segar dengan bercak < 10%.'), findsOneWidget);
    expect(remote.savedTokens, isEmpty);

    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(remote.savedTokens, ['4d27e6c9e36b4df687dda53ac94b18fd']);
    expect(find.text('Tersimpan'), findsOneWidget);
  });

  testWidgets('an uncertain result asks for a new photo instead', (
    tester,
  ) async {
    final remote = await registerFakes(savedUser: testUser);
    remote.nextClassify = classifyJson(
      status: 'Tidak pasti',
      retake: true,
      rules: [
        {'code': 'R0-B', 'description': 'SVM dan RF berbeda.'},
      ],
    );
    await pumpPage(tester, const ScanResultPage(imagePath: '/no/photo.jpg'));
    await finishScan(tester);

    expect(
      find.descendant(
        of: find.byType(RetakeNoticeCard),
        matching: find.text('Tidak pasti'),
      ),
      findsOneWidget,
    );
    expect(find.text('Foto Ulang'), findsOneWidget);
    expect(find.text('Simpan'), findsNothing);
    expect(find.text('Lihat Rekomendasi'), findsNothing);
  });

  testWidgets('a failed scan shows the error and can be retried', (
    tester,
  ) async {
    final remote = await registerFakes(savedUser: testUser);
    remote.classifyError = 'Tidak dapat terhubung ke server.';
    await pumpPage(tester, const ScanResultPage(imagePath: '/no/photo.jpg'));
    await finishScan(tester);

    expect(find.text('Scan gagal'), findsOneWidget);
    expect(find.text('Tidak dapat terhubung ke server.'), findsOneWidget);

    remote.classifyError = null;
    await tester.tap(find.text('Coba Lagi'));
    await finishScan(tester);

    expect(find.text('Scan gagal'), findsNothing);
    expect(find.text('Aturan terpicu R2'), findsOneWidget);
  });

  testWidgets('a saved scan opens without scanning again', (tester) async {
    await registerFakes(savedUser: testUser);
    final record = ScanRecordModel.fromJson(historyJson());
    await pumpPage(tester, ScanResultPage.fromRecord(record));
    await tester.pump();

    expect(find.text('Aturan terpicu R5'), findsOneWidget);
    expect(find.text('Tersimpan'), findsOneWidget);
  });

  testWidgets('reporting an unsaved result saves it, then sends feedback', (
    tester,
  ) async {
    final remote = await registerFakes(savedUser: testUser);
    var saveCalls = 0;
    await pumpPage(
      tester,
      RecommendationPage(
        fruitName: 'Apel',
        finalStatus: 'Segar',
        freshTraits: 'Ciri dari server.',
        storageTips: 'Tips dari server.',
        ensureSaved: () async {
          saveCalls++;
          return '42';
        },
      ),
    );
    await tester.pump();
    expect(find.text('Ciri dari server.'), findsOneWidget);

    await tester.ensureVisible(find.text('Laporkan Hasil Keliru'));
    await tester.tap(find.text('Laporkan Hasil Keliru'));
    await tester.pumpAndSettle();

    // The app's own answer (Apel, Segar) is pre-selected, so sending is
    // blocked until the user changes something.
    final send = find.widgetWithText(ElevatedButton, 'Simpan & Kirim Koreksi');
    expect(tester.widget<ElevatedButton>(send).onPressed, isNull);

    await tester.tap(find.text('Jeruk'));
    await tester.tap(find.text('Busuk'));
    await tester.pump();
    expect(tester.widget<ElevatedButton>(send).onPressed, isNotNull);
    await tester.tap(send);
    await tester.pumpAndSettle();

    expect(saveCalls, 1);
    expect(remote.feedback, [
      {
        'user_id': testUser.uid,
        'scan_id': '42',
        'correct_status': 'busuk',
        'correct_fruit': 'jeruk',
      },
    ]);
    expect(find.text('Koreksi Terkirim'), findsOneWidget);
  });
}
