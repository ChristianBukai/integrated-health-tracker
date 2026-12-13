// Checks the iOS settings files that Apple Health needs (DESIGN §10.2). They
// can't be tried out on Windows, so this catches an accidental change.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  String read(String path) => File(path).readAsStringSync();

  test('AC-05.5 Info.plist explains reading and has no text for writing', () {
    final plist = read('ios/Runner/Info.plist');

    expect(plist, contains('<key>NSHealthShareUsageDescription</key>'));
    expect(plist, isNot(contains('NSHealthUpdateUsageDescription')));
  });

  test('the HealthKit capability is declared and linked to the app', () {
    expect(
      read('ios/Runner/Runner.entitlements'),
      matches(r'<key>com\.apple\.developer\.healthkit</key>\s*<true/>'),
    );

    // Once for each build configuration of the app: Debug, Release, Profile.
    final links = 'CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;'
        .allMatches(read('ios/Runner.xcodeproj/project.pbxproj'));
    expect(links, hasLength(3));
  });
}
