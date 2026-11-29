// Ported from d3-scale v4.0.2 test/utcTime-test.js (ISC, Mike Bostock).
// ignore_for_file: file_names
// ignore_for_file: avoid_redundant_argument_values

import 'package:flutter_d3_color_port/d3_color.dart';
import 'package:flutter_d3_interpolate_port/d3_interpolate.dart'
    show interpolateHsl;
import 'package:flutter_d3_scale_port/d3_scale.dart';
import 'package:flutter_d3_time_port/d3_time.dart'
    show utcDay, utcMinute, utcMonth, utcWeek, utcYear;
import 'package:test/test.dart';

import 'date.dart';

void main() {
  test('scaleUtc.nice() is an alias for scaleUtc.nice(10)', () {
    final x = scaleUtc()
      ..domain = [utc(2009, 0, 1, 0, 17), utc(2009, 0, 1, 23, 42)];
    expect(x.nice().domain, [utc(2009, 0, 1), utc(2009, 0, 2)]);
  });

  test('scaleUtc.nice() can nice sub-second domains', () {
    final x = scaleUtc()
      ..domain = [utc(2013, 0, 1, 12, 0, 0, 0), utc(2013, 0, 1, 12, 0, 0, 128)];
    expect(x.nice().domain, [
      utc(2013, 0, 1, 12, 0, 0, 0),
      utc(2013, 0, 1, 12, 0, 0, 130),
    ]);
  });

  test('scaleUtc.nice() can nice multi-year domains', () {
    final x = scaleUtc()..domain = [utc(2001, 0, 1), utc(2138, 0, 1)];
    expect(x.nice().domain, [utc(2000, 0, 1), utc(2140, 0, 1)]);
  });

  test('scaleUtc.nice() can nice empty domains', () {
    final x = scaleUtc()
      ..domain = [utc(2009, 0, 1, 0, 12), utc(2009, 0, 1, 0, 12)];
    expect(x.nice().domain, [utc(2009, 0, 1, 0, 12), utc(2009, 0, 1, 0, 12)]);
  });

  test('scaleUtc.nice(count) nices using the specified tick count', () {
    final x = scaleUtc()
      ..domain = [utc(2009, 0, 1, 0, 17), utc(2009, 0, 1, 23, 42)];
    expect(x.nice(100).domain, [
      utc(2009, 0, 1, 0, 15),
      utc(2009, 0, 1, 23, 45),
    ]);
    expect(x.nice(10).domain, [utc(2009, 0, 1), utc(2009, 0, 2)]);
  });

  test('scaleUtc.nice(interval) nices using the specified time interval', () {
    final x = scaleUtc()
      ..domain = [utc(2009, 0, 1, 0, 12), utc(2009, 0, 1, 23, 48)];
    // DIVERGES(d3-scale): adapt-scale-time-datetime, typed interval overload.
    expect(x.niceByInterval(utcDay).domain, [utc(2009, 0, 1), utc(2009, 0, 2)]);
    expect(x.niceByInterval(utcWeek).domain, [
      utc(2008, 11, 28),
      utc(2009, 0, 4),
    ]);
    expect(x.niceByInterval(utcMonth).domain, [
      utc(2008, 11, 1),
      utc(2009, 1, 1),
    ]);
    expect(x.niceByInterval(utcYear).domain, [
      utc(2008, 0, 1),
      utc(2010, 0, 1),
    ]);
  });

  test('scaleUtc.nice(interval) can nice empty domains', () {
    final x = scaleUtc()
      ..domain = [utc(2009, 0, 1, 0, 12), utc(2009, 0, 1, 0, 12)];
    // DIVERGES(d3-scale): adapt-scale-time-datetime, typed interval overload.
    expect(x.niceByInterval(utcDay).domain, [utc(2009, 0, 1), utc(2009, 0, 2)]);
  });

  test(
    'scaleUtc.nice(interval) can nice a polylinear domain, only affecting its '
    'extent',
    () {
      // DIVERGES(d3-scale): adapt-scale-time-datetime, typed interval
      // overload.
      final x =
          (scaleUtc()
                ..domain = [
                  utc(2009, 0, 1, 0, 12),
                  utc(2009, 0, 1, 23, 48),
                  utc(2009, 0, 2, 23, 48),
                ])
              .niceByInterval(utcDay);
      expect(x.domain, [
        utc(2009, 0, 1),
        utc(2009, 0, 1, 23, 48),
        utc(2009, 0, 3),
      ]);
    },
  );

  test('scaleUtc.nice(interval.every(step)) nices using the specified time '
      'interval and step', () {
    final x = scaleUtc()
      ..domain = [utc(2009, 0, 1, 0, 12), utc(2009, 0, 1, 23, 48)];
    // DIVERGES(d3-scale): adapt-scale-time-datetime, typed interval
    // overload.
    expect(x.niceByInterval(utcDay.every(3)).domain, [
      utc(2009, 0, 1),
      utc(2009, 0, 4),
    ]);
    expect(x.niceByInterval(utcWeek.every(2)).domain, [
      utc(2008, 11, 21),
      utc(2009, 0, 4),
    ]);
    expect(x.niceByInterval(utcMonth.every(3)).domain, [
      utc(2008, 9, 1),
      utc(2009, 3, 1),
    ]);
    expect(x.niceByInterval(utcYear.every(10)).domain, [
      utc(2000, 0, 1),
      utc(2010, 0, 1),
    ]);
  });

  test('scaleUtc.copy() isolates changes to the domain', () {
    final x = scaleUtc()..domain = [utc(2009, 0, 1), utc(2010, 0, 1)];
    final y = x.copy();
    x.domain = [utc(2010, 0, 1), utc(2011, 0, 1)];
    expect(y.domain, [utc(2009, 0, 1), utc(2010, 0, 1)]);
    expect(x(utc(2010, 0, 1)), 0);
    expect(y(utc(2010, 0, 1)), 1);
    y.domain = [utc(2011, 0, 1), utc(2012, 0, 1)];
    expect(x(utc(2011, 0, 1)), 1);
    expect(y(utc(2011, 0, 1)), 0);
    expect(x.domain, [utc(2010, 0, 1), utc(2011, 0, 1)]);
    expect(y.domain, [utc(2011, 0, 1), utc(2012, 0, 1)]);
  });

  test('scaleUtc.copy() isolates changes to the range', () {
    final x = scaleUtc()..domain = [utc(2009, 0, 1), utc(2010, 0, 1)];
    final y = x.copy();
    x.range = [1, 2];
    expect(x.invert(1), utc(2009, 0, 1));
    expect(y.invert(1), utc(2010, 0, 1));
    expect(y.range, [0, 1]);
    y.range = [2, 3];
    expect(x.invert(2), utc(2010, 0, 1));
    expect(y.invert(2), utc(2009, 0, 1));
    expect(x.range, [1, 2]);
    expect(y.range, [2, 3]);
  });

  test('scaleUtc.copy() isolates changes to the interpolator', () {
    // DIVERGES(d3-scale): adapt-scale-typed-api, a typed Color range for
    // the color strings.
    final x = scaleUtcOf<Color>(
      domain: [utc(2009, 0, 1), utc(2010, 0, 1)],
      range: [color('red')!, color('blue')!],
    );
    final i = x.interpolate;
    final y = x.copy();
    x.interpolate = interpolateHsl;
    expect(x(utc(2009, 6, 1)).toString(), 'rgb(255, 0, 253)');
    expect(y(utc(2009, 6, 1)).toString(), 'rgb(129, 0, 126)');
    expect(y.interpolate, same(i));
  });

  test('scaleUtc.copy() isolates changes to clamping', () {
    final x = scaleUtc()
      ..domain = [utc(2009, 0, 1), utc(2010, 0, 1)]
      ..clamp = true;
    final y = x.copy();
    x.clamp = false;
    expect(x(utc(2011, 0, 1)), 2);
    expect(y(utc(2011, 0, 1)), 1);
    expect(y.clamp, true);
    y.clamp = false;
    expect(x(utc(2011, 0, 1)), 2);
    expect(y(utc(2011, 0, 1)), 2);
    expect(x.clamp, false);
  });

  test('scaleUtc.ticks(interval) observes the specified tick interval', () {
    final x = scaleUtc()
      ..domain = [utc(2011, 0, 1, 12, 1, 0), utc(2011, 0, 1, 12, 4, 4)];
    // DIVERGES(d3-scale): adapt-scale-time-datetime, typed interval overload.
    expect(x.ticksByInterval(utcMinute), [
      utc(2011, 0, 1, 12, 1),
      utc(2011, 0, 1, 12, 2),
      utc(2011, 0, 1, 12, 3),
      utc(2011, 0, 1, 12, 4),
    ]);
  });

  test(
    'scaleUtc.ticks(interval) observes the specified named tick interval',
    () {
      final x = scaleUtc()
        ..domain = [utc(2011, 0, 1, 12, 1, 0), utc(2011, 0, 1, 12, 4, 4)];
      // DIVERGES(d3-scale): adapt-scale-time-datetime, typed interval overload.
      expect(x.ticksByInterval(utcMinute), [
        utc(2011, 0, 1, 12, 1),
        utc(2011, 0, 1, 12, 2),
        utc(2011, 0, 1, 12, 3),
        utc(2011, 0, 1, 12, 4),
      ]);
    },
  );

  test(
    'scaleUtc.ticks(interval.every(step)) observes the specified tick interval '
    'and step',
    () {
      final x = scaleUtc()
        ..domain = [utc(2011, 0, 1, 12, 0, 0), utc(2011, 0, 1, 12, 33, 4)];
      // DIVERGES(d3-scale): adapt-scale-time-datetime, typed interval
      // overload.
      expect(x.ticksByInterval(utcMinute.every(10)!), [
        utc(2011, 0, 1, 12, 0),
        utc(2011, 0, 1, 12, 10),
        utc(2011, 0, 1, 12, 20),
        utc(2011, 0, 1, 12, 30),
      ]);
    },
  );

  test('scaleUtc.ticks(count) can generate sub-second ticks', () {
    final x = scaleUtc()
      ..domain = [utc(2011, 0, 1, 12, 0, 0), utc(2011, 0, 1, 12, 0, 1)];
    expect(x.ticks(4), [
      utc(2011, 0, 1, 12, 0, 0, 0),
      utc(2011, 0, 1, 12, 0, 0, 200),
      utc(2011, 0, 1, 12, 0, 0, 400),
      utc(2011, 0, 1, 12, 0, 0, 600),
      utc(2011, 0, 1, 12, 0, 0, 800),
      utc(2011, 0, 1, 12, 0, 1, 0),
    ]);
  });

  test('scaleUtc.ticks(count) can generate 1-second ticks', () {
    final x = scaleUtc()
      ..domain = [utc(2011, 0, 1, 12, 0, 0), utc(2011, 0, 1, 12, 0, 4)];
    expect(x.ticks(4), [
      utc(2011, 0, 1, 12, 0, 0),
      utc(2011, 0, 1, 12, 0, 1),
      utc(2011, 0, 1, 12, 0, 2),
      utc(2011, 0, 1, 12, 0, 3),
      utc(2011, 0, 1, 12, 0, 4),
    ]);
  });

  test('scaleUtc.ticks(count) can generate 5-second ticks', () {
    final x = scaleUtc()
      ..domain = [utc(2011, 0, 1, 12, 0, 0), utc(2011, 0, 1, 12, 0, 20)];
    expect(x.ticks(4), [
      utc(2011, 0, 1, 12, 0, 0),
      utc(2011, 0, 1, 12, 0, 5),
      utc(2011, 0, 1, 12, 0, 10),
      utc(2011, 0, 1, 12, 0, 15),
      utc(2011, 0, 1, 12, 0, 20),
    ]);
  });

  test('scaleUtc.ticks(count) can generate 15-second ticks', () {
    final x = scaleUtc()
      ..domain = [utc(2011, 0, 1, 12, 0, 0), utc(2011, 0, 1, 12, 0, 50)];
    expect(x.ticks(4), [
      utc(2011, 0, 1, 12, 0, 0),
      utc(2011, 0, 1, 12, 0, 15),
      utc(2011, 0, 1, 12, 0, 30),
      utc(2011, 0, 1, 12, 0, 45),
    ]);
  });

  test('scaleUtc.ticks(count) can generate 30-second ticks', () {
    final x = scaleUtc()
      ..domain = [utc(2011, 0, 1, 12, 0, 0), utc(2011, 0, 1, 12, 1, 50)];
    expect(x.ticks(4), [
      utc(2011, 0, 1, 12, 0, 0),
      utc(2011, 0, 1, 12, 0, 30),
      utc(2011, 0, 1, 12, 1, 0),
      utc(2011, 0, 1, 12, 1, 30),
    ]);
  });

  test('scaleUtc.ticks(count) can generate 1-minute ticks', () {
    final x = scaleUtc()
      ..domain = [utc(2011, 0, 1, 12, 0, 27), utc(2011, 0, 1, 12, 4, 12)];
    expect(x.ticks(4), [
      utc(2011, 0, 1, 12, 1),
      utc(2011, 0, 1, 12, 2),
      utc(2011, 0, 1, 12, 3),
      utc(2011, 0, 1, 12, 4),
    ]);
  });

  test('scaleUtc.ticks(count) can generate 5-minute ticks', () {
    final x = scaleUtc()
      ..domain = [utc(2011, 0, 1, 12, 3, 27), utc(2011, 0, 1, 12, 21, 12)];
    expect(x.ticks(4), [
      utc(2011, 0, 1, 12, 5),
      utc(2011, 0, 1, 12, 10),
      utc(2011, 0, 1, 12, 15),
      utc(2011, 0, 1, 12, 20),
    ]);
  });

  test('scaleUtc.ticks(count) can generate 15-minute ticks', () {
    final x = scaleUtc()
      ..domain = [utc(2011, 0, 1, 12, 8, 27), utc(2011, 0, 1, 13, 4, 12)];
    expect(x.ticks(4), [
      utc(2011, 0, 1, 12, 15),
      utc(2011, 0, 1, 12, 30),
      utc(2011, 0, 1, 12, 45),
      utc(2011, 0, 1, 13, 0),
    ]);
  });

  test('scaleUtc.ticks(count) can generate 30-minute ticks', () {
    final x = scaleUtc()
      ..domain = [utc(2011, 0, 1, 12, 28, 27), utc(2011, 0, 1, 14, 4, 12)];
    expect(x.ticks(4), [
      utc(2011, 0, 1, 12, 30),
      utc(2011, 0, 1, 13, 0),
      utc(2011, 0, 1, 13, 30),
      utc(2011, 0, 1, 14, 0),
    ]);
  });

  test('scaleUtc.ticks(count) can generate 1-hour ticks', () {
    final x = scaleUtc()
      ..domain = [utc(2011, 0, 1, 12, 28, 27), utc(2011, 0, 1, 16, 34, 12)];
    expect(x.ticks(4), [
      utc(2011, 0, 1, 13, 0),
      utc(2011, 0, 1, 14, 0),
      utc(2011, 0, 1, 15, 0),
      utc(2011, 0, 1, 16, 0),
    ]);
  });

  test('scaleUtc.ticks(count) can generate 3-hour ticks', () {
    final x = scaleUtc()
      ..domain = [utc(2011, 0, 1, 14, 28, 27), utc(2011, 0, 2, 1, 34, 12)];
    expect(x.ticks(4), [
      utc(2011, 0, 1, 15, 0),
      utc(2011, 0, 1, 18, 0),
      utc(2011, 0, 1, 21, 0),
      utc(2011, 0, 2, 0, 0),
    ]);
  });

  test('scaleUtc.ticks(count) can generate 6-hour ticks', () {
    final x = scaleUtc()
      ..domain = [utc(2011, 0, 1, 16, 28, 27), utc(2011, 0, 2, 14, 34, 12)];
    expect(x.ticks(4), [
      utc(2011, 0, 1, 18, 0),
      utc(2011, 0, 2, 0, 0),
      utc(2011, 0, 2, 6, 0),
      utc(2011, 0, 2, 12, 0),
    ]);
  });

  test('scaleUtc.ticks(count) can generate 12-hour ticks', () {
    final x = scaleUtc()
      ..domain = [utc(2011, 0, 1, 16, 28, 27), utc(2011, 0, 3, 21, 34, 12)];
    expect(x.ticks(4), [
      utc(2011, 0, 2, 0, 0),
      utc(2011, 0, 2, 12, 0),
      utc(2011, 0, 3, 0, 0),
      utc(2011, 0, 3, 12, 0),
    ]);
  });

  test('scaleUtc.ticks(count) can generate 1-day ticks', () {
    final x = scaleUtc()
      ..domain = [utc(2011, 0, 1, 16, 28, 27), utc(2011, 0, 5, 21, 34, 12)];
    expect(x.ticks(4), [
      utc(2011, 0, 2, 0, 0),
      utc(2011, 0, 3, 0, 0),
      utc(2011, 0, 4, 0, 0),
      utc(2011, 0, 5, 0, 0),
    ]);
  });

  test('scaleUtc.ticks(count) can generate 2-day ticks', () {
    final x = scaleUtc()
      ..domain = [utc(2011, 0, 2, 16, 28, 27), utc(2011, 0, 9, 21, 34, 12)];
    // DIVERGES(d3-scale): adapt-scale-d3-time-pin, d3-time 3.1.0 utcTicks
    // uses unixDay (d3-scale 4.0.2 tests lock d3-time 3.0.0): upstream
    // expects 2011-01-03, -05, -07 and -09.
    expect(x.ticks(4), [
      utc(2011, 0, 4, 0, 0),
      utc(2011, 0, 6, 0, 0),
      utc(2011, 0, 8, 0, 0),
    ]);
  });

  test('scaleUtc.ticks(count) can generate 1-week ticks', () {
    final x = scaleUtc()
      ..domain = [utc(2011, 0, 1, 16, 28, 27), utc(2011, 0, 23, 21, 34, 12)];
    expect(x.ticks(4), [
      utc(2011, 0, 2, 0, 0),
      utc(2011, 0, 9, 0, 0),
      utc(2011, 0, 16, 0, 0),
      utc(2011, 0, 23, 0, 0),
    ]);
  });

  test('scaleUtc.ticks(count) can generate 1-month ticks', () {
    final x = scaleUtc()..domain = [utc(2011, 0, 18), utc(2011, 4, 2)];
    expect(x.ticks(4), [
      utc(2011, 1, 1, 0, 0),
      utc(2011, 2, 1, 0, 0),
      utc(2011, 3, 1, 0, 0),
      utc(2011, 4, 1, 0, 0),
    ]);
  });

  test('scaleUtc.ticks(count) can generate 3-month ticks', () {
    final x = scaleUtc()..domain = [utc(2010, 11, 18), utc(2011, 10, 2)];
    expect(x.ticks(4), [
      utc(2011, 0, 1, 0, 0),
      utc(2011, 3, 1, 0, 0),
      utc(2011, 6, 1, 0, 0),
      utc(2011, 9, 1, 0, 0),
    ]);
  });

  test('scaleUtc.ticks(count) can generate 1-year ticks', () {
    final x = scaleUtc()..domain = [utc(2010, 11, 18), utc(2014, 2, 2)];
    expect(x.ticks(4), [
      utc(2011, 0, 1, 0, 0),
      utc(2012, 0, 1, 0, 0),
      utc(2013, 0, 1, 0, 0),
      utc(2014, 0, 1, 0, 0),
    ]);
  });

  test('scaleUtc.ticks(count) can generate multi-year ticks', () {
    final x = scaleUtc()..domain = [utc(0, 11, 18), utc(2014, 2, 2)];
    expect(x.ticks(6), [
      utc(500, 0, 1, 0, 0),
      utc(1000, 0, 1, 0, 0),
      utc(1500, 0, 1, 0, 0),
      utc(2000, 0, 1, 0, 0),
    ]);
  });

  test('scaleUtc.ticks(count) returns one tick for an empty domain', () {
    final x = scaleUtc()..domain = [utc(2014, 2, 2), utc(2014, 2, 2)];
    expect(x.ticks(6), [utc(2014, 2, 2)]);
  });

  test("scaleUtc.tickFormat()(date) formats year on New Year's", () {
    final f = scaleUtc().tickFormat();
    expect(f(utc(2011, 0, 1)), '2011');
    expect(f(utc(2012, 0, 1)), '2012');
    expect(f(utc(2013, 0, 1)), '2013');
  });

  test(
    'scaleUtc.tickFormat()(date) formats month on the 1st of each month',
    () {
      final f = scaleUtc().tickFormat();
      expect(f(utc(2011, 1, 1)), 'February');
      expect(f(utc(2011, 2, 1)), 'March');
      expect(f(utc(2011, 3, 1)), 'April');
    },
  );

  test('scaleUtc.tickFormat()(date) formats week on Sunday midnight', () {
    final f = scaleUtc().tickFormat();
    expect(f(utc(2011, 1, 6)), 'Feb 06');
    expect(f(utc(2011, 1, 13)), 'Feb 13');
    expect(f(utc(2011, 1, 20)), 'Feb 20');
  });

  test('scaleUtc.tickFormat()(date) formats date on midnight', () {
    final f = scaleUtc().tickFormat();
    expect(f(utc(2011, 1, 2)), 'Wed 02');
    expect(f(utc(2011, 1, 3)), 'Thu 03');
    expect(f(utc(2011, 1, 4)), 'Fri 04');
  });

  test('scaleUtc.tickFormat()(date) formats hour on minute zero', () {
    final f = scaleUtc().tickFormat();
    expect(f(utc(2011, 1, 2, 11)), '11 AM');
    expect(f(utc(2011, 1, 2, 12)), '12 PM');
    expect(f(utc(2011, 1, 2, 13)), '01 PM');
  });

  test('scaleUtc.tickFormat()(date) formats minute on second zero', () {
    final f = scaleUtc().tickFormat();
    expect(f(utc(2011, 1, 2, 11, 59)), '11:59');
    expect(f(utc(2011, 1, 2, 12, 1)), '12:01');
    expect(f(utc(2011, 1, 2, 12, 2)), '12:02');
  });

  test('scaleUtc.tickFormat()(date) otherwise, formats second', () {
    final f = scaleUtc().tickFormat();
    expect(f(utc(2011, 1, 2, 12, 1, 9)), ':09');
    expect(f(utc(2011, 1, 2, 12, 1, 10)), ':10');
    expect(f(utc(2011, 1, 2, 12, 1, 11)), ':11');
  });

  test('scaleUtc.tickFormat(count, specifier) returns a time format for the '
      'specified specifier', () {
    final f = scaleUtc().tickFormat(10, '%c');
    expect(f(utc(2011, 1, 2, 12)), '2/2/2011, 12:00:00 PM');
  });
}
