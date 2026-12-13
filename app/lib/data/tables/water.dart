import 'package:drift/drift.dart';

import 'common.dart';

/// Water the user drank (DESIGN §6.4).
@TableIndex(name: 'water_intakes_local_date', columns: {#localDate})
class WaterIntakes extends Table with RecordColumns {
  IntColumn get amountMl => integer().check(
    // ignore: recursive_getters
    amountMl.isBetweenValues(1, 5000),
  )();
}
