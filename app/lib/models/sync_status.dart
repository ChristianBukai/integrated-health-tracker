/// How the glucose updates have gone (DESIGN §3.1, FR-17). Times are
/// milliseconds since 1970-01-01 00:00 UTC.
class SyncStatus {
  const SyncStatus({
    this.lastAttemptAtUtc,
    this.lastSuccessAtUtc,
    this.newestReadingAtUtc,
    this.lastError,
  });

  /// When an update was last started.
  final int? lastAttemptAtUtc;

  /// When an update last finished without an error.
  final int? lastSuccessAtUtc;

  /// When the newest stored reading was taken.
  final int? newestReadingAtUtc;

  /// Null unless the last update failed. It is a technical note: screens show
  /// their own message, never this text.
  final String? lastError;
}
