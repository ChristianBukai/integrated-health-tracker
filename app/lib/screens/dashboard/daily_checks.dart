import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../../data/repositories/repository_support.dart';
import '../../models/daily_check.dart';
import '../../models/nutrient_totals.dart';
import '../../services/record_time.dart';
import '../../services_scope.dart';
import '../../strings.dart';

/// The daily checks of today: every saved supplement with the daily check on,
/// with its name and a tick box, directly below the overview (DESIGN §8.5,
/// FR-43). Nothing is shown if there is none.
///
/// Ticking saves an ordinary supplement record with the time now, copied from
/// the saved supplement as "Use saved supplement" does (AC-21.11). Unticking
/// deletes the latest matching record of the day, after the usual confirmation
/// (AC-21.12). Nothing about the tick is stored: a box is ticked when the day
/// has a record with the same name (AC-21.13).
///
/// The dashboard shows this only while it shows today. A tick or untick never
/// acts on a day that is no longer today: it does nothing and calls
/// [onNewDay], so that the dashboard moves on (FR-04, AC-21.13).
class DailyChecks extends StatefulWidget {
  const DailyChecks({
    super.key,
    required this.localDate,
    required this.onNewDay,
  });

  /// Today, as `YYYY-MM-DD`, when the dashboard built this.
  final String localDate;

  /// Called when the date on the device is no longer [localDate].
  final VoidCallback onNewDay;

  @override
  State<DailyChecks> createState() => _DailyChecksState();
}

class _DailyChecksState extends State<DailyChecks> {
  late AppServices _services;
  bool _listening = false;
  StreamSubscription<List<SavedSupplement>>? _savedListener;
  StreamSubscription<List<SupplementIntake>>? _intakesListener;

  List<SavedSupplement>? _saved;
  List<SupplementIntake>? _intakes;

  /// While a tick or untick is being stored, the boxes are off.
  bool _busy = false;
  String? _failure;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _services = ServicesScope.of(context);
    if (_listening) return;
    _listening = true;
    _savedListener = _services.savedSupplement.watchAll().listen(
      (saved) => setState(() => _saved = saved),
      // Nothing to show here: the rest of the dashboard says so.
      onError: (_) {},
    );
    _intakesListener = _services.supplement
        .watchByDate(widget.localDate)
        .listen(
          (intakes) => setState(() => _intakes = intakes),
          onError: (_) {},
        );
  }

  @override
  void dispose() {
    _savedListener?.cancel();
    _intakesListener?.cancel();
    super.dispose();
  }

  /// Whether the day this shows is still today on the device. If not, the
  /// dashboard is told, and the caller must not save or delete anything.
  bool _stillToday() {
    final now = _services.clock.localNow();
    final today = localDateOf(DateTime.utc(now.year, now.month, now.day));
    if (today == widget.localDate) return true;
    widget.onNewDay();
    return false;
  }

  Future<void> _tick(DailyCheck check) async {
    if (!_stillToday()) return;
    final entry = check.entry;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await _services.supplement.save(
        enteredTime: _services.clock.localNow(),
        name: entry.name,
        amount: entry.defaultAmount,
        amountUnit: entry.defaultUnit,
        nutrients: PieceNutrients.ofSaved(entry),
      );
    } on SaveFailed {
      // The box stays empty: it only shows what is stored.
      if (mounted) setState(() => _failure = Strings.saveFailed);
    }
    if (mounted) setState(() => _busy = false);
  }

  /// Deletes the latest record that ticks the box, but only after "Delete" in
  /// the dialog. If another one is left, the box stays ticked.
  Future<void> _untick(DailyCheck check) async {
    if (!_stillToday()) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        // Scrolls if large text does not fit.
        scrollable: true,
        title: const Text(Strings.deleteConfirmTitle),
        content: const Text(Strings.deleteConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(Strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(Strings.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    // Midnight may have passed while the question was open.
    if (!_stillToday()) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await _services.supplement.delete(check.records.last.id);
    } on SaveFailed {
      if (mounted) setState(() => _failure = Strings.deleteFailed);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final saved = _saved;
    final intakes = _intakes;
    // Nothing yet: the first result takes only a moment.
    if (saved == null || intakes == null) return const SizedBox.shrink();
    final checks = DailyCheck.of(saved, intakes);
    if (checks.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              Strings.dailyChecksTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          for (final check in checks)
            CheckboxListTile(
              key: ValueKey(check.entry.id),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(check.entry.name),
              value: check.ticked,
              onChanged: _busy
                  ? null
                  : (value) => check.ticked ? _untick(check) : _tick(check),
            ),
          if (_failure != null)
            // Read out by VoiceOver as soon as it appears.
            Semantics(
              liveRegion: true,
              child: Text(
                _failure!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
    );
  }
}
