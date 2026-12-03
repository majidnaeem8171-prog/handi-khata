import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:handi_khata/app.dart';
import 'package:handi_khata/app_state.dart';
import 'package:handi_khata/core/localization/app_language.dart';
import 'package:handi_khata/core/localization/app_localizations.dart';
import 'package:handi_khata/data/database/database_helper.dart';
import 'package:handi_khata/data/repositories/khata_repository.dart';
import 'package:handi_khata/data/services/report_service.dart';
import 'package:handi_khata/data/services/settings_service.dart';
import 'package:handi_khata/data/services/sync_service.dart';
import 'package:handi_khata/shared/widgets/privacy_amount.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  testWidgets('PrivacyAmount hides total by default and toggles on eye tap',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PrivacyAmount(amount: 4500),
        ),
      ),
    );

    // Hidden by default
    expect(find.text('Rs. •••••'), findsOneWidget);
    expect(find.text('Rs. 4,500'), findsNothing);
    expect(find.byIcon(Icons.visibility_off), findsOneWidget);

    // Tap eye icon to reveal
    await tester.tap(find.byIcon(Icons.visibility_off));
    await tester.pump();
    expect(find.text('Rs. 4,500'), findsOneWidget);
    expect(find.byIcon(Icons.visibility), findsOneWidget);

    // Tap again to hide
    await tester.tap(find.byIcon(Icons.visibility));
    await tester.pump();
    expect(find.text('Rs. •••••'), findsOneWidget);
  });

  test('Urdu language provides RTL direction and Urdu translations', () {
    final loc = AppLocalizations(AppLanguage.urdu);
    expect(AppLanguage.urdu.isRtl, isTrue);
    expect(AppLanguage.urdu.textDirection, TextDirection.rtl);
    expect(loc.tr('app_title'), 'ہانڈی کھاتہ');
    expect(loc.tr('add_expense'), 'خرچہ درج کریں');

    final roman = AppLocalizations(AppLanguage.romanUrdu);
    expect(AppLanguage.romanUrdu.isRtl, isFalse);
    expect(roman.tr('add_expense'), 'Kharcha Darj Karein');
  });

  testWidgets('App loads offline dashboard with 5 members and hidden totals',
      (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({});
    late DatabaseHelper dbHelper;
    late AppState appState;

    await tester.runAsync(() async {
      dbHelper = DatabaseHelper(
        customPath: inMemoryDatabasePath,
        databaseFactoryOverride: databaseFactoryFfi,
      );
      final repo = KhataRepository(dbHelper);
      appState = AppState(
        repository: repo,
        settingsService: SettingsService(),
        syncService: SyncService(repo),
        reportService: ReportService(repo),
      );
      await appState.initialize();
    });

    await tester.pumpWidget(HandiKhataApp(appState: appState));
    await tester.pumpAndSettle();

    // Exact 5 members visible on dashboard, financial totals masked
    expect(find.text('Shahbram Lala'), findsWidgets);
    expect(find.text('Shahid Dasti'), findsOneWidget);
    expect(find.text('Ehtasham Tabish'), findsOneWidget);
    expect(find.text('Majid'), findsOneWidget);
    expect(find.text('Shakir'), findsOneWidget);
    expect(find.text('Rs. •••••'), findsWidgets);

    // Switch to Urdu and verify RTL and Urdu title
    await tester.runAsync(() => appState.setLanguage(AppLanguage.urdu));
    await tester.pumpAndSettle();
    expect(find.text('ہانڈی کھاتہ'), findsWidgets);

    await tester.runAsync(() => dbHelper.close());
  });
}
