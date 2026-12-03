import 'package:flutter/material.dart';

import 'app.dart';
import 'app_state.dart';
import 'data/database/database_helper.dart';
import 'data/repositories/khata_repository.dart';
import 'data/services/report_service.dart';
import 'data/services/settings_service.dart';
import 'data/services/sync_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dbHelper = DatabaseHelper();
  final repository = KhataRepository(dbHelper);
  final settingsService = SettingsService();
  final syncService = SyncService(repository);
  final reportService = ReportService(repository);

  final appState = AppState(
    repository: repository,
    settingsService: settingsService,
    syncService: syncService,
    reportService: reportService,
  );
  await appState.initialize();

  runApp(HandiKhataApp(appState: appState));
}
