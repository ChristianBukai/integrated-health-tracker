import 'package:flutter/material.dart';

import 'app.dart';
import 'data/database.dart';
import 'services_scope.dart';

void main() {
  runApp(
    HealthTrackerApp(openServices: () => AppServices.open(AppDatabase.open)),
  );
}
