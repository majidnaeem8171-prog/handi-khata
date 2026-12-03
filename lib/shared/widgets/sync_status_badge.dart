import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';

class SyncStatusBadge extends StatelessWidget {
  const SyncStatusBadge({
    super.key,
    required this.pendingCount,
    required this.isCloudConfigured,
    required this.loc,
    this.onTap,
  });

  final int pendingCount;
  final bool isCloudConfigured;
  final AppLocalizations loc;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasPending = pendingCount > 0;
    final bgColor = hasPending
        ? Colors.amber.shade100
        : Colors.teal.shade100;
    final fgColor = hasPending
        ? Colors.amber.shade900
        : Colors.teal.shade900;

    final label = hasPending
        ? '${loc.tr('pending_sync')} ($pendingCount)'
        : (isCloudConfigured ? loc.tr('synced') : loc.tr('offline_ready'));

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasPending ? Icons.cloud_upload_outlined : Icons.offline_pin,
              size: 16,
              color: fgColor,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: fgColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
