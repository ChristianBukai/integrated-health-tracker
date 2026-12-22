import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../../models/summary.dart';
import '../../models/sync_status.dart';
import '../../services/clock.dart';
import '../../services/record_time.dart';
import '../../services_scope.dart';
import '../../strings.dart';
import '../dashboard/date_header.dart';
import '../summaries/period_header.dart';
import 'connect_screen.dart';
import 'glucose_day_chart.dart';
import 'glucose_range_chart.dart';

/// The line "Last updated 14:05 · newest reading 11:02" (AC-07.1). A time that
/// is not from today is given with its date, so that old data is never taken
/// for current.
String glucoseStatusText(SyncStatus status, Clock clock) {
  String? text(int? momentUtc) {
    if (momentUtc == null) return null;
    final offset = clock.offsetAtMoment(
      DateTime.fromMillisecondsSinceEpoch(momentUtc, isUtc: true),
    );
    final time = wallTimeOf(momentUtc, offset.inMinutes);
    return localDateOf(time) == localDateOf(clock.localNow())
        ? Strings.timeOfDay(time)
        : Strings.dayAndTime(time);
  }

  return Strings.glucoseStatus(
    lastUpdated: text(status.lastSuccessAtUtc),
    newestReading: text(status.newestReadingAtUtc),
  );
}

/// Builds with how the glucose updates have gone, and again after every
/// change.
class GlucoseStatusBuilder extends StatefulWidget {
  const GlucoseStatusBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, SyncStatus status) builder;

  @override
  State<GlucoseStatusBuilder> createState() => _GlucoseStatusBuilderState();
}

class _GlucoseStatusBuilderState extends State<GlucoseStatusBuilder> {
  /// Kept, so that a redraw does not query again.
  Stream<SyncStatus>? _status;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _status ??= ServicesScope.of(context).glucose.watchStatus();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<SyncStatus>(
      stream: _status,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text(Strings.openDataFailed));
        }
        final status = snapshot.data;
        // Nothing yet: the first result takes only a moment.
        if (status == null) return const SizedBox.shrink();
        return widget.builder(context, status);
      },
    );
  }
}

/// What the Glucose tab's graph covers.
enum _GraphSpan { day, week, month }

/// The Glucose tab: the graph of a day, a week or a month, how up to date the
/// data is, and "Refresh" (FR-16 – FR-19, FR-21).
///
/// Before a connection has been tried it offers to connect instead of
/// "Refresh": an update never asks iOS for permission by itself.
class GlucoseScreen extends StatefulWidget {
  const GlucoseScreen({super.key, required this.onOpenDay});

  /// Shows a day, given as midnight UTC, on the dashboard.
  final ValueChanged<DateTime> onOpenDay;

  @override
  State<GlucoseScreen> createState() => _GlucoseScreenState();
}

class _GlucoseScreenState extends State<GlucoseScreen> {
  late AppServices _services;

  var _span = _GraphSpan.day;

  /// The day shown, or a day inside the week or month shown, as midnight UTC
  /// (see [DateHeader]).
  DateTime? _day;

  /// Kept, so that a redraw does not query again.
  late Stream<AppSettingsRow> _settings;

  bool _refreshing = false;

  /// True if "Refresh" failed. The stored status says so too, unless the
  /// database could not be written.
  bool _refreshFailed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _services = ServicesScope.of(context);
    if (_day == null) {
      _day = _today();
      _settings = _services.settings.watch();
    }
  }

  DateTime _today() {
    final now = _services.clock.localNow();
    return DateTime.utc(now.year, now.month, now.day);
  }

  Future<void> _refresh() async {
    // A second tap before the button is redrawn must not start another one.
    if (_refreshing) return;
    setState(() {
      _refreshing = true;
      _refreshFailed = false;
    });
    var failed = false;
    try {
      failed = (await _services.glucoseSync.refresh()).lastError != null;
    } catch (_) {
      failed = true;
    }
    if (!mounted) return;
    setState(() {
      _refreshing = false;
      _refreshFailed = failed;
    });
  }

  void _connect() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (context) => const ConnectScreen()),
    );
  }

  /// The week or month shown, or null while one day is.
  SummaryPeriod? get _period => switch (_span) {
    _GraphSpan.day => null,
    _GraphSpan.week => SummaryPeriod.containing(SummaryKind.week, _day!),
    _GraphSpan.month => SummaryPeriod.containing(SummaryKind.month, _day!),
  };

  void _select(DateTime day) => setState(() => _day = day);

  /// The day's graph, or what to say when it has no readings.
  Widget _dayGraph(SyncStatus status) {
    final localDate = localDateOf(_day!);
    return ReadingsBuilder(
      firstDate: localDate,
      lastDate: localDate,
      builder: (context, readings) {
        if (readings.isNotEmpty) {
          return GlucoseDayChart(key: ValueKey(localDate), readings: readings);
        }
        return _noReadings(status, Strings.noReadingsThisDay);
      },
    );
  }

  /// The week's or month's graph, or what to say when it has no readings.
  Widget _periodGraph(SyncStatus status, SummaryPeriod period) =>
      ReadingsBuilder(
        firstDate: period.firstDate,
        lastDate: period.lastDate,
        builder: (context, readings) => readings.isEmpty
            ? _noReadings(status, Strings.noReadingsThisPeriod)
            : GlucoseRangeChart(
                period: period,
                readings: readings,
                onOpenDay: widget.onOpenDay,
              ),
      );

  // With no data at all, the message below the graph says so.
  Widget _noReadings(SyncStatus status, String message) =>
      status.newestReadingAtUtc == null
      ? const SizedBox.shrink()
      : Text(message);

  @override
  Widget build(BuildContext context) {
    final period = _period;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.tabGlucose)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: SegmentedButton<_GraphSpan>(
                segments: const [
                  ButtonSegment(
                    value: _GraphSpan.day,
                    label: Text(Strings.graphDay),
                  ),
                  ButtonSegment(
                    value: _GraphSpan.week,
                    label: Text(Strings.summaryWeek),
                  ),
                  ButtonSegment(
                    value: _GraphSpan.month,
                    label: Text(Strings.summaryMonth),
                  ),
                ],
                selected: {_span},
                showSelectedIcon: false,
                onSelectionChanged: (selection) =>
                    setState(() => _span = selection.single),
              ),
            ),
            if (period == null)
              DateHeader(day: _day!, today: _today, onDaySelected: _select)
            else
              PeriodHeader(
                period: period,
                today: _today,
                onDaySelected: _select,
              ),
            const Divider(height: 1),
            // Scrolls, because with large text it does not all fit.
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: GlucoseStatusBuilder(
                  builder: (context, status) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (period == null)
                        _dayGraph(status)
                      else
                        _periodGraph(status, period),
                      const SizedBox(height: 16),
                      ..._status(context, status),
                      const SizedBox(height: 16),
                      ..._action(),
                      const SizedBox(height: 16),
                      const Text(Strings.glucoseDelayNote),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// How up to date the data is, what to make of there being none, and whether
  /// the last update failed.
  List<Widget> _status(BuildContext context, SyncStatus status) {
    final text = glucoseStatusText(status, _services.clock);
    return [
      if (text.isNotEmpty) Text(text),
      // Neutral: iOS does not say whether reading was allowed (AC-07.6).
      if (status.newestReadingAtUtc == null) ...[
        const SizedBox(height: 8),
        const Text(Strings.noGlucoseData),
        const SizedBox(height: 8),
        const Text(Strings.noGlucoseExplanation),
        const SizedBox(height: 8),
        const Text(Strings.changeAccessHelp),
      ],
      if (!_refreshing && (_refreshFailed || status.lastError != null)) ...[
        const SizedBox(height: 8),
        // Read out by VoiceOver as soon as it appears.
        Semantics(
          liveRegion: true,
          child: Text(
            Strings.glucoseUpdateFailed,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      ],
    ];
  }

  /// "Refresh", or the way to connect while that has not been tried.
  List<Widget> _action() {
    if (!_services.glucoseSync.isAvailable) {
      return const [Text(Strings.appleHealthUnavailable)];
    }
    return [
      StreamBuilder<AppSettingsRow>(
        stream: _settings,
        builder: (context, snapshot) {
          final settings = snapshot.data;
          if (settings == null) return const SizedBox.shrink();
          if (!settings.healthConnectAttempted) {
            return FilledButton(
              onPressed: _connect,
              child: const Text(Strings.connect),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton.icon(
                onPressed: _refreshing ? null : _refresh,
                icon: const Icon(Icons.refresh),
                label: const Text(Strings.refresh),
              ),
              if (_refreshing) ...[
                const SizedBox(height: 8),
                const LinearProgressIndicator(),
                const SizedBox(height: 8),
                Semantics(
                  liveRegion: true,
                  child: const Text(
                    Strings.refreshing,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    ];
  }
}
