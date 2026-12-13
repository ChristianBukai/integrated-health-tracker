import 'package:drift/drift.dart';

import 'common.dart';

/// Body weight, always stored in kg (DESIGN §6.4, §6.5).
@TableIndex(name: 'weight_measurements_local_date', columns: {#localDate})
class WeightMeasurements extends Table with RecordColumns {
  /// 20 to 400, rounded to 2 decimals before it is stored.
  RealColumn get weightKg => real().check(
    // ignore: recursive_getters
    weightKg.isBetweenValues(20, 400),
  )();
}
