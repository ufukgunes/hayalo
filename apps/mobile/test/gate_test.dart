import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kalemo/l10n/app_localizations.dart';
import 'package:kalemo/src/ui/parent_gate.dart';

void main() {
  test('three-digit numbers in words, Turkish and English', () {
    final tr = lookupAppLocalizations(const Locale('tr'));
    final en = lookupAppLocalizations(const Locale('en'));
    final cases = {
      100: ('yüz', 'one hundred'),
      105: ('yüz beş', 'one hundred five'),
      110: ('yüz on', 'one hundred ten'),
      113: ('yüz on üç', 'one hundred thirteen'),
      347: ('üç yüz kırk yedi', 'three hundred forty-seven'),
      590: ('beş yüz doksan', 'five hundred ninety'),
      999: ('dokuz yüz doksan dokuz', 'nine hundred ninety-nine'),
    };
    for (final e in cases.entries) {
      expect(numberInWords(tr, e.key), e.value.$1);
      expect(numberInWords(en, e.key), e.value.$2);
    }
    // Every number has its own words, so the answer is never ambiguous.
    for (final l10n in [tr, en]) {
      final all = {for (var n = 100; n < 1000; n++) numberInWords(l10n, n)};
      expect(all, hasLength(900));
    }
    expect(numberInWords(tr, 99), isNull);
  });
}
