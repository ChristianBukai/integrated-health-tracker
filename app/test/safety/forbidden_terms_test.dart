// The forbidden-terms safety test (DESIGN §17.5, AC-29.4).
//
// It reads lib/strings.dart as text, picks out every string written in it
// (comments and Dart names are ignored) and fails if one contains a medical
// term from the list below.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/strings.dart';

/// The list of DESIGN §17.5. Changing it is a design change.
///
/// The design's exemption (strings named `disclaimer…` may say "not medical
/// advice") needs no special code: that phrase contains no listed term, and
/// those strings must not contain any listed term either.
const forbiddenTerms = [
  'dose',
  'dosage',
  'bolus',
  'recommend',
  'recommended',
  'you should',
  'predict',
  'prediction',
  'forecast',
  'expected glucose',
  'diagnose',
  'diagnosis',
  'hypo',
  'hyper',
  'hypoglycemia',
  'hyperglycemia',
  'in range',
  'out of range',
  'too high',
  'too low',
  'normal range',
  'healthy',
  'unhealthy',
  'risk',
  'warning',
  'alert',
  'score',
  'permission denied',
];

/// The listed terms that occur in [text] as whole words, ignoring case.
List<String> forbiddenTermsIn(String text) {
  return [
    for (final term in forbiddenTerms)
      if (RegExp(
        // The words of a phrase may be separated by any amount of white space.
        '(?<![A-Za-z0-9])${term.split(' ').join(r'\s+')}(?![A-Za-z0-9])',
        caseSensitive: false,
      ).hasMatch(text))
        term,
  ];
}

/// Every string in a piece of Dart [source], as the user would read it.
///
/// Strings written next to each other (`'too ' 'high'`) are joined, as Dart
/// does. An inserted value (`$name` or `${…}`) becomes a space.
List<String> stringsIn(String source) {
  final found = <String>[];
  _readCode(source, 0, found);
  return found;
}

/// Reads code from [start], adding its strings to [found]. With [untilBrace]
/// it stops after the `}` that closes a `${`. Returns where it stopped.
int _readCode(
  String source,
  int start,
  List<String> found, {
  bool untilBrace = false,
}) {
  StringBuffer? current;
  var depth = 0;
  var i = start;

  void finishString() {
    if (current != null) found.add(current.toString());
    current = null;
  }

  while (i < source.length) {
    final char = source[i];
    if (source.startsWith('//', i)) {
      final end = source.indexOf('\n', i);
      i = end < 0 ? source.length : end;
    } else if (source.startsWith('/*', i)) {
      final end = source.indexOf('*/', i + 2);
      i = end < 0 ? source.length : end + 2;
    } else if (char == "'" || char == '"') {
      final raw =
          i > 0 &&
          source[i - 1] == 'r' &&
          (i < 2 || !RegExp(r'[A-Za-z0-9_$]').hasMatch(source[i - 2]));
      // The `r` of a raw string must not split two neighbouring strings.
      i = _readString(source, i, raw, current ??= StringBuffer(), found);
    } else {
      final startsRawString =
          char == 'r' &&
          i + 1 < source.length &&
          (source[i + 1] == "'" || source[i + 1] == '"');
      if (char.trim().isNotEmpty && !startsRawString) finishString();
      if (char == '{') depth++;
      if (char == '}') {
        if (untilBrace && depth == 0) {
          finishString();
          return i + 1;
        }
        depth--;
      }
      i++;
    }
  }
  finishString();
  return i;
}

/// Reads the string whose opening quote is at [start] into [text]. Returns the
/// position after its closing quote.
int _readString(
  String source,
  int start,
  bool raw,
  StringBuffer text,
  List<String> found,
) {
  final quote = source.startsWith(source[start] * 3, start)
      ? source[start] * 3
      : source[start];
  var i = start + quote.length;
  while (i < source.length && !source.startsWith(quote, i)) {
    if (!raw && source[i] == r'\' && i + 1 < source.length) {
      final escaped = source[i + 1];
      text.write('ntr'.contains(escaped) ? ' ' : escaped);
      i += 2;
    } else if (!raw && source.startsWith(r'${', i)) {
      text.write(' ');
      i = _readCode(source, i + 2, found, untilBrace: true);
    } else if (!raw && source[i] == r'$') {
      text.write(' ');
      final name = RegExp(r'[A-Za-z0-9_]*').matchAsPrefix(source, i + 1)!;
      i = name.end;
    } else {
      text.write(source[i]);
      i++;
    }
  }
  return i + quote.length;
}

void main() {
  test('AC-29.4 AC-02.6 AC-07.6 AC-08.5 AC-14.4 AC-20.3 AC-22.5 AC-23.3 AC-27.6 no text in '
      'lib/strings.dart contains a forbidden term', () {
    final texts = stringsIn(File('lib/strings.dart').readAsStringSync());

    // Guards against passing only because nothing was read.
    expect(texts, contains('Integrated Health Tracker'));

    final violations = [
      for (final text in texts)
        for (final term in forbiddenTermsIn(text)) '"$term" in "$text"',
    ];
    expect(violations, isEmpty);
  });

  test('AC-27.6 the notification texts are the generic ones and say nothing '
      'about the user\'s health', () {
    const texts = [
      Strings.appTitle,
      Strings.waterReminderText,
      Strings.mealReminderText,
    ];

    expect(Strings.waterReminderText, 'Time to drink some water');
    expect(Strings.mealReminderText, 'Time to log your meal');
    for (final text in texts) {
      // No value of any kind, and no word for something that is measured.
      expect(text, isNot(matches(RegExp(r'[0-9]'))), reason: text);
      expect(
        text.toLowerCase(),
        isNot(
          matches(
            RegExp(
              r'glucose|sugar|insulin|carb|calorie|kcal|mg|dl|weight|sleep',
            ),
          ),
        ),
        reason: text,
      );
      expect(forbiddenTermsIn(text), isEmpty, reason: text);
    }
  });

  // The tests below check the checker itself, so that a mistake in it cannot
  // make the test above pass silently.

  test('AC-29.4 every listed term is detected, in any letter case', () {
    for (final term in forbiddenTerms) {
      expect(forbiddenTermsIn('Some $term here.'), contains(term));
      expect(forbiddenTermsIn(term.toUpperCase()), contains(term));
    }
  });

  test('AC-29.4 only whole words and phrases count', () {
    expect(forbiddenTermsIn('Underscore, asterisk, hyperlink'), isEmpty);
    expect(forbiddenTermsIn('Scores and alerted'), isEmpty);
    expect(forbiddenTermsIn('Too\n  high!'), ['too high']);
  });

  test('AC-29.4 strings are read in every way Dart can write them', () {
    const source = r'''
      // A comment with 'a quoted warning' is not shown to anyone.
      /* Neither is "this alert". */
      const riskName = 'single';
      const b = "double with \"quotes\"";
      const c = 'too '
          // between the two halves
          'high';
      const d = """
three quotes""";
      const e = r'raw \n text';
      String f(int score) => 'value $score and ${score > 1 ? 'many' : 'one'}';
      const g = 'it\'s';
    ''';

    expect(stringsIn(source), [
      'single',
      'double with "quotes"',
      'too high',
      '\nthree quotes',
      r'raw \n text',
      'many',
      'one',
      'value   and  ',
      "it's",
    ]);
  });

  test('AC-29.4 a disclaimer may say "not medical advice" and no more', () {
    const allowed = "const disclaimerText = 'This is not medical advice.';";
    const refused = "const disclaimerText = 'This is not a diagnosis.';";

    expect(stringsIn(allowed).expand(forbiddenTermsIn), isEmpty);
    expect(stringsIn(refused).expand(forbiddenTermsIn), ['diagnosis']);
  });
}
