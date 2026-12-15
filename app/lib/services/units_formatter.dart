import 'package:intl/intl.dart';

import '../data/database.dart';
import '../strings.dart';

/// The units glucose can be shown in.
enum GlucoseUnit {
  mgDl('mg_dl', Strings.unitMgDl),
  mmolL('mmol_l', Strings.unitMmolL);

  const GlucoseUnit(this.code, this.label);

  /// The value stored in `app_settings` (DESIGN §6.4).
  final String code;

  /// The unit as written after a value.
  final String label;
}

/// The units a weight can be shown and typed in.
enum WeightUnit {
  kg('kg', Strings.unitKg),
  lb('lb', Strings.unitLb);

  const WeightUnit(this.code, this.label);

  final String code;
  final String label;
}

/// The units water can be shown and typed in. Fluid ounces are US ones.
enum WaterUnit {
  ml('ml', Strings.unitMl),
  flOz('fl_oz', Strings.unitFlOz);

  const WaterUnit(this.code, this.label);

  final String code;
  final String label;
}

/// The units the user chose. The defaults are those of a new installation
/// (AC-28.1).
class Units {
  const Units({
    this.glucose = GlucoseUnit.mgDl,
    this.weight = WeightUnit.kg,
    this.water = WaterUnit.ml,
  });

  Units.fromSettings(AppSettingsRow settings)
    : glucose = GlucoseUnit.values.firstWhere(
        (unit) => unit.code == settings.glucoseUnit,
      ),
      weight = WeightUnit.values.firstWhere(
        (unit) => unit.code == settings.weightUnit,
      ),
      water = WaterUnit.values.firstWhere(
        (unit) => unit.code == settings.waterUnit,
      );

  final GlucoseUnit glucose;
  final WeightUnit weight;
  final WaterUnit water;

  @override
  bool operator ==(Object other) =>
      other is Units &&
      other.glucose == glucose &&
      other.weight == weight &&
      other.water == water;

  @override
  int get hashCode => Object.hash(glucose, weight, water);
}

/// Converts stored values to the chosen units for display, and typed values
/// back to the stored units, with the rules of DESIGN §6.5.
///
/// Glucose is stored in mg/dL, weight in kg and water in whole ml. Rounding is
/// half away from zero and happens only for display, apart from a typed value
/// in another unit, which is rounded to what can be stored.
abstract final class UnitsFormatter {
  static const mgDlPerMmolL = 18.016;
  static const lbPerKg = 2.20462262;
  static const mlPerFlOz = 29.5735295625;

  // Glucose. Readings are only ever shown, never typed.

  /// A reading in the chosen unit, not rounded, for example to plot it.
  static double glucoseValue(double mgDl, GlucoseUnit unit) => switch (unit) {
    GlucoseUnit.mgDl => mgDl,
    GlucoseUnit.mmolL => mgDl / mgDlPerMmolL,
  };

  /// The number alone: whole in mg/dL, with one decimal in mmol/L.
  static String glucoseNumber(double mgDl, GlucoseUnit unit) => _number(
    glucoseValue(mgDl, unit),
    decimals: unit == GlucoseUnit.mgDl ? 0 : 1,
  );

  static String glucose(double mgDl, GlucoseUnit unit) =>
      Strings.valueWithUnit(glucoseNumber(mgDl, unit), unit.label);

  // Weight.

  static double _weightValue(double kg, WeightUnit unit) => switch (unit) {
    WeightUnit.kg => kg,
    WeightUnit.lb => kg * lbPerKg,
  };

  /// A weight with one decimal and its unit, for example "80.0 kg".
  static String weight(double kg, WeightUnit unit) => Strings.valueWithUnit(
    _number(_weightValue(kg, unit), decimals: 1),
    unit.label,
  );

  /// A stored weight as the text of a form's field: kg as stored, lb with one
  /// decimal. No thousands separator, which would be read as a decimal one.
  static String weightFieldText(double kg, WeightUnit unit) =>
      Strings.plainNumber(switch (unit) {
        WeightUnit.kg => kg,
        WeightUnit.lb => _rounded(_weightValue(kg, unit), 10),
      });

  /// A typed weight in kg. From lb it is rounded to 2 decimals; kg are handed
  /// on as typed.
  static double weightToKg(double value, WeightUnit unit) => switch (unit) {
    WeightUnit.kg => value,
    WeightUnit.lb => _rounded(value / lbPerKg, 100),
  };

  // Water.

  static double _waterValue(num ml, WaterUnit unit) => switch (unit) {
    WaterUnit.ml => ml.toDouble(),
    WaterUnit.flOz => ml / mlPerFlOz,
  };

  /// An average amount of water, with its unit. The average is not rounded
  /// before it is converted: it is rounded once, for display (§6.5).
  static String waterAverage(double ml, WaterUnit unit) => Strings.valueWithUnit(
    _number(_waterValue(ml, unit), decimals: unit == WaterUnit.ml ? 0 : 1),
    unit.label,
  );

  /// The number alone: whole in ml, with one decimal in fl oz.
  static String waterNumber(int ml, WaterUnit unit) =>
      _number(_waterValue(ml, unit), decimals: unit == WaterUnit.ml ? 0 : 1);

  /// An amount of water with its unit, for example "1,250 ml" or "42.3 fl oz".
  static String water(int ml, WaterUnit unit) =>
      Strings.valueWithUnit(waterNumber(ml, unit), unit.label);

  /// Water drunk against the target, for example "1,250 / 2,000 ml". Without a
  /// target it is the amount alone.
  static String waterProgress(int ml, int? targetMl, WaterUnit unit) =>
      targetMl == null
      ? water(ml, unit)
      : Strings.amountOfTarget(waterNumber(ml, unit), water(targetMl, unit));

  /// A stored amount as the text of a form's field, without a thousands
  /// separator.
  static String waterFieldText(int ml, WaterUnit unit) => Strings.plainNumber(
    _rounded(_waterValue(ml, unit), unit == WaterUnit.ml ? 1 : 10),
  );

  /// A typed amount in ml. From fl oz it is rounded to a whole number; ml are
  /// handed on as typed.
  static double waterToMl(double value, WaterUnit unit) => switch (unit) {
    WaterUnit.ml => value,
    WaterUnit.flOz => _rounded(value * mlPerFlOz, 1),
  };

  /// [value] rounded to a step of 1/[scale], half away from zero.
  static double _rounded(double value, int scale) {
    // Arithmetic in binary can leave 2.25 a hair below itself. Those last
    // digits are dropped first, so that a half goes up, as §6.5 says.
    return double.parse((value * scale).toStringAsFixed(6)).roundToDouble() /
        scale;
  }

  static String _number(double value, {required int decimals}) => NumberFormat(
    decimals == 0 ? '#,##0' : '#,##0.0',
    'en_US',
  ).format(_rounded(value, decimals == 0 ? 1 : 10));
}
