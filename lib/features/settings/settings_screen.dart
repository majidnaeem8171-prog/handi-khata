import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../core/localization/app_language.dart';
import '../../core/utilities/khata_calculator.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final loc = appState.loc;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Active Phone Member (Creator Identity)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.tr('active_member'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: appState.members
                          .any((m) => m.id == appState.activeMemberId)
                      ? appState.activeMemberId
                      : null,
                  items: appState.members
                      .map(
                        (m) =>
                            DropdownMenuItem(value: m.id, child: Text(m.name)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) appState.setActiveMemberId(v);
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Language Selector (English, Roman Urdu, Urdu)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.tr('language'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ...AppLanguage.values.map(
                  (lang) => RadioListTile<AppLanguage>(
                    title: Text(lang.displayName),
                    value: lang,
                    groupValue: appState.language,
                    onChanged: (val) {
                      if (val != null) appState.setLanguage(val);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Theme Mode
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.tr('theme_mode'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                SegmentedButton<ThemeMode>(
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text(loc.tr('light_mode')),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text(loc.tr('dark_mode')),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text(loc.tr('system_mode')),
                    ),
                  ],
                  selected: {appState.themeMode},
                  onSelectionChanged: (set) =>
                      appState.setThemeMode(set.first),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Calculation Mode
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.tr('calculation_mode'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                RadioListTile<CalculationMode>(
                  title: Text(loc.tr('equal_split')),
                  value: CalculationMode.equalSplit,
                  groupValue: appState.calculationMode,
                  onChanged: (v) {
                    if (v != null) appState.setCalculationMode(v);
                  },
                ),
                RadioListTile<CalculationMode>(
                  title: Text(loc.tr('individual_tracking')),
                  value: CalculationMode.individualTracking,
                  groupValue: appState.calculationMode,
                  onChanged: (v) {
                    if (v != null) appState.setCalculationMode(v);
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Cloud Sync Status
        Card(
          child: ListTile(
            leading: Icon(
              appState.isCloudSyncConfigured
                  ? Icons.cloud_done_outlined
                  : Icons.cloud_off_outlined,
            ),
            title: Text(loc.tr('sync_now')),
            subtitle: Text(
              appState.isCloudSyncConfigured
                  ? 'Pending queue items: ${appState.pendingSyncCount}'
                  : 'Offline-first SQLite mode (Firebase not yet configured). Pending queue: ${appState.pendingSyncCount}',
            ),
            trailing: FilledButton(
              onPressed: () async {
                final res = await appState.triggerSync();
                if (context.mounted && res.message != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(res.message!)),
                  );
                }
              },
              child: Text(loc.tr('sync_now')),
            ),
          ),
        ),
      ],
    );
  }
}
