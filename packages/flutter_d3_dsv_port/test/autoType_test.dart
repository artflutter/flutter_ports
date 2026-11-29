// Ported from d3-dsv v3.0.1 test/autoType-test.js (ISC, Mike Bostock).
// Upstream case names remain unchanged.
// DIVERGES(d3-dsv): harness-dsv-typed-tests, native forms.
// ignore_for_file: file_names

import 'package:flutter_d3_dsv_port/d3_dsv.dart';
import 'package:test/test.dart';

DsvValue infer(String text) => autoType({'foo': text})['foo']!;

void main() {
  test('autoType(object) mutates in-place', () {
    final row = {'foo': '4.2'};
    expect(autoType(row)['foo']!.asDouble, 4.2);
    expect(row, {'foo': '4.2'});
  });
  test('autoType(object) detects numbers', () {
    for (final (text, value) in [
      ('4.2', 4.2),
      ('04.2', 4.2),
      ('-4.2', -4.2),
      ('1e4', 10000.0),
    ]) {
      expect(infer(text).asDouble, value);
    }
  });
  test('autoType(object) detects NaN', () {
    expect(infer('NaN').asDouble, isNaN);
  });
  test('autoType(object) detects dates', () {
    expect(infer('2018-01').asDateTime, DateTime.utc(2018));
    expect(infer('2018-01-01').asDateTime, DateTime.utc(2018));
  });
  test('autoType(object) detects extended years', () {
    expect(infer('-010001-01-01T00:00:00Z').asDateTime, DateTime.utc(-10001));
    expect(infer('+010001-01-01T00:00:00Z').asDateTime, DateTime.utc(10001));
  });
  test('autoType(object) detects date-times', () {
    for (final (text, value) in [
      ('2018T00:00Z', DateTime.utc(2018)),
      ('2018T00:00+08:00', DateTime.utc(2017, 12, 31, 16)),
      ('2018-01T12:23', DateTime(2018, 1, 1, 12, 23)),
      ('2018-01T12:23Z', DateTime.utc(2018, 1, 1, 12, 23)),
      ('2018-01T12:23+00:00', DateTime.utc(2018, 1, 1, 12, 23)),
      ('2018-01-01T00:00', DateTime(2018)),
      ('2018-01-01T00:00+00:00', DateTime.utc(2018)),
      ('2018-01-01T00:00-00:00', DateTime.utc(2018)),
    ]) {
      expect(infer(text).asDateTime, value);
    }
  });
  test('autoType(object) detects booleans', () {
    expect(infer('true').asBool, true);
    expect(infer('false').asBool, false);
  });
  test('autoType(object) detects null', () {
    expect(infer(''), isA<DsvNull>());
  });
  test('autoType(object) detects strings', () {
    for (final text in [
      'yes',
      'no',
      '01/01/2018',
      'January 1, 2018',
      '1,431',
      r'$1.00',
      '(1.00)',
      'Nan',
      'True',
      'False',
      'TRUE',
      'FALSE',
      'NAN',
      'nan',
      'NA',
      'na',
    ]) {
      expect(infer(text).asString, text);
    }
  });
  test('autoType(object) ignores leading and trailing whitespace', () {
    expect(infer(' 4.2 ').asDouble, 4.2);
    expect(infer(' -4.2 ').asDouble, -4.2);
    expect(infer(' 1e4 ').asDouble, 10000);
    expect(infer(' 2018-01 ').asDateTime, DateTime.utc(2018));
    expect(infer(' 2018T00:00Z ').asDateTime, DateTime.utc(2018));
    expect(infer(' NaN ').asDouble, isNaN);
    expect(infer(' true ').asBool, true);
    expect(infer(' ').asString, isNull);
    expect(infer(' ').runtimeType, DsvNull);
  });
  test('autoType(array) mutates in-place', () {
    final row = {'0': '4.2'};
    expect(autoType(row)['0']!.asDouble, 4.2);
    expect(row['0'], '4.2');
  });
  test('autoType(array) can take an array', () {
    final typed = autoType({'0': '4.2', '1': ' 2018-01 '});
    expect(typed['0']!.asDouble, 4.2);
    expect(typed['1']!.asDateTime, DateTime.utc(2018));
  });
}
