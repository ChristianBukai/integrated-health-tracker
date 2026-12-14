import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/services/units_formatter.dart';

// All values are invented test values.
void main() {
  group('stored values are converted and rounded for display', () {
    test('AC-28.2 a stored 80 kg is shown as 176.4 lb, and as 80.0 kg '
        'again', () {
      expect(UnitsFormatter.weight(80, WeightUnit.lb), '176.4 lb');
      expect(UnitsFormatter.weight(80, WeightUnit.kg), '80.0 kg');
    });

    test('AC-28.4 weight has one decimal in both units, a half going up', () {
      expect(UnitsFormatter.weight(80.25, WeightUnit.kg), '80.3 kg');
      expect(UnitsFormatter.weight(80.24, WeightUnit.kg), '80.2 kg');
      // 20 kg = 44.0924524 lb, 400 kg = 881.849048 lb.
      expect(UnitsFormatter.weight(20, WeightUnit.lb), '44.1 lb');
      expect(UnitsFormatter.weight(400, WeightUnit.lb), '881.8 lb');
    });

    test('AC-28.4 water is whole ml, or US fl oz with one decimal', () {
      expect(UnitsFormatter.water(1250, WaterUnit.ml), '1,250 ml');
      // ml ÷ 29.5735295625.
      expect(UnitsFormatter.water(250, WaterUnit.flOz), '8.5 fl oz');
      expect(UnitsFormatter.water(500, WaterUnit.flOz), '16.9 fl oz');
      expect(UnitsFormatter.water(2000, WaterUnit.flOz), '67.6 fl oz');
      expect(UnitsFormatter.water(0, WaterUnit.flOz), '0.0 fl oz');
    });

    test('AC-28.4 water against a target is shown in one unit', () {
      expect(
        UnitsFormatter.waterProgress(750, 2000, WaterUnit.ml),
        '750 / 2,000 ml',
      );
      expect(
        UnitsFormatter.waterProgress(750, 2000, WaterUnit.flOz),
        '25.4 / 67.6 fl oz',
      );
      expect(
        UnitsFormatter.waterProgress(750, null, WaterUnit.flOz),
        '25.4 fl oz',
      );
    });

    test('AC-08.4 AC-28.4 glucose is whole mg/dL, or mmol/L with one '
        'decimal', () {
      expect(UnitsFormatter.glucose(100, GlucoseUnit.mgDl), '100 mg/dL');
      expect(UnitsFormatter.glucose(100.5, GlucoseUnit.mgDl), '101 mg/dL');
      expect(UnitsFormatter.glucose(100.4, GlucoseUnit.mgDl), '100 mg/dL');
      // 100 ÷ 18.016 = 5.5506…
      expect(UnitsFormatter.glucose(100, GlucoseUnit.mmolL), '5.6 mmol/L');
      expect(UnitsFormatter.glucose(180.16, GlucoseUnit.mmolL), '10.0 mmol/L');
      expect(UnitsFormatter.glucoseNumber(90.08, GlucoseUnit.mmolL), '5.0');
      expect(UnitsFormatter.glucoseNumber(90.08, GlucoseUnit.mgDl), '90');
    });

    test('AC-08.4 a glucose value to plot is converted but not rounded', () {
      expect(UnitsFormatter.glucoseValue(100, GlucoseUnit.mgDl), 100);
      expect(
        UnitsFormatter.glucoseValue(100, GlucoseUnit.mmolL),
        closeTo(100 / 18.016, 1e-12),
      );
    });
  });

  group('typed values are converted to the stored unit', () {
    test('AC-28.3 176.4 lb is stored as 80.01 kg and shown as 176.4 lb', () {
      final kg = UnitsFormatter.weightToKg(176.4, WeightUnit.lb);

      expect(kg, 80.01);
      expect(UnitsFormatter.weight(kg, WeightUnit.lb), '176.4 lb');
    });

    test('AC-28.4 kg are handed on as typed, and lb are rounded to 2 decimals '
        'of a kg', () {
      expect(UnitsFormatter.weightToKg(80.126, WeightUnit.kg), 80.126);
      // 100 ÷ 2.20462262 = 45.3592…
      expect(UnitsFormatter.weightToKg(100, WeightUnit.lb), 45.36);
    });

    test('AC-28.4 fl oz are rounded to whole ml, and ml are handed on as '
        'typed', () {
      expect(UnitsFormatter.waterToMl(250.4, WaterUnit.ml), 250.4);
      // 8.5 × 29.5735295625 = 251.375…
      expect(UnitsFormatter.waterToMl(8.5, WaterUnit.flOz), 251);
      expect(UnitsFormatter.waterToMl(16, WaterUnit.flOz), 473);
    });

    test('a number too large to store converts without an error, so that the '
        'input check can refuse it', () {
      expect(
        UnitsFormatter.waterToMl(double.infinity, WaterUnit.flOz),
        double.infinity,
      );
      expect(
        UnitsFormatter.weightToKg(double.infinity, WeightUnit.lb),
        double.infinity,
      );
    });
  });

  test(
    'AC-28.4 a stored value fills a field without a thousands separator',
    () {
      expect(UnitsFormatter.weightFieldText(80, WeightUnit.kg), '80');
      expect(UnitsFormatter.weightFieldText(80.01, WeightUnit.kg), '80.01');
      expect(UnitsFormatter.weightFieldText(80, WeightUnit.lb), '176.4');
      expect(UnitsFormatter.waterFieldText(1500, WaterUnit.ml), '1500');
      expect(UnitsFormatter.waterFieldText(250, WaterUnit.flOz), '8.5');
      expect(UnitsFormatter.waterFieldText(5000, WaterUnit.flOz), '169.1');
    },
  );
}
