import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/database/database_type_converters.dart';

void main() {
  test('DateTimeMillisecondsConverter stores UTC milliseconds', () {
    const converter = DateTimeMillisecondsConverter();
    final value = DateTime.utc(2026, 7, 9, 10, 30, 45);

    final sql = converter.toSql(value);
    final restored = converter.fromSql(sql);

    expect(restored, value);
    expect(restored.isUtc, isTrue);
  });

  test('StringListConverter round trips string lists', () {
    const converter = StringListConverter();
    final restored = converter.fromSql(
      converter.toSql(const <String>['a', 'b', 'c']),
    );

    expect(restored, const <String>['a', 'b', 'c']);
  });

  test('JsonMapConverter round trips json objects', () {
    const converter = JsonMapConverter();
    final restored = converter.fromSql(
      converter.toSql(const <String, Object?>{
        'name': 'legado',
        'enabled': true,
        'count': 3,
      }),
    );

    expect(restored['name'], 'legado');
    expect(restored['enabled'], isTrue);
    expect(restored['count'], 3);
  });

  test('BoolIntConverter maps bool to 0 and 1', () {
    const converter = BoolIntConverter();

    expect(converter.toSql(true), 1);
    expect(converter.toSql(false), 0);
    expect(converter.fromSql(1), isTrue);
    expect(converter.fromSql(0), isFalse);
  });
}
