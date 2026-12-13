import 'package:flutter/material.dart';

import '../../data/repositories/repository_support.dart';
import '../../strings.dart';

/// The one way every entry form saves (FR-52): the form closes and confirms
/// only after the database reports success (AC-25.4). If saving fails, the form
/// stays open with everything in it (AC-25.5).
mixin FormSave<T extends StatefulWidget> on State<T> {
  bool _saving = false;
  bool _saveFailed = false;

  /// While true, the form's buttons are off.
  bool get saving => _saving;

  /// Runs [write]. If it succeeds, the form closes and hands back what [write]
  /// returned: the `local_date` of the saved record. If it returns null, it has
  /// saved nothing and shown why, and the form stays open.
  Future<void> saveAndClose(Future<String?> Function() write) async {
    // A second tap while the first is being saved must not save twice.
    if (_saving) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    final String? localDate;
    try {
      localDate = await write();
    } on SaveFailed {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveFailed = true;
        });
      }
      return;
    }
    if (!mounted) return;
    if (localDate == null) {
      setState(() => _saving = false);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop(localDate);
    messenger.showSnackBar(
      const SnackBar(
        content: Text(Strings.saved),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        // Keeps the message clear of the dashboard's "Add" button.
        margin: EdgeInsets.fromLTRB(16, 0, 16, 80),
      ),
    );
  }

  /// Keeps the form open while it is saving, so that it is still there to show
  /// a failure.
  Widget stayWhileSaving(Widget form) =>
      PopScope(canPop: !_saving, child: form);

  /// "Couldn't save. Please try again." after a failed save, otherwise nothing.
  Widget saveFailedMessage(BuildContext context) {
    if (!_saveFailed) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      // Read out by VoiceOver as soon as it appears.
      child: Semantics(
        liveRegion: true,
        child: Text(
          Strings.saveFailed,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
    );
  }
}
