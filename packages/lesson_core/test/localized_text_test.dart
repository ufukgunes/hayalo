import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_core/lesson_core.dart';

void main() {
  const text = LocalizedText({'tr': 'Balık', 'en': 'Fish', 'it': '  '});

  test('resolves requested locale', () => expect(text.resolve('tr'), 'Balık'));
  test('falls back to English', () => expect(text.resolve('ja'), 'Fish'));
  test('treats blank as missing', () => expect(text.resolve('it'), 'Fish'));
  test('falls back to any value, then empty', () {
    expect(const LocalizedText({'tr': 'Balık'}).resolve('ja'), 'Balık');
    expect(const LocalizedText({}).resolve('tr'), '');
  });
  test('reports missing locales', () {
    expect(text.missing(['tr', 'en', 'it', 'ar']), ['it', 'ar']);
  });
}
