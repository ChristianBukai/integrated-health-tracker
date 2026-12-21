import 'dart:math' as math;

import '../models/nutrient_totals.dart';
import '../strings.dart';
import 'clock.dart';
import 'record_time.dart';
import 'units_formatter.dart';

/// The input rules of SPEC §10.1 as pure functions (DESIGN §3).
///
/// Each one returns the message to show next to the field, or null if the
/// input is fine. The limits only catch typing mistakes; they never judge a
/// value.
///
/// Functions that take a `String` check what was typed into a field. Where a
/// value can be typed in another unit (water, weight), the limit is also a
/// function of the value in the stored unit, to be called after converting.
abstract final class Validation {
  /// How far after "now" a record may lie (DESIGN §6.6, rule 6).
  static const futureTolerance = Duration(minutes: 5);

  static const maxNameLength = 100;
  static const maxUnitLength = 20;
  static const maxNotesLength = 500;
  static const maxMealReminderTimes = 6;

  // A number, with "." or "," before the decimals. A minus sign is read too,
  // so that a negative number gets the message of the rule it breaks.
  static final _number = RegExp(r'^-?([0-9]+([.,][0-9]*)?|[.,][0-9]+)$');

  /// The number typed into a field, or null if the text is not one.
  static double? parseNumber(String? text) {
    final trimmed = text?.trim() ?? '';
    if (!_number.hasMatch(trimmed)) return null;
    return double.parse(trimmed.replaceAll(',', '.'));
  }

  static bool _isBlank(String? text) => (text?.trim() ?? '').isEmpty;

  /// A field that must hold a number. [check] applies the field's own limit.
  static String? _requiredNumber(
    String? text,
    String? Function(double value) check, {
    String emptyMessage = Strings.fieldRequired,
  }) {
    if (_isBlank(text)) return emptyMessage;
    final value = parseNumber(text);
    return value == null ? Strings.numberNotZeroOrMore : check(value);
  }

  /// A field that may be left empty, and otherwise holds 0 or more, up to
  /// [max] if there is one.
  static String? _optionalNumber(
    String? text, {
    double? max,
    String? aboveMaxMessage,
  }) {
    if (_isBlank(text)) return null;
    final value = parseNumber(text);
    if (value == null || value < 0) return Strings.numberNotZeroOrMore;
    return max != null && value > max ? aboveMaxMessage : null;
  }

  // Required fields and text lengths.

  /// Anything required that is picked rather than typed, such as a time.
  static String? requiredValue(Object? value) =>
      value == null || (value is String && _isBlank(value))
      ? Strings.fieldRequired
      : null;

  static String? requiredName(String? text) =>
      _isBlank(text) ? Strings.nameRequired : optionalName(text);

  static String? optionalName(String? text) =>
      _atMost(text, maxNameLength, Strings.nameTooLong);

  static String? requiredUnit(String? text) =>
      _isBlank(text) ? Strings.fieldRequired : optionalUnit(text);

  static String? optionalUnit(String? text) =>
      _atMost(text, maxUnitLength, Strings.unitTooLong);

  static String? notes(String? text) =>
      _atMost(text, maxNotesLength, Strings.notesTooLong);

  // Text is trimmed before saving. Characters are counted as the database
  // counts them, so that an emoji is one, not two.
  static String? _atMost(String? text, int length, String message) =>
      (text?.trim().runes.length ?? 0) > length ? message : null;

  // Times.

  /// A record (for sleep, its end) may not lie more than 5 minutes ahead.
  /// [entered] is a wall time (see [Clock]).
  static String? notInFuture(DateTime entered, Clock clock) {
    final latest = clock.now().add(futureTolerance).millisecondsSinceEpoch;
    return momentOf(entered, clock) > latest ? Strings.timeInFuture : null;
  }

  /// The whole rule for the time of a new record: not in the future, and on a
  /// day other than today only once the user has set or confirmed the time.
  static String? eventTime(
    DateTime entered, {
    required bool confirmed,
    required Clock clock,
  }) {
    final future = notInFuture(entered, clock);
    if (future != null) return future;
    final isToday = localDateOf(entered) == localDateOf(clock.localNow());
    return isToday || confirmed ? null : Strings.timeNotConfirmed;
  }

  // Water.

  /// An amount typed in [unit]. The limit applies to the millilitres it
  /// stands for (DESIGN §6.5).
  static String? waterAmount(String? text, {WaterUnit unit = WaterUnit.ml}) =>
      _requiredNumber(
        text,
        (value) => waterMl(UnitsFormatter.waterToMl(value, unit)),
      );

  /// The limit of one water entry. Water is stored in whole millilitres, so
  /// what rounds to 0 is refused too.
  static String? waterMl(double ml) =>
      ml > 0 && ml <= 5000 && ml.round() > 0 ? null : Strings.waterOutOfRange;

  // Insulin.

  static String? insulinUnits(String? text) => _requiredNumber(
    text,
    (units) => units > 0 && units <= 100 ? null : Strings.insulinOutOfRange,
    // AC-14.2 gives an empty amount the same message.
    emptyMessage: Strings.insulinOutOfRange,
  );

  // Exercise.

  /// Whole minutes, 1 to 600.
  static String? exerciseMinutes(String? text) => _requiredNumber(
    text,
    (minutes) =>
        minutes >= 1 && minutes <= 600 && minutes == minutes.roundToDouble()
        ? null
        : Strings.durationOutOfRange,
  );

  // Meals.

  static String? foodQuantity(String? text) => _requiredNumber(
    text,
    (quantity) => quantity > 0 ? null : Strings.quantityNotPositive,
  );

  static String? kcal(String? text) =>
      _optionalNumber(text, max: 5000, aboveMaxMessage: Strings.kcalOutOfRange);

  /// Protein, carbohydrates and fat.
  static String? macroGrams(String? text) => _optionalNumber(
    text,
    max: 1000,
    aboveMaxMessage: Strings.macroOutOfRange,
  );

  /// Any other optional number: fibre, the micronutrients, supplement amounts.
  static String? optionalAmount(String? text) => _optionalNumber(text);

  /// The amount of a supplement record. It may be left empty, unless the record
  /// holds micronutrient values ([hasNutrients]): without an amount there is
  /// nothing to multiply them by (SPEC §10.1).
  static String? supplementAmount(String? text, {required bool hasNutrients}) =>
      hasNutrients && _isBlank(text)
      ? Strings.fieldRequired
      : optionalAmount(text);

  /// The unit of a saved supplement. It may be left empty, unless micronutrient
  /// values are filled in ([hasNutrients]): they are the content of one piece
  /// of that unit (SPEC §10.1).
  static String? savedSupplementUnit(
    String? text, {
    required bool hasNutrients,
  }) => hasNutrients && _isBlank(text)
      ? Strings.fieldRequired
      : optionalUnit(text);

  /// The usual amount of a saved supplement. It may be left empty, unless the
  /// daily check is on and micronutrient values are filled in
  /// ([dailyCheckWithNutrients]): ticking the box has no form to ask for the
  /// amount the values are multiplied by (SPEC §10.1).
  static String? savedSupplementAmount(
    String? text, {
    required bool dailyCheckWithNutrients,
  }) => dailyCheckWithNutrients && _isBlank(text)
      ? Strings.fieldRequired
      : optionalAmount(text);

  /// The field of one nutrient of a food item. Every one may be left empty.
  static String? nutrient(Nutrient nutrient, String? text) =>
      switch (nutrient) {
        Nutrient.kcal => kcal(text),
        Nutrient.protein || Nutrient.carbs || Nutrient.fat => macroGrams(text),
        _ => optionalAmount(text),
      };

  /// The limits of one food item's values, for a food that was not typed in
  /// but calculated, by multiplying a saved meal by its servings.
  static String? foodValues(FoodItem food) {
    if ((food.nutrients[Nutrient.kcal] ?? 0) > 5000) {
      return Strings.kcalOutOfRange;
    }
    const macros = [Nutrient.protein, Nutrient.carbs, Nutrient.fat];
    return macros.any((macro) => (food.nutrients[macro] ?? 0) > 1000)
        ? Strings.macroOutOfRange
        : null;
  }

  // The calorie check (SPEC §6.3, DESIGN §6.7).

  /// The values the calorie check reads.
  static const calorieCheckNutrients = [
    Nutrient.kcal,
    Nutrient.protein,
    Nutrient.carbs,
    Nutrient.fat,
    Nutrient.fibre,
  ];

  /// The message to show next to the calories if [values] contradict each
  /// other. It is for values that are already within the limits of their own
  /// fields. Without calories nothing is checked.
  static String? calorieCheck(Map<Nutrient, double> values) {
    final kcal = values[Nutrient.kcal];
    if (kcal == null) return null;
    final protein = values[Nutrient.protein];
    final carbs = values[Nutrient.carbs];
    final fat = values[Nutrient.fat];
    final macros = 4 * (protein ?? 0.0) + 4 * (carbs ?? 0.0) + 9 * (fat ?? 0.0);
    // Binary arithmetic can leave a value that is exactly on the margin a hair
    // outside it. Such a hair is accepted.
    final margin = math.max(20.0, kcal / 10) + 1e-9;
    if (macros - kcal > margin) return Strings.macrosAboveCalories(macros);
    if (protein == null || carbs == null || fat == null) return null;
    final most = macros + 2 * (values[Nutrient.fibre] ?? 0.0);
    return kcal - most > margin ? Strings.caloriesAboveValues(most) : null;
  }

  /// The calorie check of every food of a list: the message of the first one
  /// that fails, with its name.
  static String? foodCalories(Iterable<FoodItem> foods) {
    for (final food in foods) {
      final message = calorieCheck(food.nutrients);
      if (message != null) return Strings.foodProblem(food.name, message);
    }
    return null;
  }

  static String? mealItemCount(int count) =>
      count > 0 ? null : Strings.mealWithoutItems;

  static String? servings(String? text) => _requiredNumber(
    text,
    (servings) =>
        servings > 0 && servings <= 10 ? null : Strings.servingsOutOfRange,
  );

  // Sleep. Times are moments, in milliseconds since 1970 UTC.

  static String? sleepSpan(int startUtc, int endUtc) {
    if (endUtc <= startUtc) return Strings.wakeNotAfterSleep;
    return endUtc - startUtc > Duration.millisecondsPerDay
        ? Strings.sleepTooLong
        : null;
  }

  /// [others] are the other sleep records. One may end at the very moment the
  /// next one starts.
  static String? sleepOverlap(
    int startUtc,
    int endUtc,
    Iterable<({int startUtc, int endUtc})> others,
  ) => others.any((other) => startUtc < other.endUtc && other.startUtc < endUtc)
      ? Strings.sleepOverlaps
      : null;

  // Weight.

  /// A weight typed in [unit]. The limit applies to the kilograms it stands
  /// for, and the message names the limits in [unit].
  static String? weight(String? text, {WeightUnit unit = WeightUnit.kg}) =>
      _requiredNumber(
        text,
        (value) => weightKg(
          UnitsFormatter.weightToKg(value, unit),
          enteredInPounds: unit == WeightUnit.lb,
        ),
      );

  /// The limit of one weight, in kg. [enteredInPounds] only changes the
  /// wording of the message.
  static String? weightKg(double kg, {bool enteredInPounds = false}) {
    if (kg >= 20 && kg <= 400) return null;
    return enteredInPounds
        ? Strings.weightOutOfRangeLb
        : Strings.weightOutOfRangeKg;
  }

  // Targets.

  /// Empty means "no target".
  static String? target(String? text) {
    if (_isBlank(text)) return null;
    final value = parseNumber(text);
    // Hundreds of digits read as infinity, which is not a number to store.
    return value != null && value > 0 && value.isFinite
        ? null
        : Strings.targetNotPositive;
  }

  static String? waterTarget(String? text, {WaterUnit unit = WaterUnit.ml}) {
    final error = target(text);
    if (error != null || _isBlank(text)) return error;
    return waterTargetMl(UnitsFormatter.waterToMl(parseNumber(text)!, unit));
  }

  /// The limit of the water target. It is stored in whole millilitres, so what
  /// rounds to 0 is refused too.
  static String? waterTargetMl(double ml) =>
      ml.isFinite && ml.round() > 0 ? null : Strings.targetNotPositive;

  // Reminders. Times of day are minutes after midnight.

  static String? reminderHours(int fromMinute, int toMinute) =>
      fromMinute < toMinute ? null : Strings.startNotBeforeEnd;

  static String? mealReminderTimes(List<int> minutes) =>
      minutes.isNotEmpty &&
          minutes.length <= maxMealReminderTimes &&
          minutes.toSet().length == minutes.length
      ? null
      : Strings.mealTimesInvalid;
}
