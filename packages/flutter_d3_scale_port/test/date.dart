// Ported from d3-scale v4.0.2 test/date.js (ISC, Mike Bostock).

/// date.js:1 `local(year, month, ...)`: a local [DateTime] with the 0-based
/// [month] of upstream (`0..11`).
///
/// A Dart [DateTime] takes the years 0 to 99 as they are, so the
/// `setFullYear` of upstream is not needed.
DateTime local([
  int year = 0,
  int month = 0,
  int day = 1,
  int hours = 0,
  int minutes = 0,
  int seconds = 0,
  int milliseconds = 0,
]) => DateTime(year, month + 1, day, hours, minutes, seconds, milliseconds);

/// date.js:17 `utc(year, month, ...)`: a UTC [DateTime] with the 0-based
/// [month] of upstream (`0..11`).
DateTime utc([
  int year = 0,
  int month = 0,
  int day = 1,
  int hours = 0,
  int minutes = 0,
  int seconds = 0,
  int milliseconds = 0,
]) => DateTime.utc(year, month + 1, day, hours, minutes, seconds, milliseconds);

/// Whether the host time zone is `America/Los_Angeles` on the DST
/// transitions of the upstream tests (they run with that `TZ`).
final bool isAmericaLosAngeles =
    DateTime(2011, 3, 13).timeZoneOffset == const Duration(hours: -8) &&
    DateTime(2011, 3, 13, 4).timeZoneOffset == const Duration(hours: -7) &&
    DateTime(2011, 11, 6).timeZoneOffset == const Duration(hours: -7) &&
    DateTime(2011, 11, 6, 3).timeZoneOffset == const Duration(hours: -8);
