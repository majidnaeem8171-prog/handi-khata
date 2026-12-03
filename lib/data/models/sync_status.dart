enum SyncStatus {
  pending('pending'),
  synced('synced'),
  failed('failed'),
  conflict('conflict');

  const SyncStatus(this.value);
  final String value;

  static SyncStatus fromString(String? value) {
    for (final status in SyncStatus.values) {
      if (status.value == value) return status;
    }
    return SyncStatus.pending;
  }
}
