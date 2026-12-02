// Original code, not ported from D3: US county unemployment choropleth (@d3/choropleth/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart'
    as d3c;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart' as d3s;
import 'package:material_ui/material_ui.dart';

final class const _StateSeed({
  required final String code,
  required final String name,
  required final double baseRate,
  required final int cols,
  required final int rows,
  required final List<d3g.GeoPosition> ring,
});

/// 50 US states (clockwise spherical winding for `d3-geo`) with BLS-inspired
/// baseline unemployment rates and county subdivision grids.
const List<_StateSeed> _stateSeeds = <_StateSeed>[
  _StateSeed(
    code: 'WA',
    name: 'Washington',
    baseRate: 4.5,
    cols: 4,
    rows: 3,
    ring: <d3g.GeoPosition>[
      (-124.7, 48.4),
      (-122.7, 49.0),
      (-117.0, 49.0),
      (-117.0, 46.0),
      (-124.0, 46.2),
      (-124.7, 48.4),
    ],
  ),
  _StateSeed(
    code: 'OR',
    name: 'Oregon',
    baseRate: 4.3,
    cols: 4,
    rows: 3,
    ring: <d3g.GeoPosition>[
      (-124.0, 46.2),
      (-117.0, 46.0),
      (-117.0, 42.0),
      (-124.5, 42.0),
      (-124.0, 46.2),
    ],
  ),
  _StateSeed(
    code: 'CA',
    name: 'California',
    baseRate: 5.8,
    cols: 4,
    rows: 5,
    ring: <d3g.GeoPosition>[
      (-124.5, 42.0),
      (-120.0, 42.0),
      (-120.0, 39.0),
      (-114.6, 35.0),
      (-114.7, 32.7),
      (-117.1, 32.5),
      (-118.4, 33.8),
      (-120.6, 34.5),
      (-122.5, 37.8),
      (-124.4, 40.4),
      (-124.5, 42.0),
    ],
  ),
  _StateSeed(
    code: 'ID',
    name: 'Idaho',
    baseRate: 3.4,
    cols: 3,
    rows: 4,
    ring: <d3g.GeoPosition>[
      (-117.0, 49.0),
      (-116.0, 49.0),
      (-114.5, 45.5),
      (-111.0, 44.5),
      (-111.0, 42.0),
      (-117.0, 42.0),
      (-117.0, 49.0),
    ],
  ),
  _StateSeed(
    code: 'NV',
    name: 'Nevada',
    baseRate: 5.3,
    cols: 3,
    rows: 4,
    ring: <d3g.GeoPosition>[
      (-120.0, 42.0),
      (-114.0, 42.0),
      (-114.0, 37.0),
      (-114.6, 35.0),
      (-120.0, 39.0),
      (-120.0, 42.0),
    ],
  ),
  _StateSeed(
    code: 'MT',
    name: 'Montana',
    baseRate: 3.5,
    cols: 5,
    rows: 3,
    ring: <d3g.GeoPosition>[
      (-116.0, 49.0),
      (-104.0, 49.0),
      (-104.0, 45.0),
      (-111.0, 45.0),
      (-111.0, 44.5),
      (-114.5, 45.5),
      (-116.0, 49.0),
    ],
  ),
  _StateSeed(
    code: 'WY',
    name: 'Wyoming',
    baseRate: 3.7,
    cols: 4,
    rows: 3,
    ring: <d3g.GeoPosition>[
      (-111.0, 45.0),
      (-104.0, 45.0),
      (-104.0, 41.0),
      (-111.0, 41.0),
      (-111.0, 45.0),
    ],
  ),
  _StateSeed(
    code: 'UT',
    name: 'Utah',
    baseRate: 3.1,
    cols: 3,
    rows: 4,
    ring: <d3g.GeoPosition>[
      (-114.0, 42.0),
      (-111.0, 42.0),
      (-111.0, 41.0),
      (-109.0, 41.0),
      (-109.0, 37.0),
      (-114.0, 37.0),
      (-114.0, 42.0),
    ],
  ),
  _StateSeed(
    code: 'AZ',
    name: 'Arizona',
    baseRate: 6.2,
    cols: 3,
    rows: 4,
    ring: <d3g.GeoPosition>[
      (-114.0, 37.0),
      (-109.0, 37.0),
      (-109.0, 31.3),
      (-111.1, 31.3),
      (-114.7, 32.7),
      (-114.6, 35.0),
      (-114.0, 37.0),
    ],
  ),
  _StateSeed(
    code: 'CO',
    name: 'Colorado',
    baseRate: 3.4,
    cols: 4,
    rows: 3,
    ring: <d3g.GeoPosition>[
      (-109.0, 41.0),
      (-102.0, 41.0),
      (-102.0, 37.0),
      (-109.0, 37.0),
      (-109.0, 41.0),
    ],
  ),
  _StateSeed(
    code: 'NM',
    name: 'New Mexico',
    baseRate: 6.4,
    cols: 4,
    rows: 4,
    ring: <d3g.GeoPosition>[
      (-109.0, 37.0),
      (-103.0, 37.0),
      (-103.0, 32.0),
      (-106.5, 32.0),
      (-106.5, 31.8),
      (-109.0, 31.3),
      (-109.0, 37.0),
    ],
  ),
  _StateSeed(
    code: 'ND',
    name: 'North Dakota',
    baseRate: 2.3,
    cols: 4,
    rows: 3,
    ring: <d3g.GeoPosition>[
      (-104.0, 49.0),
      (-96.6, 49.0),
      (-96.6, 45.9),
      (-104.0, 45.9),
      (-104.0, 49.0),
    ],
  ),
  _StateSeed(
    code: 'SD',
    name: 'South Dakota',
    baseRate: 2.6,
    cols: 4,
    rows: 3,
    ring: <d3g.GeoPosition>[
      (-104.0, 45.9),
      (-96.6, 45.9),
      (-96.4, 43.0),
      (-104.0, 43.0),
      (-104.0, 45.9),
    ],
  ),
  _StateSeed(
    code: 'NE',
    name: 'Nebraska',
    baseRate: 2.7,
    cols: 5,
    rows: 3,
    ring: <d3g.GeoPosition>[
      (-104.0, 43.0),
      (-96.4, 43.0),
      (-95.3, 40.0),
      (-102.0, 40.0),
      (-102.0, 41.0),
      (-104.0, 41.0),
      (-104.0, 43.0),
    ],
  ),
  _StateSeed(
    code: 'KS',
    name: 'Kansas',
    baseRate: 3.3,
    cols: 5,
    rows: 3,
    ring: <d3g.GeoPosition>[
      (-102.0, 40.0),
      (-95.3, 40.0),
      (-94.6, 37.0),
      (-102.0, 37.0),
      (-102.0, 40.0),
    ],
  ),
  _StateSeed(
    code: 'OK',
    name: 'Oklahoma',
    baseRate: 4.1,
    cols: 5,
    rows: 3,
    ring: <d3g.GeoPosition>[
      (-103.0, 37.0),
      (-94.6, 37.0),
      (-94.4, 33.6),
      (-100.0, 34.5),
      (-100.0, 36.5),
      (-103.0, 36.5),
      (-103.0, 37.0),
    ],
  ),
  _StateSeed(
    code: 'TX',
    name: 'Texas',
    baseRate: 4.7,
    cols: 6,
    rows: 5,
    ring: <d3g.GeoPosition>[
      (-103.0, 36.5),
      (-100.0, 36.5),
      (-100.0, 34.5),
      (-94.4, 33.6),
      (-94.0, 29.7),
      (-95.0, 29.3),
      (-97.2, 27.8),
      (-97.2, 26.0),
      (-99.5, 27.5),
      (-101.0, 29.4),
      (-103.3, 29.0),
      (-104.7, 30.2),
      (-106.5, 31.8),
      (-106.5, 32.0),
      (-103.0, 32.0),
      (-103.0, 36.5),
    ],
  ),
  _StateSeed(
    code: 'MN',
    name: 'Minnesota',
    baseRate: 3.1,
    cols: 4,
    rows: 4,
    ring: <d3g.GeoPosition>[
      (-96.6, 49.0),
      (-95.1, 49.0),
      (-89.5, 48.0),
      (-92.1, 46.8),
      (-91.2, 43.5),
      (-96.5, 43.5),
      (-96.6, 49.0),
    ],
  ),
  _StateSeed(
    code: 'IA',
    name: 'Iowa',
    baseRate: 3,
    cols: 4,
    rows: 3,
    ring: <d3g.GeoPosition>[
      (-96.5, 43.5),
      (-91.2, 43.5),
      (-90.4, 42.0),
      (-91.4, 40.6),
      (-95.8, 40.6),
      (-96.4, 43.0),
      (-96.5, 43.5),
    ],
  ),
  _StateSeed(
    code: 'MO',
    name: 'Missouri',
    baseRate: 4.1,
    cols: 4,
    rows: 4,
    ring: <d3g.GeoPosition>[
      (-95.8, 40.6),
      (-91.4, 40.6),
      (-90.1, 38.6),
      (-89.2, 36.5),
      (-94.6, 36.5),
      (-95.3, 40.0),
      (-95.8, 40.6),
    ],
  ),
  _StateSeed(
    code: 'AR',
    name: 'Arkansas',
    baseRate: 4.6,
    cols: 4,
    rows: 3,
    ring: <d3g.GeoPosition>[
      (-94.6, 36.5),
      (-89.8, 36.5),
      (-91.0, 33.0),
      (-94.4, 33.0),
      (-94.6, 36.5),
    ],
  ),
  _StateSeed(
    code: 'LA',
    name: 'Louisiana',
    baseRate: 5.9,
    cols: 4,
    rows: 3,
    ring: <d3g.GeoPosition>[
      (-94.4, 33.0),
      (-91.0, 33.0),
      (-91.0, 31.0),
      (-89.4, 30.2),
      (-89.4, 29.1),
      (-91.2, 29.5),
      (-93.8, 29.7),
      (-94.0, 29.7),
      (-94.4, 33.0),
    ],
  ),
  _StateSeed(
    code: 'WI',
    name: 'Wisconsin',
    baseRate: 3.3,
    cols: 3,
    rows: 4,
    ring: <d3g.GeoPosition>[
      (-92.1, 46.8),
      (-87.5, 45.8),
      (-87.5, 42.5),
      (-90.4, 42.5),
      (-91.2, 43.5),
      (-92.1, 46.8),
    ],
  ),
  _StateSeed(
    code: 'IL',
    name: 'Illinois',
    baseRate: 5,
    cols: 3,
    rows: 4,
    ring: <d3g.GeoPosition>[
      (-90.4, 42.5),
      (-87.5, 42.5),
      (-87.5, 38.0),
      (-89.2, 37.0),
      (-90.1, 38.6),
      (-91.4, 40.6),
      (-90.4, 42.5),
    ],
  ),
  _StateSeed(
    code: 'MI',
    name: 'Michigan',
    baseRate: 5.2,
    cols: 3,
    rows: 4,
    ring: <d3g.GeoPosition>[
      (-87.5, 46.4),
      (-84.7, 46.5),
      (-83.5, 45.8),
      (-82.4, 43.0),
      (-83.1, 41.7),
      (-86.8, 41.7),
      (-86.4, 44.8),
      (-87.5, 46.4),
    ],
  ),
  _StateSeed(
    code: 'IN',
    name: 'Indiana',
    baseRate: 4.1,
    cols: 3,
    rows: 4,
    ring: <d3g.GeoPosition>[
      (-87.5, 41.7),
      (-84.8, 41.7),
      (-84.8, 38.7),
      (-87.5, 38.0),
      (-87.5, 41.7),
    ],
  ),
  _StateSeed(
    code: 'OH',
    name: 'Ohio',
    baseRate: 4.9,
    cols: 4,
    rows: 3,
    ring: <d3g.GeoPosition>[
      (-84.8, 41.7),
      (-80.5, 42.0),
      (-80.5, 39.7),
      (-82.6, 38.4),
      (-84.8, 38.7),
      (-84.8, 41.7),
    ],
  ),
  _StateSeed(
    code: 'KY',
    name: 'Kentucky',
    baseRate: 5.6,
    cols: 4,
    rows: 2,
    ring: <d3g.GeoPosition>[
      (-89.2, 37.0),
      (-87.5, 38.0),
      (-84.8, 38.7),
      (-82.6, 38.4),
      (-81.9, 37.2),
      (-83.5, 36.6),
      (-89.2, 36.6),
      (-89.2, 37.0),
    ],
  ),
  _StateSeed(
    code: 'TN',
    name: 'Tennessee',
    baseRate: 4.8,
    cols: 5,
    rows: 2,
    ring: <d3g.GeoPosition>[
      (-89.8, 36.6),
      (-81.7, 36.6),
      (-83.5, 35.0),
      (-90.1, 35.0),
      (-89.8, 36.6),
    ],
  ),
  _StateSeed(
    code: 'MS',
    name: 'Mississippi',
    baseRate: 6.9,
    cols: 3,
    rows: 4,
    ring: <d3g.GeoPosition>[
      (-90.1, 35.0),
      (-88.2, 35.0),
      (-88.4, 30.2),
      (-89.4, 30.2),
      (-91.0, 31.0),
      (-91.0, 33.0),
      (-90.1, 35.0),
    ],
  ),
  _StateSeed(
    code: 'AL',
    name: 'Alabama',
    baseRate: 6.1,
    cols: 3,
    rows: 4,
    ring: <d3g.GeoPosition>[
      (-88.2, 35.0),
      (-85.6, 35.0),
      (-85.0, 31.0),
      (-87.5, 30.3),
      (-88.4, 30.2),
      (-88.2, 35.0),
    ],
  ),
  _StateSeed(
    code: 'GA',
    name: 'Georgia',
    baseRate: 5.5,
    cols: 3,
    rows: 4,
    ring: <d3g.GeoPosition>[
      (-85.6, 35.0),
      (-83.1, 35.0),
      (-81.2, 32.0),
      (-81.4, 30.7),
      (-85.0, 31.0),
      (-85.6, 35.0),
    ],
  ),
  _StateSeed(
    code: 'FL',
    name: 'Florida',
    baseRate: 4.9,
    cols: 4,
    rows: 4,
    ring: <d3g.GeoPosition>[
      (-87.5, 30.3),
      (-85.0, 31.0),
      (-81.4, 30.7),
      (-80.5, 28.5),
      (-80.1, 25.8),
      (-81.1, 25.1),
      (-82.0, 26.5),
      (-82.7, 27.8),
      (-83.2, 29.3),
      (-84.2, 30.1),
      (-85.6, 30.1),
      (-87.5, 30.3),
    ],
  ),
  _StateSeed(
    code: 'SC',
    name: 'South Carolina',
    baseRate: 5.4,
    cols: 3,
    rows: 2,
    ring: <d3g.GeoPosition>[
      (-83.1, 35.0),
      (-80.8, 35.0),
      (-78.6, 33.9),
      (-79.9, 32.8),
      (-81.2, 32.0),
      (-83.1, 35.0),
    ],
  ),
  _StateSeed(
    code: 'NC',
    name: 'North Carolina',
    baseRate: 5.2,
    cols: 4,
    rows: 2,
    ring: <d3g.GeoPosition>[
      (-83.5, 35.0),
      (-81.7, 36.6),
      (-75.9, 36.6),
      (-75.5, 35.2),
      (-77.9, 33.9),
      (-78.6, 33.9),
      (-80.8, 35.0),
      (-83.5, 35.0),
    ],
  ),
  _StateSeed(
    code: 'WV',
    name: 'West Virginia',
    baseRate: 6.8,
    cols: 3,
    rows: 3,
    ring: <d3g.GeoPosition>[
      (-82.6, 38.4),
      (-80.5, 40.6),
      (-80.5, 39.7),
      (-79.5, 39.7),
      (-78.5, 39.5),
      (-80.1, 37.5),
      (-81.9, 37.2),
      (-82.6, 38.4),
    ],
  ),
  _StateSeed(
    code: 'VA',
    name: 'Virginia',
    baseRate: 4,
    cols: 4,
    rows: 2,
    ring: <d3g.GeoPosition>[
      (-83.5, 36.6),
      (-81.9, 37.2),
      (-80.1, 37.5),
      (-78.5, 39.5),
      (-77.2, 39.0),
      (-76.3, 38.0),
      (-75.9, 36.6),
      (-83.5, 36.6),
    ],
  ),
  _StateSeed(
    code: 'MD',
    name: 'Maryland',
    baseRate: 4.3,
    cols: 2,
    rows: 2,
    ring: <d3g.GeoPosition>[
      (-79.5, 39.7),
      (-75.8, 39.7),
      (-75.7, 38.5),
      (-75.2, 38.0),
      (-76.3, 38.0),
      (-77.2, 39.0),
      (-78.5, 39.5),
      (-79.5, 39.7),
    ],
  ),
  _StateSeed(
    code: 'DE',
    name: 'Delaware',
    baseRate: 4.4,
    cols: 1,
    rows: 2,
    ring: <d3g.GeoPosition>[
      (-75.8, 39.7),
      (-75.5, 39.7),
      (-75.0, 38.5),
      (-75.7, 38.5),
      (-75.8, 39.7),
    ],
  ),
  _StateSeed(
    code: 'PA',
    name: 'Pennsylvania',
    baseRate: 5.1,
    cols: 4,
    rows: 2,
    ring: <d3g.GeoPosition>[
      (-80.5, 42.0),
      (-75.1, 42.0),
      (-74.9, 41.3),
      (-75.1, 40.7),
      (-75.5, 39.7),
      (-80.5, 39.7),
      (-80.5, 42.0),
    ],
  ),
  _StateSeed(
    code: 'NJ',
    name: 'New Jersey',
    baseRate: 4.8,
    cols: 2,
    rows: 2,
    ring: <d3g.GeoPosition>[
      (-74.9, 41.3),
      (-74.2, 40.6),
      (-74.0, 40.0),
      (-74.9, 38.9),
      (-75.5, 39.7),
      (-75.1, 40.7),
      (-74.9, 41.3),
    ],
  ),
  _StateSeed(
    code: 'NY',
    name: 'New York',
    baseRate: 4.7,
    cols: 4,
    rows: 3,
    ring: <d3g.GeoPosition>[
      (-79.8, 42.0),
      (-79.0, 43.2),
      (-76.2, 44.1),
      (-74.8, 45.0),
      (-73.4, 45.0),
      (-73.3, 42.7),
      (-73.5, 42.0),
      (-73.6, 41.0),
      (-74.2, 40.6),
      (-74.9, 41.3),
      (-75.1, 42.0),
      (-79.8, 42.0),
    ],
  ),
  _StateSeed(
    code: 'CT',
    name: 'Connecticut',
    baseRate: 4.6,
    cols: 2,
    rows: 1,
    ring: <d3g.GeoPosition>[
      (-73.5, 42.0),
      (-71.8, 42.0),
      (-71.8, 41.3),
      (-73.6, 41.0),
      (-73.5, 42.0),
    ],
  ),
  _StateSeed(
    code: 'RI',
    name: 'Rhode Island',
    baseRate: 4.7,
    cols: 1,
    rows: 1,
    ring: <d3g.GeoPosition>[
      (-71.8, 42.0),
      (-71.1, 41.7),
      (-71.1, 41.3),
      (-71.8, 41.3),
      (-71.8, 42.0),
    ],
  ),
  _StateSeed(
    code: 'MA',
    name: 'Massachusetts',
    baseRate: 3.7,
    cols: 2,
    rows: 1,
    ring: <d3g.GeoPosition>[
      (-73.3, 42.7),
      (-70.9, 42.7),
      (-70.0, 41.8),
      (-71.1, 41.7),
      (-71.8, 42.0),
      (-73.5, 42.0),
      (-73.3, 42.7),
    ],
  ),
  _StateSeed(
    code: 'VT',
    name: 'Vermont',
    baseRate: 2.9,
    cols: 1,
    rows: 2,
    ring: <d3g.GeoPosition>[
      (-73.4, 45.0),
      (-71.6, 45.0),
      (-72.5, 42.7),
      (-73.3, 42.7),
      (-73.4, 45.0),
    ],
  ),
  _StateSeed(
    code: 'NH',
    name: 'New Hampshire',
    baseRate: 2.8,
    cols: 1,
    rows: 2,
    ring: <d3g.GeoPosition>[
      (-71.6, 45.0),
      (-71.1, 45.2),
      (-70.7, 43.1),
      (-70.9, 42.7),
      (-72.5, 42.7),
      (-71.6, 45.0),
    ],
  ),
  _StateSeed(
    code: 'ME',
    name: 'Maine',
    baseRate: 3.6,
    cols: 2,
    rows: 3,
    ring: <d3g.GeoPosition>[
      (-71.1, 45.2),
      (-69.2, 47.4),
      (-67.8, 47.0),
      (-67.0, 44.8),
      (-69.5, 43.8),
      (-70.7, 43.1),
      (-71.1, 45.2),
    ],
  ),
  _StateSeed(
    code: 'AK',
    name: 'Alaska',
    baseRate: 6.7,
    cols: 4,
    rows: 3,
    ring: <d3g.GeoPosition>[
      (-166.0, 60.0),
      (-165.0, 66.0),
      (-162.5, 69.8),
      (-156.5, 71.3),
      (-148.0, 70.2),
      (-141.0, 69.6),
      (-141.0, 60.2),
      (-134.0, 58.2),
      (-131.0, 55.2),
      (-135.5, 57.5),
      (-146.5, 60.5),
      (-152.0, 59.0),
      (-158.0, 56.5),
      (-163.0, 55.0),
      (-161.5, 58.5),
      (-166.0, 60.0),
    ],
  ),
  _StateSeed(
    code: 'HI',
    name: 'Hawaii',
    baseRate: 2.9,
    cols: 2,
    rows: 1,
    ring: <d3g.GeoPosition>[
      (-158.3, 21.6),
      (-155.8, 20.6),
      (-154.8, 19.5),
      (-155.7, 18.9),
      (-158.2, 21.2),
      (-158.3, 21.6),
    ],
  ),
];

final class _CountyFeature({
  required final int id,
  required final String name,
  required final String stateCode,
  required final String stateName,
  required final double rate,
  required final d3g.GeoPolygon geometry,
});

List<d3g.GeoPosition> _clipHalfPlane(
  List<d3g.GeoPosition> poly,
  bool Function(d3g.GeoPosition p) inside,
  d3g.GeoPosition Function(d3g.GeoPosition a, d3g.GeoPosition b) intersect,
) {
  if (poly.isEmpty) return const <d3g.GeoPosition>[];
  final out = <d3g.GeoPosition>[];
  var s = poly.last;
  var sIn = inside(s);
  for (final e in poly) {
    final eIn = inside(e);
    if (eIn) {
      if (!sIn) out.add(intersect(s, e));
      out.add(e);
    } else if (sIn) {
      out.add(intersect(s, e));
    }
    s = e;
    sIn = eIn;
  }
  return out;
}

List<d3g.GeoPosition>? _clipToRect(
  List<d3g.GeoPosition> openRing,
  double x0,
  double y0,
  double x1,
  double y1,
) {
  var poly = _clipHalfPlane(
    openRing,
    (p) => p.$1 >= x0,
    (a, b) => (x0, a.$2 + (b.$2 - a.$2) * (x0 - a.$1) / (b.$1 - a.$1)),
  );
  poly = _clipHalfPlane(
    poly,
    (p) => p.$1 <= x1,
    (a, b) => (x1, a.$2 + (b.$2 - a.$2) * (x1 - a.$1) / (b.$1 - a.$1)),
  );
  poly = _clipHalfPlane(
    poly,
    (p) => p.$2 >= y0,
    (a, b) => (a.$1 + (b.$1 - a.$1) * (y0 - a.$2) / (b.$2 - a.$2), y0),
  );
  poly = _clipHalfPlane(
    poly,
    (p) => p.$2 <= y1,
    (a, b) => (a.$1 + (b.$1 - a.$1) * (y1 - a.$2) / (b.$2 - a.$2), y1),
  );
  if (poly.length < 3) return null;
  var area = 0.0;
  for (var i = 0; i < poly.length; ++i) {
    final a = poly[i];
    final b = poly[(i + 1) % poly.length];
    area += a.$1 * b.$2 - b.$1 * a.$2;
  }
  if (area.abs() < 0.04) return null;
  // Ensure clockwise winding (negative shoelace area in +lon/+lat) for d3-geo.
  final ordered = area > 0 ? poly.reversed.toList() : poly;
  return <d3g.GeoPosition>[...ordered, ordered.first];
}

const List<String> _countyNames = <String>[
  'Jefferson',
  'Franklin',
  'Madison',
  'Lincoln',
  'Jackson',
  'Monroe',
  'Marion',
  'Grant',
  'Greene',
  'Clay',
  'Union',
  'Warren',
  'Clark',
  'Carroll',
  'Morgan',
  'Lee',
  'Wayne',
  'Mercer',
  'Knox',
  'Polk',
  'Douglas',
  'Fayette',
  'Marshall',
  'Henry',
  'Scott',
  'Pike',
  'Boone',
  'Shelby',
  'Perry',
  'Butler',
  'Lawrence',
  'Crawford',
];

final List<_CountyFeature> _counties = _buildCounties();

List<_CountyFeature> _buildCounties() {
  final result = <_CountyFeature>[];
  var id = 0;
  for (var si = 0; si < _stateSeeds.length; ++si) {
    final st = _stateSeeds[si];
    final open = st.ring.sublist(0, st.ring.length - 1);
    var minX = double.infinity;
    var maxX = double.negativeInfinity;
    var minY = double.infinity;
    var maxY = double.negativeInfinity;
    for (final (lon, lat) in open) {
      if (lon < minX) minX = lon;
      if (lon > maxX) maxX = lon;
      if (lat < minY) minY = lat;
      if (lat > maxY) maxY = lat;
    }
    final dx = (maxX - minX) / st.cols;
    final dy = (maxY - minY) / st.rows;
    var localIdx = 0;
    for (var r = 0; r < st.rows; ++r) {
      for (var c = 0; c < st.cols; ++c) {
        final x0 = minX + c * dx;
        final x1 = c == st.cols - 1 ? maxX : x0 + dx;
        final y0 = minY + r * dy;
        final y1 = r == st.rows - 1 ? maxY : y0 + dy;
        final clipped = _clipToRect(open, x0, y0, x1, y1);
        if (clipped == null) continue;
        final cx = (x0 + x1) * 0.5;
        final cy = (y0 + y1) * 0.5;
        // Correlated geographic variation around each state's baseline rate.
        final wave =
            math.sin(cx * 0.42 + cy * 0.55) * 1.45 +
            math.cos(cx * 0.85 - cy * 0.72) * 0.95 +
            math.sin((si * 7 + localIdx * 13) * 0.61) * 0.65;
        final rate = (st.baseRate + wave).clamp(1.2, 10.4);
        final countyName =
            '${_countyNames[(si * 5 + localIdx * 3) % _countyNames.length]} '
            'County';
        result.add(
          _CountyFeature(
            id: id++,
            name: countyName,
            stateCode: st.code,
            stateName: st.name,
            rate: rate,
            geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[clipped]),
          ),
        );
        localIdx++;
      }
    }
  }
  return result;
}

final List<d3g.GeoPolygon> _statePolygons = <d3g.GeoPolygon>[
  for (final s in _stateSeeds) d3g.GeoPolygon(<List<d3g.GeoPosition>>[s.ring]),
];

final d3g.GeoGeometryCollection _usCollection = d3g.GeoGeometryCollection(
  <d3g.GeoGeometry>[..._statePolygons],
);

enum _ChoroplethPalette(final String label) {
  blues('Blues'),
  ylGnBu('YlGnBu'),
  orRd('OrRd'),
}

List<Color> _quantizeColors(_ChoroplethPalette palette) {
  final interp = switch (palette) {
    _ChoroplethPalette.blues => d3c.interpolateBlues.toUiColorInterpolator(),
    _ChoroplethPalette.ylGnBu => d3c.interpolateYlGnBu.toUiColorInterpolator(),
    _ChoroplethPalette.orRd => d3c.interpolateOrRd.toUiColorInterpolator(),
  };
  return <Color>[for (var i = 0; i < 9; ++i) interp((i + 0.5) / 9)];
}

d3s.ScaleQuantize<Color> _buildColorScale(_ChoroplethPalette palette) =>
    d3s.scaleQuantizeOf<Color>(
      domain: const <double>[1, 10],
      range: _quantizeColors(palette),
    );

final class _ProjectedCounty({
  required final _CountyFeature feature,
  required final Path path,
});

/// The quantize class (0-8) of a rate: the domain and the class count are
/// fixed, so each palette only recolors the same nine classes.
final d3s.ScaleQuantize<int> _binScale = d3s.scaleQuantizeOf<int>(
  domain: const <double>[1, 10],
  range: List<int>.generate(9, (i) => i),
);

final class _CountyMapLayout({
  required final List<_ProjectedCounty> counties,
  required final List<Path> binFills,
  required final Path stateBorders,
  required final Size size,
});

/// Layouts by size and mode: the six thumbnail copies share one layout, and
/// a page reopened at the same size projects nothing again.
final Map<(Size, bool), _CountyMapLayout> _layoutCache =
    <(Size, bool), _CountyMapLayout>{};

_CountyMapLayout _countyMapLayout(Size size, {required bool compact}) {
  final key = (size, compact);
  final cached = _layoutCache[key];
  if (cached != null) return cached;
  if (_layoutCache.length > 8) _layoutCache.clear();
  return _layoutCache[key] = _buildCountyMapLayout(size, compact: compact);
}

_CountyMapLayout _buildCountyMapLayout(Size size, {required bool compact}) {
  final padH = compact ? 6.0 : 18.0;
  final padTop = compact ? 6.0 : 48.0;
  final padBottom = compact ? 6.0 : 16.0;
  final w = math.max<double>(20, size.width - padH * 2);
  final h = math.max<double>(20, size.height - padTop - padBottom);
  final proj = d3g.geoAlbersUsa();
  // A coarser resampling is invisible at thumbnail size.
  if (compact) proj.precision = 2;
  proj.fitExtent(((padH, padTop), (padH + w, padTop + h)), _usCollection);
  final geoPath = d3g.geoPath(proj);

  // A thumbnail fills one path per quantize class (counties never overlap);
  // the page draws each county on its own.
  final binFills = <Path>[
    if (compact)
      for (var i = 0; i < 9; ++i) Path(),
  ];
  final projected = <_ProjectedCounty>[];
  for (final c in _counties) {
    final path = geoPath.toUiPath(c.geometry);
    projected.add(_ProjectedCounty(feature: c, path: path));
    if (compact) binFills[_binScale(c.rate)].addPath(path, Offset.zero);
  }
  final borders = geoPath.toUiPath(_usCollection);
  return _CountyMapLayout(
    counties: projected,
    binFills: binFills,
    stateBorders: borders,
    size: size,
  );
}

final d3s.ScaleQuantize<Color> _thumbnailScale = _buildColorScale(
  _ChoroplethPalette.blues,
);

/// Live miniature thumbnail for the US county choropleth gallery card.
class const ChoroplethThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ChoroplethThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final layout = _countyMapLayout(size, compact: true);
        return CustomPaint(
          size: size,
          painter: _ChoroplethPainter(
            layout: layout,
            scale: _thumbnailScale,
            colorScheme: scheme,
            compact: true,
            devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
          ),
        );
      },
    );
  }
}

/// Interactive US county-level unemployment choropleth (`@d3/choropleth/2`).
class const ChoroplethPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ChoroplethPage].
  this;

  @override
  State<ChoroplethPage> createState() => _ChoroplethPageState();
}

class _ChoroplethPageState() extends State<ChoroplethPage> {
  _ChoroplethPalette _palette = _ChoroplethPalette.blues;
  late d3s.ScaleQuantize<Color> _scale = _buildColorScale(_palette);

  /// The hovered county id: a pointer move repaints the overlay and the
  /// readout only, never the page.
  final ValueNotifier<int?> _hoveredId = ValueNotifier<int?>(null);

  @override
  void dispose() {
    _hoveredId.dispose();
    super.dispose();
  }

  _CountyFeature? _hitTest(Offset pt, _CountyMapLayout layout) {
    for (var i = layout.counties.length - 1; i >= 0; --i) {
      if (layout.counties[i].path.contains(pt)) {
        return layout.counties[i].feature;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final readoutStyle = theme.textTheme.bodySmall?.copyWith(
      fontFamily: 'monospace',
      color: scheme.onSurfaceVariant,
    );

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Color ramp',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final p in _ChoroplethPalette.values)
            ChoiceChip(
              label: Text(p.label),
              selected: _palette == p,
              onSelected: (_) => setState(() {
                _palette = p;
                _scale = _buildColorScale(p);
              }),
            ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredId,
        builder: (context, hoveredId, _) {
          final hovered = hoveredId == null
              ? null
              : _counties.where((c) => c.id == hoveredId).firstOrNull;
          return Text(
            hovered == null
                ? 'Hover any US county (${_counties.length} regions) to '
                      'inspect unemployment rate · 9-class scaleQuantize'
                : '${hovered.name}, ${hovered.stateName} '
                      '(${hovered.stateCode}) · '
                      'Unemployment: ${hovered.rate.toStringAsFixed(1)}%',
            style: readoutStyle,
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final layout = _countyMapLayout(size, compact: false);
          return MouseRegion(
            cursor: SystemMouseCursors.basic,
            onHover: (e) =>
                _hoveredId.value = _hitTest(e.localPosition, layout)?.id,
            onExit: (_) => _hoveredId.value = null,
            child: CustomPaint(
              size: size,
              painter: _ChoroplethPainter(
                layout: layout,
                scale: _scale,
                colorScheme: scheme,
                compact: false,
                devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
              ),
              foregroundPainter: _ChoroplethHoverPainter(
                layout: layout,
                hoveredId: _hoveredId,
                colorScheme: scheme,
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_geo_port (geoAlbersUsa, geoPath, '
          'GeoPathUi.toUiPath), flutter_d3_scale_port (scaleQuantizeOf), and '
          'flutter_d3_scale_chromatic_port (interpolateBlues, '
          'interpolateYlGnBu, interpolateOrRd).',
    );
  }
}

/// The outline of the hovered county, over the base map.
class _ChoroplethHoverPainter({
  required final _CountyMapLayout layout,
  required final ValueNotifier<int?> hoveredId,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoveredId);

  @override
  void paint(Canvas canvas, Size size) {
    final id = hoveredId.value;
    if (id == null) return;
    for (final item in layout.counties) {
      if (item.feature.id != id) continue;
      canvas.drawPath(
        item.path,
        Paint()
          ..color = colorScheme.onSurface
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 2.0,
      );
      return;
    }
  }

  @override
  bool shouldRepaint(covariant _ChoroplethHoverPainter oldDelegate) =>
      layout != oldDelegate.layout ||
      hoveredId != oldDelegate.hoveredId ||
      colorScheme != oldDelegate.colorScheme;
}

class _ChoroplethPainter({
  required final _CountyMapLayout layout,
  required final d3s.ScaleQuantize<Color> scale,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view: the thin border strokes are
  /// hairlines whose alpha keeps the ink of their logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dark = colorScheme.brightness == Brightness.dark;
    final fillPaint = Paint()..style = PaintingStyle.fill;
    if (compact) {
      // One fill per quantize class and no county borders: they are
      // sub-pixel separators at thumbnail size.
      final colors = scale.range;
      for (var i = 0; i < layout.binFills.length; ++i) {
        fillPaint.color = colors[i];
        canvas.drawPath(layout.binFills[i], fillPaint);
      }
    } else {
      // A hairline (width 0, one device pixel) is the cheapest stroke on the
      // web renderer; the alpha scaled by width * devicePixelRatio keeps the
      // ink of the old 0.45 logical px stroke.
      final countyStroke = Paint()
        ..color = (dark ? const Color(0xFF0F172A) : Colors.white).withValues(
          alpha: (0.35 * 0.45 * devicePixelRatio).clamp(0.0, 1.0),
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0;
      for (final item in layout.counties) {
        fillPaint.color = scale(item.feature.rate);
        canvas
          ..drawPath(item.path, fillPaint)
          ..drawPath(item.path, countyStroke);
      }
    }

    // Crisp state outlines over the county grid. The compact outline is a
    // hairline (the cheapest stroke on the web renderer); its alpha keeps
    // the ink of the old 0.55 logical px stroke.
    final stateColor = dark ? const Color(0xFF0B1120) : Colors.white;
    canvas.drawPath(
      layout.stateBorders,
      Paint()
        ..color = compact
            ? stateColor.withValues(
                alpha: (stateColor.a * 0.55 * devicePixelRatio).clamp(0.0, 1.0),
              )
            : stateColor
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = compact ? 0 : 1.1,
    );

    if (!compact) {
      _paintLegend(canvas, size, dark);
    }
  }

  void _paintLegend(Canvas canvas, Size size, bool dark) {
    final swatches = scale.range;
    final thresholds = scale.thresholds();
    final legendW = math.min<double>(
      260,
      math.max<double>(150, size.width - 32),
    );
    final x0 = math.max<double>(16, size.width - legendW - 22);
    const y0 = 24.0;
    const barH = 10.0;
    final sw = legendW / swatches.length;

    TextPainter(
        text: TextSpan(
          text: 'Unemployment rate (%)',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, Offset(x0, y0 - 16));

    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < swatches.length; ++i) {
      paint.color = swatches[i];
      canvas.drawRect(Rect.fromLTWH(x0 + i * sw, y0, sw + 0.5, barH), paint);
    }

    final borderColor = dark
        ? Colors.white.withValues(alpha: 0.3)
        : Colors.black.withValues(alpha: 0.25);
    canvas.drawRect(
      Rect.fromLTWH(x0, y0, legendW, barH),
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7,
    );

    final tickPaint = Paint()
      ..color = colorScheme.onSurface.withValues(alpha: 0.65)
      ..strokeWidth = 1;

    for (var i = 0; i < thresholds.length; ++i) {
      final tx = x0 + (i + 1) * sw;
      canvas.drawLine(Offset(tx, y0), Offset(tx, y0 + barH + 4), tickPaint);
      if (i.isEven || thresholds.length <= 6) {
        final tp = TextPainter(
          text: TextSpan(
            text: thresholds[i].round().toString(),
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 9.5,
              fontFamily: 'monospace',
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(tx - tp.width * 0.5, y0 + barH + 5));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ChoroplethPainter oldDelegate) =>
      layout != oldDelegate.layout ||
      colorScheme != oldDelegate.colorScheme ||
      scale.range.first != oldDelegate.scale.range.first ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
