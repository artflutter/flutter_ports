// Original code, not ported from D3: Bivariate choropleth (@d3/bivariate-choropleth).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart' as d3s;
import 'package:material_ui/material_ui.dart';

final class const _RegionSeed({
  required final String code,
  required final String name,
  required final double diabetesBase,
  required final double obesityBase,
  required final int cols,
  required final int rows,
  required final List<d3g.GeoPosition> ring,
});

/// 50 US states (clockwise spherical winding for `d3-geo`) seeded with
/// CDC-inspired adult diabetes (%) and obesity (%) prevalence baselines.
const List<_RegionSeed> _regionSeeds = <_RegionSeed>[
  _RegionSeed(
    code: 'WA',
    name: 'Washington',
    diabetesBase: 8.8,
    obesityBase: 28,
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
  _RegionSeed(
    code: 'OR',
    name: 'Oregon',
    diabetesBase: 9.2,
    obesityBase: 29.5,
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
  _RegionSeed(
    code: 'CA',
    name: 'California',
    diabetesBase: 10.1,
    obesityBase: 26.8,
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
  _RegionSeed(
    code: 'ID',
    name: 'Idaho',
    diabetesBase: 8.6,
    obesityBase: 30.2,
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
  _RegionSeed(
    code: 'NV',
    name: 'Nevada',
    diabetesBase: 10.6,
    obesityBase: 30.8,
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
  _RegionSeed(
    code: 'MT',
    name: 'Montana',
    diabetesBase: 7.9,
    obesityBase: 28.5,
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
  _RegionSeed(
    code: 'WY',
    name: 'Wyoming',
    diabetesBase: 8.2,
    obesityBase: 30.5,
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
  _RegionSeed(
    code: 'UT',
    name: 'Utah',
    diabetesBase: 7.7,
    obesityBase: 28.4,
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
  _RegionSeed(
    code: 'AZ',
    name: 'Arizona',
    diabetesBase: 11.4,
    obesityBase: 31.2,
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
  _RegionSeed(
    code: 'CO',
    name: 'Colorado',
    diabetesBase: 7.1,
    obesityBase: 24.4,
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
  _RegionSeed(
    code: 'NM',
    name: 'New Mexico',
    diabetesBase: 11.8,
    obesityBase: 31.6,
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
  _RegionSeed(
    code: 'ND',
    name: 'North Dakota',
    diabetesBase: 8.8,
    obesityBase: 34.4,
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
  _RegionSeed(
    code: 'SD',
    name: 'South Dakota',
    diabetesBase: 9.1,
    obesityBase: 33.8,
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
  _RegionSeed(
    code: 'NE',
    name: 'Nebraska',
    diabetesBase: 9.4,
    obesityBase: 34.2,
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
  _RegionSeed(
    code: 'KS',
    name: 'Kansas',
    diabetesBase: 10.2,
    obesityBase: 34.8,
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
  _RegionSeed(
    code: 'OK',
    name: 'Oklahoma',
    diabetesBase: 12.1,
    obesityBase: 36.6,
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
  _RegionSeed(
    code: 'TX',
    name: 'Texas',
    diabetesBase: 12.2,
    obesityBase: 35.1,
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
  _RegionSeed(
    code: 'MN',
    name: 'Minnesota',
    diabetesBase: 8.3,
    obesityBase: 31,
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
  _RegionSeed(
    code: 'IA',
    name: 'Iowa',
    diabetesBase: 9.6,
    obesityBase: 35.4,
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
  _RegionSeed(
    code: 'MO',
    name: 'Missouri',
    diabetesBase: 11.1,
    obesityBase: 35.2,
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
  _RegionSeed(
    code: 'AR',
    name: 'Arkansas',
    diabetesBase: 13.4,
    obesityBase: 37.8,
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
  _RegionSeed(
    code: 'LA',
    name: 'Louisiana',
    diabetesBase: 13.9,
    obesityBase: 38.2,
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
  _RegionSeed(
    code: 'WI',
    name: 'Wisconsin',
    diabetesBase: 9.2,
    obesityBase: 33.9,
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
  _RegionSeed(
    code: 'IL',
    name: 'Illinois',
    diabetesBase: 10.6,
    obesityBase: 33,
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
  _RegionSeed(
    code: 'MI',
    name: 'Michigan',
    diabetesBase: 11.4,
    obesityBase: 35.1,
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
  _RegionSeed(
    code: 'IN',
    name: 'Indiana',
    diabetesBase: 11.6,
    obesityBase: 36,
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
  _RegionSeed(
    code: 'OH',
    name: 'Ohio',
    diabetesBase: 11.8,
    obesityBase: 35.8,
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
  _RegionSeed(
    code: 'KY',
    name: 'Kentucky',
    diabetesBase: 13.5,
    obesityBase: 37.9,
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
  _RegionSeed(
    code: 'TN',
    name: 'Tennessee',
    diabetesBase: 13.1,
    obesityBase: 36.9,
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
  _RegionSeed(
    code: 'MS',
    name: 'Mississippi',
    diabetesBase: 14.8,
    obesityBase: 39.4,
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
  _RegionSeed(
    code: 'AL',
    name: 'Alabama',
    diabetesBase: 14.4,
    obesityBase: 38.5,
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
  _RegionSeed(
    code: 'GA',
    name: 'Georgia',
    diabetesBase: 12.6,
    obesityBase: 34.8,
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
  _RegionSeed(
    code: 'FL',
    name: 'Florida',
    diabetesBase: 12,
    obesityBase: 30.4,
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
  _RegionSeed(
    code: 'SC',
    name: 'South Carolina',
    diabetesBase: 13,
    obesityBase: 35.6,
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
  _RegionSeed(
    code: 'NC',
    name: 'North Carolina',
    diabetesBase: 11.9,
    obesityBase: 33.8,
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
  _RegionSeed(
    code: 'WV',
    name: 'West Virginia',
    diabetesBase: 15.2,
    obesityBase: 39.8,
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
  _RegionSeed(
    code: 'VA',
    name: 'Virginia',
    diabetesBase: 10.6,
    obesityBase: 32.1,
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
  _RegionSeed(
    code: 'MD',
    name: 'Maryland',
    diabetesBase: 10.7,
    obesityBase: 32.2,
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
  _RegionSeed(
    code: 'DE',
    name: 'Delaware',
    diabetesBase: 11.2,
    obesityBase: 33.4,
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
  _RegionSeed(
    code: 'PA',
    name: 'Pennsylvania',
    diabetesBase: 10.8,
    obesityBase: 32.6,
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
  _RegionSeed(
    code: 'NJ',
    name: 'New Jersey',
    diabetesBase: 10.1,
    obesityBase: 27.6,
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
  _RegionSeed(
    code: 'NY',
    name: 'New York',
    diabetesBase: 9.8,
    obesityBase: 28,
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
  _RegionSeed(
    code: 'CT',
    name: 'Connecticut',
    diabetesBase: 9.4,
    obesityBase: 28.2,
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
  _RegionSeed(
    code: 'RI',
    name: 'Rhode Island',
    diabetesBase: 9.8,
    obesityBase: 29,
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
  _RegionSeed(
    code: 'MA',
    name: 'Massachusetts',
    diabetesBase: 8.6,
    obesityBase: 25.8,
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
  _RegionSeed(
    code: 'VT',
    name: 'Vermont',
    diabetesBase: 8.1,
    obesityBase: 26.8,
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
  _RegionSeed(
    code: 'NH',
    name: 'New Hampshire',
    diabetesBase: 8.5,
    obesityBase: 29.2,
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
  _RegionSeed(
    code: 'ME',
    name: 'Maine',
    diabetesBase: 9.9,
    obesityBase: 31.2,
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
  _RegionSeed(
    code: 'AK',
    name: 'Alaska',
    diabetesBase: 8.5,
    obesityBase: 31.8,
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
  _RegionSeed(
    code: 'HI',
    name: 'Hawaii',
    diabetesBase: 10.4,
    obesityBase: 24.5,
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

final class _BivariateDistrict({
  required final int id,
  required final String label,
  required final String stateCode,
  required final double diabetes,
  required final double obesity,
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
  final ordered = area > 0 ? poly.reversed.toList() : poly;
  return <d3g.GeoPosition>[...ordered, ordered.first];
}

final List<_BivariateDistrict> _districts = _buildDistricts();

List<_BivariateDistrict> _buildDistricts() {
  final out = <_BivariateDistrict>[];
  var id = 0;
  for (var si = 0; si < _regionSeeds.length; ++si) {
    final st = _regionSeeds[si];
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
    var local = 0;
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
        final dNoise =
            math.sin(cx * 0.35 + cy * 0.45) * 1.6 +
            math.cos(cx * 0.9 - cy * 0.5) * 0.8;
        final oNoise =
            math.cos(cx * 0.28 - cy * 0.52) * 2.8 +
            math.sin(cx * 0.7 + cy * 0.8) * 1.4;
        final diabetes = (st.diabetesBase + dNoise).clamp(5.2, 18.2);
        final obesity = (st.obesityBase + oNoise).clamp(19.5, 44.5);
        out.add(
          _BivariateDistrict(
            id: id++,
            label: '${st.name} District ${local + 1}',
            stateCode: st.code,
            diabetes: diabetes,
            obesity: obesity,
            geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[clipped]),
          ),
        );
        local++;
      }
    }
  }
  return out;
}

final d3g.GeoGeometryCollection _usCollection = d3g.GeoGeometryCollection(
  <d3g.GeoGeometry>[
    for (final s in _regionSeeds)
      d3g.GeoPolygon(<List<d3g.GeoPosition>>[s.ring]),
  ],
);

final d3s.ScaleQuantile<int> _diabetesScale = d3s.scaleQuantile<int>(
  domain: <double>[for (final d in _districts) d.diabetes],
  range: const <int>[0, 1, 2],
);

final d3s.ScaleQuantile<int> _obesityScale = d3s.scaleQuantile<int>(
  domain: <double>[for (final d in _districts) d.obesity],
  range: const <int>[0, 1, 2],
);

/// 3×3 bivariate color schemes indexed as `y * 3 + x` where `x` is Diabetes
/// tertile (0..2) and `y` is Obesity tertile (0..2).
enum _BivariateScheme(final String label, final List<Color> colors) {
  bluePink('Blue–Pink', <Color>[
    Color(0xFFE8E8E8),
    Color(0xFFACE4E4),
    Color(0xFF5AC8C8),
    Color(0xFFDFB0D6),
    Color(0xFFA5ADD3),
    Color(0xFF5698B9),
    Color(0xFFBE64AC),
    Color(0xFF8C62AA),
    Color(0xFF3B4994),
  ]),
  tealGold('Teal–Gold', <Color>[
    Color(0xFFE8E8E8),
    Color(0xFFB5D8D1),
    Color(0xFF3A9D8F),
    Color(0xFFEBD2A0),
    Color(0xFFB8B89E),
    Color(0xFF4F817B),
    Color(0xFFD99B26),
    Color(0xFF9C7E3D),
    Color(0xFF3D5A52),
  ]),
  purpleGreen('Purple–Green', <Color>[
    Color(0xFFE8E8E8),
    Color(0xFFB8D6BE),
    Color(0xFF73AE80),
    Color(0xFFCBB8D7),
    Color(0xFF90B2B3),
    Color(0xFF5A9178),
    Color(0xFF9972AF),
    Color(0xFF6C6D94),
    Color(0xFF2A5A5B),
  ]),
}

const List<String> _tierLabels = <String>['Low', 'Medium', 'High'];

final class _ProjectedDistrict({
  required final _BivariateDistrict district,
  required final Path path,
  required final int xClass,
  required final int yClass,
});

final class _BivariateMapLayout({
  required final List<_ProjectedDistrict> districts,
  required final List<Path> classFills,
  required final Path stateBorders,
  required final Size size,
});

/// Layouts by size and mode: the six thumbnail copies share one layout, and
/// a page reopened at the same size projects nothing again.
final Map<(Size, bool), _BivariateMapLayout> _layoutCache =
    <(Size, bool), _BivariateMapLayout>{};

_BivariateMapLayout _bivariateLayout(Size size, {required bool compact}) {
  final key = (size, compact);
  final cached = _layoutCache[key];
  if (cached != null) return cached;
  if (_layoutCache.length > 8) _layoutCache.clear();
  return _layoutCache[key] = _buildBivariateLayout(size, compact: compact);
}

_BivariateMapLayout _buildBivariateLayout(Size size, {required bool compact}) {
  final padH = compact ? 6.0 : 18.0;
  final padV = compact ? 6.0 : 18.0;
  final w = math.max<double>(20, size.width - padH * 2);
  final h = math.max<double>(20, size.height - padV * 2);
  final proj = d3g.geoAlbersUsa();
  // A coarser resampling is invisible at thumbnail size.
  if (compact) proj.precision = 2;
  proj.fitExtent(((padH, padV), (padH + w, padV + h)), _usCollection);
  final geoPath = d3g.geoPath(proj);

  // A thumbnail fills one path per matrix class (`y * 3 + x`; districts
  // never overlap); the page draws each district on its own.
  final classFills = <Path>[
    if (compact)
      for (var i = 0; i < 9; ++i) Path(),
  ];
  final items = <_ProjectedDistrict>[];
  for (final d in _districts) {
    final item = _ProjectedDistrict(
      district: d,
      path: geoPath.toUiPath(d.geometry),
      xClass: _diabetesScale(d.diabetes),
      yClass: _obesityScale(d.obesity),
    );
    items.add(item);
    if (compact) {
      classFills[item.yClass * 3 + item.xClass].addPath(item.path, Offset.zero);
    }
  }
  return _BivariateMapLayout(
    districts: items,
    classFills: classFills,
    stateBorders: geoPath.toUiPath(_usCollection),
    size: size,
  );
}

/// The center and the cell size of the rotated legend matrix.
({double cx, double cy, double cell}) _legendGeometry(
  Size size, {
  required bool compact,
}) {
  final cell = compact ? 7.0 : (size.width < 520 ? 15.0 : 20.0);
  final diag = cell * 3 * math.sqrt2;
  final margin = compact ? 6.0 : 22.0;
  return (
    cx: size.width - diag * 0.5 - margin - (compact ? 0 : 12),
    cy: size.height - diag * 0.5 - margin - (compact ? 0 : 10),
    cell: cell,
  );
}

/// Live miniature thumbnail for the Bivariate choropleth gallery card.
class const BivariateChoroplethThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [BivariateChoroplethThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final layout = _bivariateLayout(size, compact: true);
        return CustomPaint(
          size: size,
          painter: _BivariateChoroplethPainter(
            layout: layout,
            palette: _BivariateScheme.bluePink,
            colorScheme: scheme,
            compact: true,
            devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
          ),
        );
      },
    );
  }
}

/// Interactive 3×3 bivariate US choropleth (`@d3/bivariate-choropleth`).
class const BivariateChoroplethPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [BivariateChoroplethPage].
  this;

  @override
  State<BivariateChoroplethPage> createState() =>
      _BivariateChoroplethPageState();
}

class _BivariateChoroplethPageState() extends State<BivariateChoroplethPage> {
  _BivariateScheme _palette = _BivariateScheme.bluePink;

  /// The hovered district: a pointer move repaints the overlay and the
  /// readout only, never the page.
  final ValueNotifier<_ProjectedDistrict?> _hovered =
      ValueNotifier<_ProjectedDistrict?>(null);

  @override
  void dispose() {
    _hovered.dispose();
    super.dispose();
  }

  _ProjectedDistrict? _hitTest(Offset pt, _BivariateMapLayout layout) {
    for (var i = layout.districts.length - 1; i >= 0; --i) {
      if (layout.districts[i].path.contains(pt)) {
        return layout.districts[i];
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
            '3×3 Palette',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final p in _BivariateScheme.values)
            ChoiceChip(
              label: Text(p.label),
              selected: _palette == p,
              onSelected: (_) => setState(() => _palette = p),
            ),
        ],
      ),
      readout: ValueListenableBuilder<_ProjectedDistrict?>(
        valueListenable: _hovered,
        builder: (context, item, _) {
          final hovered = item?.district;
          return Text(
            hovered == null
                ? 'Hover any US region to compare Diabetes vs. Obesity '
                      'tertiles · 3×3 quantile matrix'
                : '${hovered.label} (${hovered.stateCode}) · '
                      'Diabetes: ${hovered.diabetes.toStringAsFixed(1)}% '
                      '(${_tierLabels[item!.xClass]}) · '
                      'Obesity: ${hovered.obesity.toStringAsFixed(1)}% '
                      '(${_tierLabels[item.yClass]})',
            style: readoutStyle,
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final layout = _bivariateLayout(size, compact: false);
          return MouseRegion(
            onHover: (e) => _hovered.value = _hitTest(e.localPosition, layout),
            onExit: (_) => _hovered.value = null,
            child: CustomPaint(
              size: size,
              painter: _BivariateChoroplethPainter(
                layout: layout,
                palette: _palette,
                colorScheme: scheme,
                compact: false,
                devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
              ),
              foregroundPainter: _BivariateHoverPainter(
                hovered: _hovered,
                colorScheme: scheme,
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_geo_port (geoAlbersUsa, geoPath, '
          'GeoPathUi.toUiPath) and flutter_d3_scale_port (scaleQuantile) '
          'mapping adult Diabetes and Obesity rates to a rotated 3×3 '
          'bivariate matrix.',
    );
  }
}

/// The outline of the hovered district and of its legend cell, over the
/// base map.
class _BivariateHoverPainter({
  required final ValueNotifier<_ProjectedDistrict?> hovered,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hovered);

  @override
  void paint(Canvas canvas, Size size) {
    final item = hovered.value;
    if (item == null) return;
    final outline = Paint()
      ..color = colorScheme.onSurface
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2.0;
    canvas.drawPath(item.path, outline);

    final (:cx, :cy, :cell) = _legendGeometry(size, compact: false);
    final grid = cell * 3;
    canvas
      ..save()
      ..translate(cx, cy)
      ..rotate(-math.pi / 4)
      ..drawRect(
        Rect.fromLTWH(
          -grid * 0.5 + item.xClass * cell,
          -grid * 0.5 + (2 - item.yClass) * cell,
          cell,
          cell,
        ),
        Paint()
          ..color = colorScheme.onSurface
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _BivariateHoverPainter oldDelegate) =>
      hovered != oldDelegate.hovered || colorScheme != oldDelegate.colorScheme;
}

class _BivariateChoroplethPainter({
  required final _BivariateMapLayout layout,
  required final _BivariateScheme palette,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view: the thin border strokes are
  /// hairlines whose alpha keeps the ink of their logical width.
  final double devicePixelRatio = 1,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dark = colorScheme.brightness == Brightness.dark;
    final fillPaint = Paint()..style = PaintingStyle.fill;
    if (compact) {
      // One fill per matrix class and no district borders: they are
      // sub-pixel separators at thumbnail size.
      for (var i = 0; i < layout.classFills.length; ++i) {
        fillPaint.color = palette.colors[i];
        canvas.drawPath(layout.classFills[i], fillPaint);
      }
    } else {
      // A hairline (width 0, one device pixel) is the cheapest stroke on the
      // web renderer; the alpha scaled by width * devicePixelRatio keeps the
      // ink of the old 0.4 logical px stroke.
      final districtStroke = Paint()
        ..color = (dark ? const Color(0xFF0F172A) : Colors.white).withValues(
          alpha: (0.28 * 0.4 * devicePixelRatio).clamp(0.0, 1.0),
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0;
      for (final item in layout.districts) {
        fillPaint.color = palette.colors[item.yClass * 3 + item.xClass];
        canvas
          ..drawPath(item.path, fillPaint)
          ..drawPath(item.path, districtStroke);
      }
    }

    // The thumbnail state borders (0.55 px) and legend borders (0.4 px) are
    // hairlines too, with the same alpha rule.
    canvas.drawPath(
      layout.stateBorders,
      Paint()
        ..color = (dark ? const Color(0xFF0B1120) : Colors.white).withValues(
          alpha: compact ? (0.55 * devicePixelRatio).clamp(0.0, 1.0) : 1,
        )
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = compact ? 0 : 1.05,
    );

    _paintDiamondLegend(canvas, size);
  }

  void _paintDiamondLegend(Canvas canvas, Size size) {
    final (:cx, :cy, :cell) = _legendGeometry(size, compact: compact);
    final grid = cell * 3;

    canvas
      ..save()
      ..translate(cx, cy)
      ..rotate(-math.pi / 4);

    final origin = Offset(-grid * 0.5, -grid * 0.5);
    final swatchPaint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = colorScheme.surface.withValues(
        alpha: compact ? (0.7 * 0.4 * devicePixelRatio).clamp(0.0, 1.0) : 0.7,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 0 : 0.8;

    // Draw 3×3 matrix: x increases right (Diabetes), y increases up (Obesity).
    for (var y = 0; y < 3; ++y) {
      for (var x = 0; x < 3; ++x) {
        final rect = Rect.fromLTWH(
          origin.dx + x * cell,
          origin.dy + (2 - y) * cell,
          cell,
          cell,
        );
        swatchPaint.color = palette.colors[y * 3 + x];
        canvas
          ..drawRect(rect, swatchPaint)
          ..drawRect(rect, borderPaint);
      }
    }

    if (!compact) {
      final axisPaint = Paint()
        ..color = colorScheme.onSurface
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round;

      final bottomLeft = Offset(origin.dx, origin.dy + grid);
      final bottomRight = Offset(origin.dx + grid + 5, origin.dy + grid);
      final topLeft = Offset(origin.dx, origin.dy - 5);

      canvas
        ..drawLine(bottomLeft, bottomRight, axisPaint)
        ..drawLine(bottomLeft, topLeft, axisPaint);

      // Arrowheads.
      final arrowHead = Paint()
        ..color = colorScheme.onSurface
        ..style = PaintingStyle.fill;
      final rightArrow = Path()
        ..moveTo(bottomRight.dx + 4, bottomRight.dy)
        ..lineTo(bottomRight.dx - 3, bottomRight.dy - 3.2)
        ..lineTo(bottomRight.dx - 3, bottomRight.dy + 3.2)
        ..close();
      final upArrow = Path()
        ..moveTo(topLeft.dx, topLeft.dy - 4)
        ..lineTo(topLeft.dx - 3.2, topLeft.dy + 3)
        ..lineTo(topLeft.dx + 3.2, topLeft.dy + 3)
        ..close();
      canvas
        ..drawPath(rightArrow, arrowHead)
        ..drawPath(upArrow, arrowHead);

      // Axis labels aligned to the diamond edges.
      final xLabel = TextPainter(
        text: TextSpan(
          text: 'Diabetes →',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      xLabel.paint(
        canvas,
        Offset(origin.dx + (grid - xLabel.width) * 0.5, origin.dy + grid + 5),
      );

      canvas
        ..save()
        ..translate(origin.dx - 16, origin.dy + grid * 0.5)
        ..rotate(-math.pi / 2);
      final yLabel = TextPainter(
        text: TextSpan(
          text: 'Obesity →',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      yLabel.paint(canvas, Offset(-yLabel.width * 0.5, -yLabel.height * 0.5));
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BivariateChoroplethPainter oldDelegate) =>
      layout != oldDelegate.layout ||
      palette != oldDelegate.palette ||
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
