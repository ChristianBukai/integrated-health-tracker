import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
import 'package:integrated_health_tracker/services/units_formatter.dart';
import 'package:integrated_health_tracker/services/validation.dart';

import '../test_support/fixed_clock.dart';

void main() {
  // The messages are written out here, not taken from Strings, so that a
  // changed wording is noticed (SPEC §10.1: "These messages are exact").

  final rule2Message = startsWith('The calories are much higher');

  group('time', () {
    // 18:00 on Tuesday 10 March 2026 in Bratislava (17:00 UTC).
    final clock = FixedClock();

    test('AC-03.6 a time more than 5 minutes ahead is refused', () {
      const message = "Time can't be in the future.";

      expect(
        Validation.notInFuture(DateTime.utc(2026, 3, 10, 18, 6), clock),
        message,
      );
      expect(
        Validation.notInFuture(DateTime.utc(2026, 3, 10, 18, 5, 0, 1), clock),
        message,
      );
      expect(Validation.notInFuture(DateTime.utc(2026, 3, 11), clock), message);
    });

    test('AC-03.6 up to 5 minutes ahead, now and the past are accepted', () {
      for (final time in [
        DateTime.utc(2026, 3, 10, 18, 5),
        DateTime.utc(2026, 3, 10, 18),
        DateTime.utc(2026, 3, 9, 23, 59),
      ]) {
        expect(Validation.notInFuture(time, clock), isNull, reason: '$time');
      }
    });

    test('AC-03.6 the check uses the moment, across a daylight-saving '
        'change', () {
      // 03:30 on 29 March 2026, just after the clocks skipped an hour.
      final summer = FixedClock(nowUtc: DateTime.utc(2026, 3, 29, 1, 30));

      // 01:59 is only 31 minutes ago, although it looks 91 minutes ago.
      expect(
        Validation.notInFuture(DateTime.utc(2026, 3, 29, 1, 59), summer),
        isNull,
      );
      expect(
        Validation.notInFuture(DateTime.utc(2026, 3, 29, 3, 36), summer),
        isNotNull,
      );
    });

    test('SPEC 10.1 the time on another day has to be confirmed', () {
      final yesterday = DateTime.utc(2026, 3, 9, 18);

      expect(
        Validation.eventTime(yesterday, confirmed: false, clock: clock),
        'Please confirm the time.',
      );
      expect(
        Validation.eventTime(yesterday, confirmed: true, clock: clock),
        isNull,
      );
      expect(
        Validation.eventTime(
          DateTime.utc(2026, 3, 10, 8),
          confirmed: false,
          clock: clock,
        ),
        isNull,
      );
    });

    test('AC-03.6 a future time says so, confirmed or not', () {
      for (final confirmed in [true, false]) {
        expect(
          Validation.eventTime(
            DateTime.utc(2026, 3, 11, 8),
            confirmed: confirmed,
            clock: clock,
          ),
          "Time can't be in the future.",
        );
      }
    });
  });

  group('water', () {
    const outOfRange = 'Enter an amount between 0 and 5,000 ml.';

    test('AC-16.2 amounts above 0 and up to 5,000 ml are accepted', () {
      for (final text in ['1', '250', '330', '5000', ' 500 ', '0,6', '250.5']) {
        expect(Validation.waterAmount(text), isNull, reason: text);
      }
    });

    test('AC-16.2 amounts outside that range are refused', () {
      for (final text in ['0', '-1', '-250', '5000.5', '5001', '999999']) {
        expect(Validation.waterAmount(text), outOfRange, reason: text);
      }
    });

    test('AC-16.2 an amount that would be stored as 0 ml is refused', () {
      expect(Validation.waterAmount('0.4'), outOfRange);
    });

    test('AC-16.2 an empty field or text that is no number is refused', () {
      expect(Validation.waterAmount(''), 'This field is required.');
      expect(Validation.waterAmount('   '), 'This field is required.');
      expect(Validation.waterAmount(null), 'This field is required.');
      for (final text in ['abc', '1.2.3', '2e3', '.', '1 000']) {
        expect(
          Validation.waterAmount(text),
          'Enter a number of 0 or more.',
          reason: text,
        );
      }
    });
  });

  test('SPEC 10.1 "." and "," both separate the decimals', () {
    expect(Validation.parseNumber('4.5'), 4.5);
    expect(Validation.parseNumber('4,5'), 4.5);
    expect(Validation.parseNumber(',5'), 0.5);
    expect(Validation.parseNumber('5.'), 5);
    expect(Validation.parseNumber('Infinity'), isNull);
    expect(Validation.parseNumber('NaN'), isNull);
  });

  test('SPEC 10.1 required fields', () {
    expect(Validation.requiredValue(null), 'This field is required.');
    expect(Validation.requiredValue(' '), 'This field is required.');
    expect(Validation.requiredValue(DateTime.utc(2026)), isNull);
  });

  test('SPEC 10.1 names, units and notes', () {
    expect(Validation.requiredName('  '), 'Please enter a name.');
    expect(Validation.requiredName('Oats'), isNull);
    expect(Validation.optionalName(''), isNull);
    expect(Validation.requiredName(' ${'a' * 100} '), isNull);
    expect(Validation.requiredName('a' * 101), 'Keep it under 100 characters.');
    expect(Validation.optionalName('😀' * 100), isNull);

    expect(Validation.requiredUnit(''), 'This field is required.');
    expect(Validation.optionalUnit(''), isNull);
    expect(Validation.requiredUnit('a' * 20), isNull);
    expect(Validation.optionalUnit('a' * 21), 'Keep it under 20 characters.');

    expect(Validation.notes('a' * 500), isNull);
    expect(Validation.notes('a' * 501), 'Keep notes under 500 characters.');
  });

  test('AC-14.2 an insulin amount that is empty, 0, negative or above 100 is '
      'refused', () {
    const message = 'Enter an amount between 0 and 100 units.';
    for (final text in ['', '0', '-1', '100.1']) {
      expect(Validation.insulinUnits(text), message, reason: text);
    }
    expect(Validation.insulinUnits('4,5'), isNull);
    expect(Validation.insulinUnits('100'), isNull);
  });

  test('AC-15.2 an exercise duration below 1 or above 600 minutes is '
      'refused', () {
    const message = 'Enter a duration between 1 and 600 minutes.';
    for (final text in ['0', '-5', '601', '30.5']) {
      expect(Validation.exerciseMinutes(text), message, reason: text);
    }
    expect(Validation.exerciseMinutes('1'), isNull);
    expect(Validation.exerciseMinutes('600'), isNull);
    expect(Validation.exerciseMinutes(''), 'This field is required.');
  });

  test('SPEC 10.1 food items and meals', () {
    expect(Validation.foodQuantity('0'), 'Enter a quantity greater than 0.');
    expect(Validation.foodQuantity(''), 'This field is required.');
    expect(Validation.foodQuantity('0.5'), isNull);

    expect(Validation.kcal(''), isNull);
    expect(Validation.kcal('0'), isNull);
    expect(Validation.kcal('5000'), isNull);
    expect(Validation.kcal('5001'), 'Enter a value between 0 and 5,000 kcal.');
    expect(Validation.kcal('-1'), 'Enter a number of 0 or more.');

    expect(Validation.macroGrams('1000'), isNull);
    expect(
      Validation.macroGrams('1000.1'),
      'Enter a value between 0 and 1,000 g.',
    );

    expect(Validation.optionalAmount('99999'), isNull);
    expect(Validation.optionalAmount('-1'), 'Enter a number of 0 or more.');
    expect(Validation.optionalAmount('x'), 'Enter a number of 0 or more.');

    expect(Validation.mealItemCount(0), 'Add at least one food item.');
    expect(Validation.mealItemCount(1), isNull);

    const servings = 'Enter servings between 0 and 10.';
    expect(Validation.servings('0'), servings);
    expect(Validation.servings('10.5'), servings);
    expect(Validation.servings('1,5'), isNull);
    expect(Validation.servings('10'), isNull);
  });

  test('AC-10.8 each nutrient field has its limit: kcal to 5,000 and each '
      'macronutrient to 1,000 g', () {
    String? check(Nutrient nutrient, String text) =>
        Validation.nutrient(nutrient, text);

    expect(check(Nutrient.kcal, '5000'), isNull);
    expect(
      check(Nutrient.kcal, '5000.5'),
      'Enter a value between 0 and 5,000 kcal.',
    );
    for (final macro in [Nutrient.protein, Nutrient.carbs, Nutrient.fat]) {
      expect(check(macro, '1000'), isNull, reason: macro.name);
      expect(
        check(macro, '1000.5'),
        'Enter a value between 0 and 1,000 g.',
        reason: macro.name,
      );
    }
    for (final nutrient in Nutrient.values) {
      expect(check(nutrient, ''), isNull, reason: nutrient.name);
      expect(
        check(nutrient, '-1'),
        'Enter a number of 0 or more.',
        reason: nutrient.name,
      );
    }
    // Micronutrients have no upper limit.
    for (final micro in Nutrient.micronutrients) {
      expect(check(micro, '999999'), isNull, reason: micro.name);
    }
  });

  test('AC-17.2 AC-17.4 sleep must end after it starts, last 24 h at most and '
      'overlap no other', () {
    const hour = Duration.millisecondsPerHour;

    expect(
      Validation.sleepSpan(hour, hour),
      'Wake time must be after sleep time.',
    );
    expect(Validation.sleepSpan(0, 24 * hour), isNull);
    expect(
      Validation.sleepSpan(0, 24 * hour + 1),
      "Sleep can't be longer than 24 hours.",
    );

    final others = [(startUtc: 10 * hour, endUtc: 18 * hour)];
    const overlap = 'This overlaps another sleep record.';
    expect(Validation.sleepOverlap(9 * hour, 11 * hour, others), overlap);
    expect(Validation.sleepOverlap(11 * hour, 12 * hour, others), overlap);
    expect(Validation.sleepOverlap(9 * hour, 19 * hour, others), overlap);
    expect(Validation.sleepOverlap(2 * hour, 10 * hour, others), isNull);
    expect(Validation.sleepOverlap(18 * hour, 20 * hour, others), isNull);
  });

  test('AC-18.2 a weight outside 20 to 400 kg is refused, with the message of '
      'the unit typed', () {
    const inKg = 'Enter a weight between 20 and 400 kg.';
    for (final refused in ['400.1', '0', '-80']) {
      expect(Validation.weight(refused), inKg, reason: refused);
    }
    expect(Validation.weight('80,5'), isNull);
    expect(Validation.weight(''), 'This field is required.');
    expect(Validation.weight('eighty'), 'Enter a number of 0 or more.');
    expect(Validation.weight('20'), isNull);
    expect(Validation.weight('400'), isNull);
    expect(Validation.weight('19.9'), 'Enter a weight between 20 and 400 kg.');
    expect(
      Validation.weightKg(401, enteredInPounds: true),
      'Enter a weight between 44.1 and 881.8 lb.',
    );
  });

  test('AC-18.2 the limits of a weight typed in lb apply to the kg it stands '
      'for', () {
    const inLb = 'Enter a weight between 44.1 and 881.8 lb.';
    for (final accepted in ['44.1', '176.4', '881.8']) {
      expect(
        Validation.weight(accepted, unit: WeightUnit.lb),
        isNull,
        reason: accepted,
      );
    }
    for (final refused in ['44', '881.9', '20', '0', '-176', '9' * 400]) {
      expect(
        Validation.weight(refused, unit: WeightUnit.lb),
        inLb,
        reason: refused,
      );
    }
    expect(
      Validation.weight('', unit: WeightUnit.lb),
      'This field is required.',
    );
  });

  test('AC-16.2 the limits of water typed in fl oz apply to the ml it stands '
      'for', () {
    const message = 'Enter an amount between 0 and 5,000 ml.';
    for (final accepted in ['0.1', '8.5', '169']) {
      expect(
        Validation.waterAmount(accepted, unit: WaterUnit.flOz),
        isNull,
        reason: accepted,
      );
    }
    // 0.01 fl oz is less than half a millilitre.
    for (final refused in ['0', '0.01', '169.1', '-8', '9' * 400]) {
      expect(
        Validation.waterAmount(refused, unit: WaterUnit.flOz),
        message,
        reason: refused,
      );
    }
  });

  test('AC-12.6 a water target typed in fl oz is refused if it is 0 or rounds '
      'to 0 ml', () {
    const message = 'Enter a number greater than 0.';
    for (final refused in ['0', '-5', '0.01', 'x', '9' * 400]) {
      expect(
        Validation.waterTarget(refused, unit: WaterUnit.flOz),
        message,
        reason: refused,
      );
    }
    expect(Validation.waterTarget('', unit: WaterUnit.flOz), isNull);
    expect(Validation.waterTarget('64', unit: WaterUnit.flOz), isNull);
  });

  test('SPEC 10.1 targets: empty means no target', () {
    expect(Validation.target(''), isNull);
    expect(Validation.target('2000'), isNull);
    for (final text in ['0', '-1', 'x']) {
      expect(
        Validation.target(text),
        'Enter a number greater than 0.',
        reason: text,
      );
    }
  });

  test('AC-12.6 a target of 0 or less is refused, for nutrition and water', () {
    const message = 'Enter a number greater than 0.';

    for (final rule in [Validation.target, Validation.waterTarget]) {
      for (final text in ['0', '0,0', '-0', '-5', '-0.5', 'x', '9' * 400]) {
        expect(rule(text), message, reason: text);
      }
      for (final text in [null, '', '  ', '1', '2000', '12,5']) {
        expect(rule(text), isNull, reason: '$text');
      }
    }
  });

  test('AC-12.6 a water target is in whole millilitres, so what rounds to 0 is '
      'refused', () {
    expect(Validation.waterTarget('0.4'), 'Enter a number greater than 0.');
    expect(Validation.waterTarget('0.5'), isNull);
    // No upper limit: a target is the user's own choice.
    expect(Validation.waterTarget('100000'), isNull);
    // A nutrient target may be any fraction.
    expect(Validation.target('0.4'), isNull);
  });

  test('SPEC 10.1 reminder times', () {
    const hours = 'The start time must be before the end time.';
    expect(Validation.reminderHours(480, 1200), isNull);
    expect(Validation.reminderHours(480, 480), hours);
    expect(Validation.reminderHours(1200, 480), hours);

    const times = 'Add between 1 and 6 different times.';
    expect(Validation.mealReminderTimes([]), times);
    expect(Validation.mealReminderTimes([480, 480]), times);
    expect(Validation.mealReminderTimes([1, 2, 3, 4, 5, 6, 7]), times);
    expect(Validation.mealReminderTimes([480, 720, 1140]), isNull);
  });

  group('supplements with micronutrients', () {
    test('AC-21.9 the amount of a record with micronutrient values must not be '
        'empty', () {
      for (final empty in ['', '   ']) {
        expect(
          Validation.supplementAmount(empty, hasNutrients: true),
          'This field is required.',
        );
        expect(Validation.supplementAmount(empty, hasNutrients: false), isNull);
      }
      expect(Validation.supplementAmount('2', hasNutrients: true), isNull);
      expect(Validation.supplementAmount('0', hasNutrients: true), isNull);
      expect(
        Validation.supplementAmount('-1', hasNutrients: true),
        'Enter a number of 0 or more.',
      );
      expect(
        Validation.supplementAmount('x', hasNutrients: false),
        'Enter a number of 0 or more.',
      );
    });

    test('AC-21.7 the unit of a saved supplement must not be empty once a '
        'micronutrient value is filled in', () {
      for (final empty in ['', '   ']) {
        expect(
          Validation.savedSupplementUnit(empty, hasNutrients: true),
          'This field is required.',
        );
        expect(
          Validation.savedSupplementUnit(empty, hasNutrients: false),
          isNull,
        );
      }
      expect(
        Validation.savedSupplementUnit('tablet', hasNutrients: true),
        isNull,
      );
      expect(
        Validation.savedSupplementUnit('u' * 21, hasNutrients: true),
        'Keep it under 20 characters.',
      );
    });

    test(
      'AC-21.10 the usual amount of a saved supplement must not be empty '
      'once the daily check is on and micronutrient values are filled in',
      () {
        for (final empty in ['', '   ']) {
          expect(
            Validation.savedSupplementAmount(
              empty,
              dailyCheckWithNutrients: true,
            ),
            'This field is required.',
          );
          expect(
            Validation.savedSupplementAmount(
              empty,
              dailyCheckWithNutrients: false,
            ),
            isNull,
          );
        }
        expect(
          Validation.savedSupplementAmount('1', dailyCheckWithNutrients: true),
          isNull,
        );
        expect(
          Validation.savedSupplementAmount('0', dailyCheckWithNutrients: true),
          isNull,
        );
        expect(
          Validation.savedSupplementAmount('-1', dailyCheckWithNutrients: true),
          'Enter a number of 0 or more.',
        );
        expect(
          Validation.savedSupplementAmount('x', dailyCheckWithNutrients: false),
          'Enter a number of 0 or more.',
        );
      },
    );
  });

  group('calorie check', () {
    const rule1 = 'Protein, carbs and fat add up to about';
    const rule2 =
        'The calories are much higher than the other values add up to';

    String? check({
      double? kcal,
      double? protein,
      double? carbs,
      double? fat,
      double? fibre,
    }) => Validation.calorieCheck({
      Nutrient.kcal: ?kcal,
      Nutrient.protein: ?protein,
      Nutrient.carbs: ?carbs,
      Nutrient.fat: ?fat,
      Nutrient.fibre: ?fibre,
    });

    test('AC-10.9 100 kcal and 200 g protein are refused', () {
      expect(
        check(kcal: 100, protein: 200),
        'Protein, carbs and fat add up to about 800 kcal, which is more than '
        'the calories.',
      );
    });

    test('AC-10.9 protein and carbs count 4 kcal per gram and fat 9, over the '
        'values filled in', () {
      // 4 x 100 + 4 x 100 + 9 x 100 = 1,700.
      expect(
        check(kcal: 1000, protein: 100, carbs: 100, fat: 100),
        '$rule1 1,700 kcal, which is more than the calories.',
      );
      expect(check(kcal: 100, fat: 20), startsWith('$rule1 180 kcal'));
      expect(check(kcal: 100, carbs: 40), startsWith('$rule1 160 kcal'));
      // Shown as a whole number, a half going up.
      expect(check(kcal: 0, fat: 2.5), startsWith('$rule1 23 kcal'));
      // Fibre is not part of this sum.
      expect(check(kcal: 100, protein: 30, fibre: 50), isNull);
    });

    test('AC-10.10 500 kcal, 10 g protein, 10 g carbs and 2 g fat are refused, '
        'and saved with one of the three left empty', () {
      expect(
        check(kcal: 500, protein: 10, carbs: 10, fat: 2),
        'The calories are much higher than the other values add up to (about '
        '98 kcal).',
      );
      expect(check(kcal: 500, carbs: 10, fat: 2), isNull);
      expect(check(kcal: 500, protein: 10, fat: 2), isNull);
      expect(check(kcal: 500, protein: 10, carbs: 10), isNull);
      // A typed 0 is filled in.
      expect(check(kcal: 500, protein: 0, carbs: 0, fat: 0), startsWith(rule2));
    });

    test('AC-10.10 fibre adds 2 kcal per gram to what the calories are '
        'compared with', () {
      // 98 + 2 x 176 = 450, and 450 + 50 = 500.
      expect(
        check(kcal: 500, protein: 10, carbs: 10, fat: 2, fibre: 176),
        isNull,
      );
      expect(
        check(kcal: 500, protein: 10, carbs: 10, fat: 2, fibre: 175),
        '$rule2 (about 448 kcal).',
      );
    });

    test('AC-10.11 values exactly on a margin of 20 kcal are accepted', () {
      // Below 200 kcal the margin is 20 kcal.
      expect(check(kcal: 100, protein: 30), isNull);
      expect(check(kcal: 100, protein: 30.1), startsWith(rule1));
      expect(check(kcal: 100, protein: 10, carbs: 10, fat: 0), isNull);
      expect(check(kcal: 100.1, protein: 10, carbs: 10, fat: 0), rule2Message);
    });

    test('AC-10.11 values exactly on a margin of 10 % are accepted', () {
      // 1,000 kcal: the margin is 100 kcal.
      expect(check(kcal: 1000, protein: 275), isNull);
      expect(check(kcal: 1000, protein: 275.1), startsWith(rule1));
      expect(check(kcal: 1000, protein: 100, carbs: 125, fat: 0), isNull);
      expect(
        check(kcal: 1000.2, protein: 100, carbs: 125, fat: 0),
        startsWith(rule2),
      );
    });

    test('AC-10.11 a sum on the margin is accepted although binary arithmetic '
        'leaves it a hair outside', () {
      // 4 x 5.3 + 4 x 0.6 + 9 x 0.4 = 27.2, which is 47.2 - 20, but adds up
      // to 27.200000000000003.
      expect(check(kcal: 7.2, protein: 5.3, carbs: 0.6, fat: 0.4), isNull);
    });

    test('AC-10.11 without calories nothing is checked', () {
      expect(check(protein: 1000, carbs: 1000, fat: 1000), isNull);
      expect(check(), isNull);
      expect(check(kcal: 500), isNull);
    });

    test('AC-10.9 in a list of foods, the first that fails is named', () {
      FoodItem food(String name, double kcal) => FoodItem(
        name: name,
        quantity: 1,
        quantityUnit: 'piece',
        nutrients: {Nutrient.kcal: kcal, Nutrient.protein: 50},
      );

      expect(Validation.foodCalories([food('Oats', 200)]), isNull);
      expect(
        Validation.foodCalories([
          food('Oats', 200),
          food('Milk', 100),
          food('Honey', 50),
        ]),
        'Milk: $rule1 200 kcal, which is more than the calories.',
      );
    });

    test('AC-12.7 targets that need more than the calories are refused', () {
      // 4 x 200 + 4 x 250 = 1,800, more than 1,500 + 150.
      expect(
        check(kcal: 1500, protein: 200, carbs: 250),
        '$rule1 1,800 kcal, which is more than the calories.',
      );
    });

    test('AC-10.11 1,500 kcal with 200 g protein and 200 g carbs is within the '
        'margin', () {
      // 1,600 is less than 1,500 + 150. AC-12.7 gives these figures as an
      // example to refuse, which the rule of SPEC 6.3 does not do.
      expect(check(kcal: 1500, protein: 200, carbs: 200), isNull);
    });
  });
}
