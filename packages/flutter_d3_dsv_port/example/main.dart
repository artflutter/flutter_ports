// Original code, not ported from d3-dsv: typed parsing example.
// ignore_for_file: avoid_print
import 'package:flutter_d3_dsv_port/d3_dsv.dart';

void main() {
  final people = csvParseAs(
    'name,age\nAda,36',
    (row, index, columns) => (name: row['name']!, age: int.parse(row['age']!)),
  );
  print(people.first);
  print(csvFormat(csvParse('name,age\nAda,36')));
}
