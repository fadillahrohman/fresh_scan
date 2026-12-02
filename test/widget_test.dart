import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_scan/main.dart';
import 'package:google_fonts/google_fonts.dart';

import 'helpers/fakes.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('without a saved session the app opens the login page', (
    tester,
  ) async {
    await registerFakes();
    await tester.pumpWidget(const FreshoApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Langsung pake Google'), findsOneWidget);
  });

  testWidgets('a saved session skips login and shows the empty history', (
    tester,
  ) async {
    await registerFakes(savedUser: testUser);
    await tester.pumpWidget(const FreshoApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Hai, Fruit 👋'), findsOneWidget);
    expect(find.text('Belum ada aktivitas'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
