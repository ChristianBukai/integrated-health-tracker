import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/timeline_item.dart';
import '../../services/record_time.dart';
import '../../services/timeline_service.dart';
import '../../services_scope.dart';
import '../../strings.dart';
import '../entry_detail/entry_detail_screen.dart';
import '../entry_forms/add_entry_chooser.dart';
import '../entry_forms/exercise_form.dart';
import '../entry_forms/insulin_form.dart';
import '../entry_forms/meal_form.dart';
import '../entry_forms/sleep_form.dart';
import '../entry_forms/supplement_form.dart';
import '../entry_forms/water_form.dart';
import '../entry_forms/weight_form.dart';
import '../glucose/glucose_day_chart.dart';
import 'daily_checks.dart';
import 'date_header.dart';
import 'nutrition_review_screen.dart';
import 'overview_panel.dart';
import 'timeline_filter.dart';
import 'timeline_list.dart';

/// A way for another tab to have the dashboard show a day (DESIGN §5). The
/// app's frame switches to the Today tab itself.
class DayRequests extends ChangeNotifier {
  /// The day asked for last, as midnight UTC (see [DateHeader]).
  DateTime? get day => _day;
  DateTime? _day;

  /// Asks for [day], also if it was the one asked for last.
  void open(DateTime day) {
    _day = day;
    notifyListeners();
  }
}

/// The Today tab: one day's overview, its glucose graph and its records on a
/// timeline, starting with today (FR-01, FR-07, FR-20).
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.dayRequests});

  /// Days other tabs ask to see.
  final DayRequests? dayRequests;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late AppServices _services;

  /// The day shown, as midnight UTC (see [DateHeader]).
  DateTime? _day;

  /// That day's items. Kept, so that a redraw does not query again.
  late Stream<List<TimelineItem>> _items;

  /// The record types the filter hides from the timeline (FR-10). It stays
  /// while moving between days, and is not stored: the app opens unfiltered.
  Set<TimelineItemType> _hidden = const {};

  /// The date on the device when this last looked: the "today" the screen is
  /// following. See [_followToday].
  late DateTime _knownToday;

  late final AppLifecycleListener _lifecycle;
  Timer? _dayWatcher;

  @override
  void initState() {
    super.initState();
    // The app comes back, maybe on another day or in another time zone.
    _lifecycle = AppLifecycleListener(onShow: _followToday);
    widget.dayRequests?.addListener(_showRequested);
  }

  void _showRequested() {
    // First, so that a date change not noticed yet cannot move away from the
    // day asked for.
    _followToday();
    setState(() => _show(widget.dayRequests!.day!));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _services = ServicesScope.of(context);
    if (_day == null) {
      _knownToday = _today();
      _show(_knownToday);
      // While the app stays open: midnight, or a change of time zone.
      _dayWatcher = Timer.periodic(
        const Duration(minutes: 1),
        (_) => _followToday(),
      );
    }
  }

  @override
  void dispose() {
    widget.dayRequests?.removeListener(_showRequested);
    _dayWatcher?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  DateTime _today() {
    final now = _services.clock.localNow();
    return DateTime.utc(now.year, now.month, now.day);
  }

  /// When the device's date has changed (a new day began, or the time zone
  /// moved the date): a screen that showed today moves on to the new today,
  /// with empty daily checks. A screen that showed another day stays on it.
  void _followToday() {
    if (!mounted) return;
    final today = _today();
    if (today == _knownToday) return;
    final wasShowingToday = _day == _knownToday;
    _knownToday = today;
    setState(() {
      if (wasShowingToday) _show(today);
    });
  }

  void _show(DateTime day) {
    if (day == _day) return;
    _day = day;
    _items = _services.timeline.watchDay(localDateOf(day));
  }

  /// Lets the user choose a record type and fill in its form, for the day
  /// shown (FR-08).
  Future<void> _add() async {
    final day = _day!;
    final type = await showAddEntryChooser(context);
    if (type == null || !mounted) return;
    final savedDate = await Navigator.of(context).push(
      MaterialPageRoute<String>(
        builder: (context) => switch (type) {
          TimelineItemType.meal => MealForm(day: day),
          TimelineItemType.insulin => InsulinForm(day: day),
          TimelineItemType.exercise => ExerciseForm(day: day),
          TimelineItemType.water => WaterForm(day: day),
          TimelineItemType.sleep => SleepForm(day: day),
          TimelineItemType.weight => WeightForm(day: day),
          TimelineItemType.supplement => SupplementForm(day: day),
        },
      ),
    );
    if (savedDate == null || !mounted) return;
    // The form may have been given another date: show the day the entry is on.
    final saved = DateTime.parse(savedDate);
    setState(() => _show(DateTime.utc(saved.year, saved.month, saved.day)));
  }

  /// Lets the user hide and show record types on the timeline.
  Future<void> _filter() => showTimelineFilter(
    context,
    hidden: _hidden,
    onChanged: (hidden) => setState(() => _hidden = hidden),
  );

  /// Shows everything about one item (FR-09).
  void _open(TimelineItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => EntryDetailScreen(item: item),
      ),
    );
  }

  /// Shows the shown day's nutrition against the targets (FR-32).
  void _openReview() {
    final day = _day!;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => NutritionReviewScreen(day: day),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final day = _day!;
    return Scaffold(
      // The filter floats above "Add": always in reach and in sight, without
      // taking room from the day (FR-10).
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          StreamBuilder<List<TimelineItem>>(
            key: ValueKey(day),
            stream: _items,
            // A day with nothing logged has nothing to filter, but an active
            // filter is always said.
            builder: (context, snapshot) =>
                _hidden.isEmpty && (snapshot.data?.isEmpty ?? true)
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: FilterButton(
                      active: _hidden.isNotEmpty,
                      onPressed: _filter,
                    ),
                  ),
          ),
          FloatingActionButton.extended(
            onPressed: _add,
            icon: const Icon(Icons.add),
            label: const Text(Strings.add),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            DateHeader(
              day: day,
              today: _today,
              onDaySelected: (day) => setState(() => _show(day)),
            ),
            const Divider(height: 1),
            // The overview scrolls together with the timeline, so that large
            // text never squeezes the timeline off the screen.
            Expanded(
              child: CustomScrollView(
                // A new day starts empty and at the top, never with the
                // previous day's figures or items.
                key: ValueKey(day),
                slivers: [
                  SliverToBoxAdapter(
                    child: OverviewPanel(
                      localDate: localDateOf(day),
                      onTap: _openReview,
                    ),
                  ),
                  // The daily checks are for today only.
                  if (day == _today())
                    SliverToBoxAdapter(
                      child: DailyChecks(
                        localDate: localDateOf(day),
                        onNewDay: _followToday,
                      ),
                    ),
                  // Glucose is a graph above the timeline, never one row per
                  // reading (FR-20). A day without readings has none.
                  SliverToBoxAdapter(
                    child: ReadingsBuilder(
                      firstDate: localDateOf(day),
                      lastDate: localDateOf(day),
                      builder: (context, readings) => readings.isEmpty
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                              child: GlucoseDayChart(readings: readings),
                            ),
                    ),
                  ),
                  StreamBuilder<List<TimelineItem>>(
                    stream: _items,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(child: Text(Strings.openDataFailed)),
                        );
                      }
                      final items = snapshot.data;
                      // Nothing yet: the first result takes only a moment.
                      if (items == null) {
                        return const SliverToBoxAdapter();
                      }
                      final visible = itemsOfTypes(items, {
                        for (final type in TimelineItemType.values)
                          if (!_hidden.contains(type)) type,
                      });
                      // Not the same as a day with nothing logged.
                      if (visible.isEmpty && items.isNotEmpty) {
                        return SliverToBoxAdapter(
                          child: AllHidden(
                            onShowAll: () => setState(() => _hidden = const {}),
                          ),
                        );
                      }
                      return TimelineList(
                        items: visible,
                        onAdd: _add,
                        onOpen: _open,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
