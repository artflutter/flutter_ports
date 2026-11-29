// Ported from d3-scale v4.0.2 test/roundEpsilon.js (ISC, Mike Bostock).
// ignore_for_file: file_names

/// roundEpsilon.js:1 `roundEpsilon(x)`: [x] rounded to 12 decimals
/// (`Math.round(x * 1e12) / 1e12`).
double roundEpsilon(num x) {
  final y = x * 1e12;
  final r = y.roundToDouble();
  return (r - y == -0.5 ? -(-r - 1) : r) / 1e12;
}
