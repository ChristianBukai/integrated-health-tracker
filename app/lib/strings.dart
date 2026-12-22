import 'package:intl/intl.dart';

import 'data/tables/exercise.dart';
import 'data/tables/meals.dart';
import 'models/nutrient_totals.dart';

/// ALL user-visible text of the app, in English (DESIGN §16, review R-07).
///
/// Screens never write their own text; they use these constants. The safety
/// test `test/safety/forbidden_terms_test.dart` reads this file and checks
/// every string in it (DESIGN §17.5).
abstract final class Strings {
  static const appTitle = 'Integrated Health Tracker';

  // Bottom navigation bar and screen titles.
  static const tabToday = 'Today';
  static const tabGlucose = 'Glucose';
  static const tabSummaries = 'Summaries';
  static const tabSettings = 'Settings';

  // Opening the database (SPEC §10.2).
  static const openDataFailed = "Couldn't open your data.";
  static const tryAgain = 'Try again';

  // Dashboard: the date header and the timeline.
  static const goToToday = 'Today';
  static const previousDay = 'Previous day';
  static const nextDay = 'Next day';
  static const chooseDate = 'Choose a date';
  static const nothingLogged = 'Nothing logged';

  // The timeline's type filter (FR-10). It only hides records from view.
  static const filter = 'Filter';
  static const filterOn = 'Filter on';
  static const filterTitle = 'Show on the timeline';
  static const showAll = 'Show all';
  static const allHidden = 'The filter hides everything logged on this day.';

  /// A day, for example "Tue, 10 Mar 2026".
  static String day(DateTime day) =>
      DateFormat('EEE, d MMM yyyy', 'en_US').format(day);

  /// A time of day on the 24-hour clock, for example "08:05".
  static String timeOfDay(DateTime time) =>
      DateFormat('HH:mm', 'en_US').format(time);

  // Units (SPEC §9.3) and Settings → Units. The units formatter converts and
  // rounds the numbers.
  static const unitMgDl = 'mg/dL';
  static const unitMmolL = 'mmol/L';
  static const unitKg = 'kg';
  static const unitLb = 'lb';
  static const unitMl = 'ml';
  static const unitFlOz = 'fl oz';
  static const unitFlOzUs = 'fl oz (US)';
  static const unitsTitle = 'Units';
  static const unitsHelp =
      'Changing a unit changes only how values are shown and typed. Saved '
      'records stay as they are.';
  static const glucoseUnitLabel = 'Glucose';

  /// A number with its unit, for example "80.0 kg".
  static String valueWithUnit(String number, String unit) => '$number $unit';

  /// An amount against its target, for example "1,250 / 2,000 ml".
  static String amountOfTarget(String amount, String target) =>
      '$amount / $target';

  // Timeline items.
  static const typeWater = 'Water';
  static const typeInsulin = 'Insulin';
  static const typeExercise = 'Exercise';
  static const typeSleep = 'Sleep';
  static const typeWeight = 'Weight';
  static const typeSupplement = 'Supplement';
  static const typeMeal = 'Meal';

  /// When a sleep began and ended, for example "23:00 – 07:00".
  static String sleepTimes(DateTime start, DateTime end) =>
      '${timeOfDay(start)} – ${timeOfDay(end)}';

  /// The amount of an insulin event exactly as recorded, for example
  /// "4.5 units".
  static String insulinAmount(double units) =>
      '${plainNumber(units)} ${units == 1 ? 'unit' : 'units'}';

  /// The amount of a supplement with its unit, as recorded, for example
  /// "1000 IU". Either may be missing; null if both are.
  ///
  /// "tablet" and "capsule" are shown in the plural unless the amount is 1:
  /// "1 tablet", "2 tablets" (DESIGN §6.8). Any other unit is shown as typed.
  static String? supplementAmount(double? amount, String? unit) {
    final shownUnit = unit == null || amount == null || amount == 1
        ? unit
        : _pluralUnit(unit);
    final parts = [if (amount != null) plainNumber(amount), ?shownUnit];
    return parts.isEmpty ? null : parts.join(' ');
  }

  static String _pluralUnit(String unit) {
    final lower = unit.trim().toLowerCase();
    return lower == unitTablet || lower == unitCapsule ? '${unit}s' : unit;
  }

  /// A typed number again: no thousands separator and no needless zeros.
  static String plainNumber(double number) =>
      NumberFormat('0.##########', 'en_US').format(number);

  /// A length of time, for example "45 min" or "1 h 30 min" (DESIGN §6.5).
  static String duration(int minutes) =>
      minutes < 60 ? '$minutes min' : '${minutes ~/ 60} h ${minutes % 60} min';

  /// Several details on one line. Those that are missing are left out.
  static String details(List<String?> parts) => parts.nonNulls.join(' · ');

  /// Several lines of details. Empty ones are left out.
  static String lines(List<String> parts) =>
      parts.where((part) => part.isNotEmpty).join('\n');

  // The meal form and the food item form. The meal types are listed in the
  // order they are offered.
  static const mealTypeLabel = 'Meal type (optional)';
  static const mealTypeName = 'Meal type';
  static const mealTypes = {
    MealType.breakfast: 'Breakfast',
    MealType.lunch: 'Lunch',
    MealType.dinner: 'Dinner',
    MealType.snack: 'Snack',
  };
  static const mealNameLabel = 'Name';
  static const mealNameOptionalLabel = 'Name (optional)';

  /// The unit of the one food that a simple meal is stored as (SPEC §6.3).
  static const servingUnit = 'serving';
  static const foodItemsTitle = 'Food items';
  static const addFoodItem = 'Add food item';
  static const removeFoodItem = 'Remove food item';
  static const foodItemTitle = 'Food item';
  static const foodNameLabel = 'Name';
  static const quantityLabel = 'Quantity';
  static const quantityUnitLabel = 'Unit';
  static const nutrientsHeading = 'Nutrients (all optional)';
  static const moreNutrients = 'More nutrients';
  static const addItem = 'Add item';
  static const updateItem = 'Update item';
  static const totalTitle = 'Total';

  /// A quantity of a food with the user's unit, for example "60 g".
  static String quantity(double quantity, String unit) =>
      '${plainNumber(quantity)} $unit';

  // Saved meals: using one, saving one and Settings → Saved meals.
  static const savedMealsTitle = 'Saved meals';
  static const savedMealTitle = 'Saved meal';
  static const useSavedMeal = 'Use saved meal';
  static const chooseSavedMealTitle = 'Choose a saved meal';
  static const saveAsSavedMeal = 'Save as saved meal';
  static const savedMealNameLabel = 'Saved meal name';
  static const savedMealCreated = 'Added to saved meals';
  static const noSavedMeals =
      'No saved meals yet. "$saveAsSavedMeal" on the meal form adds one.';
  static const servingsLabel = 'Servings';
  static const servingsHelp =
      "Multiplies the saved meal's foods. Foods you add or change are not "
      'multiplied.';
  static const servingsHelpSimple =
      'The values below are for one serving. They are multiplied by the '
      'servings when saved.';
  static const deleteSavedMeal = 'Delete saved meal';
  static const deleteSavedMealTitle = 'Delete this saved meal?';
  static const deleteSavedMealMessage =
      'Meals already logged from it are kept.';

  static String foodCount(int count) => count == 1 ? '1 food' : '$count foods';

  /// A message about one food of a list, for example
  /// "Oats: Enter a value between 0 and 5,000 kcal."
  static String foodProblem(String food, String message) => '$food: $message';

  // Nutrients (SPEC §9.3).
  static const nutrientNames = {
    Nutrient.kcal: 'Calories',
    Nutrient.protein: 'Protein',
    Nutrient.carbs: 'Carbohydrates',
    Nutrient.fat: 'Fat',
    Nutrient.fibre: 'Fibre',
    Nutrient.sodium: 'Sodium',
    Nutrient.potassium: 'Potassium',
    Nutrient.calcium: 'Calcium',
    Nutrient.magnesium: 'Magnesium',
    Nutrient.iron: 'Iron',
    Nutrient.vitaminA: 'Vitamin A',
    Nutrient.vitaminC: 'Vitamin C',
    Nutrient.vitaminD: 'Vitamin D',
    Nutrient.vitaminE: 'Vitamin E',
    Nutrient.vitaminK: 'Vitamin K',
    Nutrient.vitaminB6: 'Vitamin B6',
    Nutrient.vitaminB12: 'Vitamin B12',
    Nutrient.folate: 'Folate',
  };
  static const nutrientUnits = {
    NutrientUnit.kcal: 'kcal',
    NutrientUnit.g: 'g',
    NutrientUnit.mg: 'mg',
    NutrientUnit.ug: 'µg',
  };

  /// The label of a nutrient's field, for example "Protein (g)".
  static String nutrientFieldLabel(Nutrient nutrient) =>
      '${nutrientNames[nutrient]} (${nutrientUnits[nutrient.unit]})';

  /// A nutrient amount with its unit, rounded for display only: energy to a
  /// whole number, everything else to one decimal (DESIGN §6.5).
  static String nutrientAmount(Nutrient nutrient, double amount) =>
      '${_nutrientNumber(nutrient, amount)} ${nutrientUnits[nutrient.unit]}';

  static String _nutrientNumber(Nutrient nutrient, double amount) {
    final whole = nutrient.unit == NutrientUnit.kcal;
    final scale = whole ? 1 : 10;
    // Adding decimals in binary can leave 2.25 a hair below itself. Those last
    // digits are dropped first, so that a half goes up, as §6.5 says.
    final rounded =
        double.parse((amount * scale).toStringAsFixed(6)).roundToDouble() /
        scale;
    return NumberFormat(whole ? '#,##0' : '#,##0.0', 'en_US').format(rounded);
  }

  /// One nutrient of one food item on a line, for example "Protein 8.0 g".
  /// Energy is named by its unit alone.
  static String namedNutrient(Nutrient nutrient, double amount) =>
      nutrient == Nutrient.kcal
      ? nutrientAmount(nutrient, amount)
      : '${nutrientNames[nutrient]} ${nutrientAmount(nutrient, amount)}';

  // Totals. What is not recorded is shown as a dash, never as 0 (§6.7).
  static const notRecorded = '— (not recorded)';
  static const incompleteMark = '(incomplete)';

  /// A total in a list of totals.
  static String nutrientTotal(Nutrient nutrient, NutrientTotal total) {
    final amount = total.amount;
    if (amount == null) return notRecorded;
    final text = nutrientAmount(nutrient, amount);
    return total.incomplete ? '$text $incompleteMark' : text;
  }

  /// The energy of a meal on the timeline: "320 kcal", or "— kcal".
  static String mealEnergy(NutrientTotal total) => total.amount == null
      ? '— ${nutrientUnits[NutrientUnit.kcal]}'
      : nutrientTotal(Nutrient.kcal, total);

  /// A macronutrient of a meal on the timeline: "Carbs 49.6 g", or "Carbs —".
  static String mealMacro(Nutrient nutrient, NutrientTotal total) {
    final name = nutrient == Nutrient.carbs ? 'Carbs' : nutrientNames[nutrient];
    final value = total.amount == null ? '—' : nutrientTotal(nutrient, total);
    return '$name $value';
  }

  // The overview on the dashboard and the nutrition review. Figures are
  // neutral numbers: nothing here rates or judges them (AC-02.6).
  static const nutritionReviewTitle = 'Nutrition review';

  /// A day's total in the overview against its target, for example
  /// "1,650 / 2,000 kcal". Without a target it is the total alone.
  static String overviewNutrient(
    Nutrient nutrient,
    NutrientTotal total,
    double? target,
  ) {
    final amount = total.amount;
    final figures = [
      amount == null ? '—' : _nutrientNumber(nutrient, amount),
      if (target != null) _nutrientNumber(nutrient, target),
    ].join(' / ');
    final text = '$figures ${nutrientUnits[nutrient.unit]}';
    return total.incomplete ? '$text $incompleteMark' : text;
  }

  // The lines of one nutrient in the nutrition review.
  static String consumedLine(Nutrient nutrient, NutrientTotal total) =>
      'consumed ${nutrientTotal(nutrient, total)}';
  static String targetLine(Nutrient nutrient, double target) =>
      'target ${nutrientAmount(nutrient, target)}';

  /// "remaining 350 kcal" or "exceeded by 150 kcal"; null without a target.
  static String? progressLine(Nutrient nutrient, Progress progress) =>
      switch (progress) {
        NoTarget() => null,
        Remaining(:final amount) =>
          'remaining ${nutrientAmount(nutrient, amount)}',
        Exceeded(:final amount) =>
          'exceeded by ${nutrientAmount(nutrient, amount)}',
      };

  // Adding an entry: the button, the forms and saving them.
  static const add = 'Add';
  static const save = 'Save';
  static const saved = 'Saved';
  static const saveFailed = "Couldn't save. Please try again.";
  static const dateLabel = 'Date';
  static const timeLabel = 'Time';
  static const waterQuickAdd = 'Quick add';
  static const waterOtherAmount = 'Other amount';
  static const notesLabel = 'Notes';

  // Settings → Targets. The nutrient fields are labelled with
  // [nutrientFieldLabel].
  static const targetsTitle = 'Targets';
  static const targetsHelp =
      'Daily targets of your own, all optional. Leave a field empty for no '
      'target. A change applies from today; earlier days keep the target they '
      'had.';
  static String waterTargetLabel(String unit) => '$typeWater ($unit)';

  // The supplement form.
  static const supplementNameLabel = 'Name';
  static const supplementAmountLabel = 'Amount (optional)';
  static const supplementUnitLabel = 'Unit (optional)';
  static const useSavedSupplement = 'Use saved supplement';

  // The micronutrients of a supplement: listed on its form, and on its detail
  // view. They are those of one piece, multiplied by the amount (DESIGN §6.8).
  static const supplementCountedTitle = 'Nutrients counted, per piece';
  static const supplementCountedNote =
      'The totals multiply these by the amount. Changing the name or the unit '
      'removes them.';
  static const supplementNutrientsTitle = 'Nutrients counted';

  /// One nutrient of a supplement record: the amount of pieces times the value
  /// of one piece, for example "84.0 mg (2 × 42.0 mg)".
  static String supplementNutrientLine(
    Nutrient nutrient,
    double pieces,
    double perPiece,
  ) =>
      '${nutrientAmount(nutrient, pieces * perPiece)} '
      '(${plainNumber(pieces)} × ${nutrientAmount(nutrient, perPiece)})';

  /// One nutrient of one piece on the supplement form, for example
  /// "Magnesium 42.0 mg".
  static String supplementPieceLine(Nutrient nutrient, double perPiece) =>
      namedNutrient(nutrient, perPiece);

  // Saved supplements: Settings → Saved supplements and the picker. One entry
  // is one piece (SPEC §6.9); the list never says how many to take.
  static const savedSupplementsTitle = 'Saved supplements';
  static const savedSupplementTitle = 'Saved supplement';
  static const newSavedSupplementTitle = 'New saved supplement';
  static const chooseSavedSupplementTitle = 'Choose a saved supplement';
  static const addSavedSupplement = 'Add saved supplement';
  static const savedSupplementsHelp =
      'Each entry is one piece, for example one tablet or one capsule. When '
      'you log one, you only say how many pieces you took.';
  static const savedSupplementNameLabel = 'Name';
  static const savedSupplementAmountLabel = 'Usual amount (optional)';
  static const savedSupplementUnitLabel = 'Unit (optional)';
  static const savedSupplementDailyCheckLabel = 'Daily check';
  static const savedSupplementDailyCheckNote =
      "Shows this supplement with a tick box on today's Today screen. Ticking "
      'it logs the supplement.';
  static const savedSupplementNutrientsNote =
      'The values below are for one piece. They are multiplied by the amount '
      'you log, and added to the nutrients of the day.';
  static const noSavedSupplements =
      'No saved supplements yet. "$addSavedSupplement" adds one.';
  static const deleteSavedSupplement = 'Delete saved supplement';
  static const deleteSavedSupplementTitle = 'Delete this saved supplement?';
  static const deleteSavedSupplementMessage =
      'Supplements already logged from it are kept.';

  // The daily checks on today's Today screen (DESIGN §8.5).
  static const dailyChecksTitle = 'Daily checks';

  // The starter list of saved supplements (DESIGN §6.8). The units are stored
  // as written here.
  static const unitTablet = 'tablet';
  static const unitCapsule = 'capsule';
  static const unitGram = 'g';
  static const starterAshwagandha = 'Ashwagandha 500 mg (GymBeam)';
  static const starterCreatine = 'Creatine';
  static const starterMagnesium = 'Magnesium bisglycinate (GymBeam)';
  static const starterMensEssentials = "Men's Essentials (GymBeam)";
  static const starterOmega3 = 'Omega 3 (GymBeam)';
  static const starterVitalityComplex = 'Vitality Complex (GymBeam)';
  static const starterVitaminD3 = 'Vitamin D3 Plus 5600 IU (My Power Way)';

  // The sleep form, and the names of its fields in the detail view. The wake
  // date and time are the record's own date and time.
  static const sleepDateLabel = 'Sleep date';
  static const sleepTimeLabel = 'Sleep time';
  static const wakeDateLabel = 'Wake date';
  static const wakeTimeLabel = 'Wake time';

  // The weight form and the weight history under Settings.
  static const weightLabel = 'Weight';
  static const weightHistoryTitle = 'Weight history';
  static const noWeights = 'No weights logged yet';

  /// A date and time on one line, for example "Tue, 10 Mar 2026, 07:00".
  static String dayAndTime(DateTime time) => '${day(time)}, ${timeOfDay(time)}';

  // What the detail view calls the fields that a form marks as optional.
  static const insulinTypeName = 'Insulin type or name';
  static const customName = 'Name';
  static const intensityName = 'Intensity';

  // The insulin form.
  static const unitUnits = 'units';
  static const insulinTypeLabel = 'Insulin type or name (optional)';

  // The exercise form. The names are listed in the order they are offered.
  static const startTimeLabel = 'Start time';
  static const activityTypeLabel = 'Activity type';
  static const activityTypes = {
    ActivityType.strength: 'Gym/strength',
    ActivityType.cardio: 'Cardio',
    ActivityType.walking: 'Walking',
    ActivityType.other: 'Other',
  };
  static const customNameLabel = 'Name (optional)';
  static const durationLabel = 'Duration';
  static const unitMinutes = 'min';
  static const intensityLabel = 'Intensity (optional)';
  static const intensities = {
    ExerciseIntensity.low: 'Low',
    ExerciseIntensity.moderate: 'Moderate',
    ExerciseIntensity.high: 'High',
  };

  // Looking at one record, changing it and deleting it.
  static const amountLabel = 'Amount';
  static const edit = 'Edit';
  static const delete = 'Delete';
  static const cancel = 'Cancel';
  static const deleteConfirmTitle = 'Delete this entry?';
  static const deleteConfirmMessage = "This can't be undone.";
  static const deleteFailed = "Couldn't delete. Please try again.";

  // Validation messages, exactly as in SPEC §10.1.
  static const nameRequired = 'Please enter a name.';
  static const fieldRequired = 'This field is required.';
  static const timeInFuture = "Time can't be in the future.";
  static const timeNotConfirmed = 'Please confirm the time.';
  static const numberNotZeroOrMore = 'Enter a number of 0 or more.';
  static const insulinOutOfRange = 'Enter an amount between 0 and 100 units.';
  static const quantityNotPositive = 'Enter a quantity greater than 0.';
  static const kcalOutOfRange = 'Enter a value between 0 and 5,000 kcal.';
  static const macroOutOfRange = 'Enter a value between 0 and 1,000 g.';
  static String macrosAboveCalories(double sum) =>
      'Protein, carbs and fat add up to about '
      '${_nutrientNumber(Nutrient.kcal, sum)} kcal, which is more than the '
      'calories.';
  static String caloriesAboveValues(double sum) =>
      'The calories are much higher than the other values add up to (about '
      '${_nutrientNumber(Nutrient.kcal, sum)} kcal).';
  static const mealWithoutItems = 'Add at least one food item.';
  static const servingsOutOfRange = 'Enter servings between 0 and 10.';
  static const waterOutOfRange = 'Enter an amount between 0 and 5,000 ml.';
  static const durationOutOfRange =
      'Enter a duration between 1 and 600 minutes.';
  static const wakeNotAfterSleep = 'Wake time must be after sleep time.';
  static const sleepTooLong = "Sleep can't be longer than 24 hours.";
  static const sleepOverlaps = 'This overlaps another sleep record.';
  static const weightOutOfRangeKg = 'Enter a weight between 20 and 400 kg.';
  static const weightOutOfRangeLb = 'Enter a weight between 44.1 and 881.8 lb.';
  static const targetNotPositive = 'Enter a number greater than 0.';
  static const startNotBeforeEnd =
      'The start time must be before the end time.';
  static const mealTimesInvalid = 'Add between 1 and 6 different times.';
  static const nameTooLong = 'Keep it under 100 characters.';
  static const unitTooLong = 'Keep it under 20 characters.';
  static const notesTooLong = 'Keep notes under 500 characters.';

  // The Summaries tab. Counts, sums and averages only: nothing rates or
  // interprets them (AC-22.5).
  static const summaryWeek = 'Week';
  static const summaryMonth = 'Month';
  static const previousWeek = 'Previous week';
  static const nextWeek = 'Next week';
  static const previousMonth = 'Previous month';
  static const nextMonth = 'Next month';
  static const thisWeek = 'This week';
  static const thisMonth = 'This month';
  static const noRecordsInPeriod = 'No records in this period.';
  static const averageSleepTitle = 'Average sleep';
  static const exerciseSummaryTitle = typeExercise;
  static const weightSummaryTitle = typeWeight;
  static const supplementSummaryTitle = 'Supplements';

  /// The title of an average of one nutrient, for example "Average daily
  /// calories".
  static String averageDailyNutrient(Nutrient nutrient) =>
      'Average daily ${nutrientNames[nutrient]!.toLowerCase()}';
  static const averageDailyWater = 'Average daily water';

  /// What an average covers, for example "avg over 5 of 7 days".
  static String averageCoverage(int daysWithData, int periodDays) =>
      'avg over $daysWithData of $periodDays days';

  /// The sessions and minutes of exercise, for example "3 sessions, 135 min".
  static String exerciseTotals(int sessions, int minutes) =>
      '$sessions ${sessions == 1 ? 'session' : 'sessions'}, '
      '${NumberFormat('#,##0', 'en_US').format(minutes)} min';

  /// The first and the last weight of a period, for example
  /// "first 80.0 kg · last 79.2 kg".
  static String firstAndLastWeight(String first, String last) =>
      'first $first · last $last';

  /// The number of supplement records, for example "4 records".
  static String supplementRecords(int count) =>
      '$count ${count == 1 ? 'record' : 'records'}';

  // Glucose in the summaries: plain statistics, with no interpretation
  // (AC-23.3).
  static const glucoseSummaryTitle = glucoseUnitLabel;

  /// The number of readings, for example "Readings: 1,234".
  static String glucoseReadingCount(int count) =>
      'Readings: ${NumberFormat('#,##0', 'en_US').format(count)}';

  /// The mean, lowest and highest value, each with its unit already attached.
  static String glucoseAverage(String value) => 'Average: $value';
  static String glucoseLowest(String value) => 'Lowest: $value';
  static String glucoseHighest(String value) => 'Highest: $value';

  /// The days of the period with a reading, for example "Days with readings:
  /// 5 of 7".
  static String glucoseDaysWithReadings(int days, int periodDays) =>
      'Days with readings: $days of $periodDays';

  /// A week, for example "9 – 15 Mar 2026" or "30 Mar – 5 Apr 2026".
  static String weekRange(DateTime first, DateTime last) {
    String format(String pattern, DateTime date) =>
        DateFormat(pattern, 'en_US').format(date);
    if (first.year != last.year) {
      return '${format('d MMM yyyy', first)} – ${format('d MMM yyyy', last)}';
    }
    if (first.month != last.month) {
      return '${format('d MMM', first)} – ${format('d MMM yyyy', last)}';
    }
    return '${first.day} – ${format('d MMM yyyy', last)}';
  }

  /// A month, for example "March 2026".
  static String monthName(DateTime day) =>
      DateFormat('MMMM yyyy', 'en_US').format(day);

  // Reminders (FR-48 to FR-50). The text of a reminder is the same for
  // everyone and says nothing about the user's health (AC-27.6).
  static const remindersTitle = 'Reminders';
  static const remindersHelp =
      'Simple reminders to drink water, to log your meals and to tick your '
      'daily checks. Each one comes at the times you set.';
  static const remindersUnavailable =
      'Reminders are available on the iPhone only.';
  static const waterReminderText = 'Time to drink some water';
  static const mealReminderText = 'Time to log your meal';
  static const waterRemindersLabel = 'Water reminders';
  static const mealRemindersLabel = 'Meal reminders';
  static const reminderEveryLabel = 'Repeat every';
  static const reminderStartLabel = 'Start time';
  static const reminderEndLabel = 'End time';
  static const mealTimesLabel = 'Reminder times';
  static const addReminderTime = 'Add a time';
  static const noReminderTimes = 'No times yet.';
  static const notificationsOff = 'Notifications are off for this app.';
  static const notificationsOffHelp =
      'Reminders will not appear until you turn notifications on. Open the '
      "iPhone's Settings app, tap Notifications, then $appTitle, and switch "
      'on Allow Notifications.';

  // The daily-check reminder (FR-48, FR-50): the one reminder that may name
  // the supplement (AC-27.10).
  static const dailyCheckRemindersLabel = 'Daily check reminder';
  static const dailyCheckReminderTimeLabel = 'Time';
  static const dailyCheckReminderHelp =
      'Asks once a day, at this time, whether you ticked your daily checks. '
      'Nothing comes once they are all ticked. The reminder is planned for each '
      'of the next 7 days and renewed whenever you open the app. If the app '
      'stays closed for longer, it stops until you open it again.';
  static String dailyCheckReminderOne(String name) =>
      'Did you take your $name today?';
  static const dailyCheckReminderMany = 'Did you take your supplements today?';

  /// A repeat interval, for example "120 min".
  static String reminderInterval(int minutes) => '$minutes min';

  /// A time of day given as minutes after midnight, on the 24-hour clock, for
  /// example 750 as "12:30".
  static String clockTime(int minuteOfDay) =>
      '${(minuteOfDay ~/ 60).toString().padLeft(2, '0')}:'
      '${(minuteOfDay % 60).toString().padLeft(2, '0')}';

  /// What VoiceOver says for the button that removes a reminder time.
  static String removeReminderTime(String time) => 'Remove $time';

  // Placeholder screens, replaced by later build steps.
  static const settingsPlaceholder = 'Your settings will appear here.';

  // Connecting Apple Health: the connect screen and Settings → Apple Health
  // (FR-11). iOS never says whether reading was allowed, so no text claims to
  // know (AC-07.6).
  static const appleHealthTitle = 'Apple Health';
  static const connectTitle = 'Connect Apple Health';
  static const connectReads =
      'The app reads one thing from Apple Health: your blood glucose. It reads '
      'nothing else.';
  static const connectWhy =
      'This is so that your glucose history can be kept next to your meals, '
      'insulin, exercise and other records. The readings are stored only on '
      'this phone.';
  static const connectReadOnly =
      'The app only reads. It never writes to Apple Health or changes '
      'anything there.';
  static const connectNext =
      'If you tap Continue, iOS asks you to allow reading, unless you have '
      'answered before. The app then imports the readings of the last 90 '
      'days.';
  static const continueConnect = 'Continue';
  static const notNow = 'Not now';
  static const done = 'Done';
  static const importing = 'Importing readings. Keep the app open.';
  static String readingsImported(int count) =>
      'Readings imported: ${NumberFormat('#,##0', 'en_US').format(count)}';
  static const noReadingsImported =
      'No new readings came in. There may be none, or reading may not be '
      'allowed.';
  static const accessRequestFailed = 'The access request did not finish.';
  static const glucoseUpdateFailed =
      "Couldn't update glucose data. Your existing data is unchanged.";
  static const appleHealthUnavailable =
      'Apple Health is not available on this device.';
  static const connectNotTried = 'You have not tried to connect yet.';
  static const connectTried = 'You have tried to connect.';
  static const accessNotShown =
      'iOS does not tell apps whether reading was allowed.';
  static const changeAccessHelp =
      "To change access, open the iPhone's Settings app, then Privacy & "
      'Security, Health, $appTitle. Or open the Health app, tap your picture, '
      'then Apps.';
  static const connect = 'Connect';

  // Glucose: the day graph, one reading, the Glucose tab and the line in the
  // overview. Numbers and times only: nothing rates or interprets a reading
  // (AC-08.5), and no text claims to know whether reading is allowed
  // (AC-07.6).
  static const importedFromAppleHealth = 'Imported from Apple Health';
  static const glucoseReadingTitle = 'Glucose reading';
  static const sourceName = 'Source';

  /// The heading of the graph, for example "Glucose (mg/dL)".
  static String glucoseGraphTitle(String unit) => '$glucoseUnitLabel ($unit)';

  /// What VoiceOver says for the graph.
  static String glucoseGraphDescription(int readings) =>
      'Glucose graph from midnight to midnight. Readings: '
      '${NumberFormat('#,##0', 'en_US').format(readings)}';
  static const tapGraph = 'Tap the graph to see a reading.';

  /// A time of day on the graph's time axis, where the end of the day is
  /// "24:00".
  static String hourOfDay(int hour) => '${hour.toString().padLeft(2, '0')}:00';

  /// When glucose was last updated and when the newest stored reading was
  /// taken, for example "Last updated 14:05 · newest reading 11:02". Either
  /// may be missing.
  static String glucoseStatus({String? lastUpdated, String? newestReading}) =>
      details([
        if (lastUpdated != null) 'Last updated $lastUpdated',
        if (newestReading != null)
          '${lastUpdated == null ? 'Newest' : 'newest'} reading '
              '$newestReading',
      ]);
  static const noGlucoseData = 'No glucose data available';
  static const noGlucoseExplanation =
      'There may be no readings yet, or reading Apple Health may not be '
      'allowed.';
  static const noReadingsThisDay = 'No glucose readings on this day.';

  // The week and month graphs on the Glucose tab. "Week" and "Month" are the
  // words of the Summaries tab.
  static const graphDay = 'Day';
  static const noReadingsThisPeriod = 'No glucose readings in this period.';
  static const rangeGraphNote =
      "Each point is the average of one hour's readings. Tap a day to open it.";

  /// What VoiceOver reads for one day of a week or month graph.
  static String glucoseGraphDay(DateTime date, int readings) =>
      '${day(date)}. Readings: $readings';

  /// A day along the bottom of the week graph, for example "Mon" above "9".
  static String weekdayAndNumber(DateTime date) =>
      '${DateFormat('EEE', 'en_US').format(date)}\n${date.day}';
  static const glucoseDelayNote =
      'Dexcom data in Apple Health may be delayed by up to three hours.';
  static const refresh = 'Refresh';
  static const refreshing = 'Updating glucose data.';

  // The welcome screen and Settings → About (FR-56, AC-29.1 – 29.3). Both show
  // the same statement. It says what the app is and what it is not, and
  // nothing about any value.
  static const welcomeTitle = 'Welcome';
  static const disclaimerText =
      '$appTitle is a personal tracking tool. It does not provide medical '
      'advice, and it does not replace the Dexcom app.';
  static const understand = 'I understand';
  static const aboutTitle = 'About';
}
