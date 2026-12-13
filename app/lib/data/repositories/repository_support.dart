/// What all repositories share.
library;

/// The one error a repository write ends in (DESIGN §3.1). Nothing was saved.
class SaveFailed implements Exception {
  const SaveFailed([this.cause]);

  /// The underlying error, for debugging.
  final Object? cause;

  // The cause is left out, because a database error can quote the values that
  // were being saved.
  @override
  String toString() => 'SaveFailed';
}

/// Runs a write and turns any failure into [SaveFailed].
///
/// The write itself must run inside a database transaction.
Future<T> guardWrite<T>(Future<T> Function() write) async {
  try {
    return await write();
  } catch (error, stackTrace) {
    Error.throwWithStackTrace(SaveFailed(error), stackTrace);
  }
}

/// Free text is trimmed before saving; blank text is stored as "no value".
String? trimmedOrNull(String? text) {
  final trimmed = text?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}
