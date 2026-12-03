import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../../app_state.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool _busy = false;
  List<File> _backups = [];

  @override
  void initState() {
    super.initState();
    _loadBackups();
  }

  Future<void> _loadBackups() async {
    try {
      final files = await widget.appState.reportService.listLocalBackupFiles();
      if (mounted) setState(() => _backups = files);
    } catch (_) {
      // Ignore in test environments without path_provider platform channel.
    }
  }

  Future<void> _runAction(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = widget.appState.loc;
    final monthKey = widget.appState.selectedMonthKey;
    final summary = widget.appState.summaryForMonth(monthKey);
    final expenses = widget.appState.expensesForMonth(monthKey);
    final payments = widget.appState.paymentsForMonth(monthKey);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${loc.tr('monthly_khata')}: $monthKey',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _runAction(() async {
                            final file = await widget.appState.reportService
                                .generateMonthlyPdf(
                              monthKey: monthKey,
                              members: widget.appState.members,
                              expenses: expenses,
                              payments: payments,
                              summary: summary,
                            );
                            await widget.appState.reportService.shareFile(
                              file,
                              text: 'Handi Khata PDF ($monthKey)',
                            );
                          }),
                  icon: const Icon(Icons.picture_as_pdf),
                  label: Text(loc.tr('export_pdf')),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _runAction(() async {
                            final file = await widget.appState.reportService
                                .generateMonthlyExcel(
                              monthKey: monthKey,
                              members: widget.appState.members,
                              expenses: expenses,
                              payments: payments,
                            );
                            await widget.appState.reportService.shareFile(
                              file,
                              text: 'Handi Khata Excel ($monthKey)',
                            );
                          }),
                  icon: const Icon(Icons.table_chart),
                  label: Text(loc.tr('export_excel')),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _runAction(() async {
                            await widget.appState.reportService
                                .shareSummaryText(
                              monthKey: monthKey,
                              summary: summary,
                            );
                          }),
                  icon: const Icon(Icons.share),
                  label: Text(loc.tr('share_whatsapp')),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.tr('backup_local'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _runAction(() async {
                            final file = await widget.appState.reportService
                                .createLocalBackupFile();
                            await _loadBackups();
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Backup created: ${p.basename(file.path)}',
                                  ),
                                ),
                              );
                            }
                          }),
                  icon: const Icon(Icons.backup),
                  label: Text(loc.tr('backup_local')),
                ),
                const SizedBox(height: 12),
                Text(
                  loc.tr('restore_local'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                if (_backups.isEmpty)
                  const Text('No local backups yet.')
                else
                  ..._backups.map(
                    (file) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.restore),
                      title: Text(p.basename(file.path)),
                      trailing: TextButton(
                        onPressed: _busy
                            ? null
                            : () => _runAction(() async {
                                  await widget.appState.reportService
                                      .restoreFromBackupFile(file);
                                  await widget.appState.reloadAll();
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Backup restored!'),
                                      ),
                                    );
                                  }
                                }),
                        child: Text(loc.tr('restore_local')),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
