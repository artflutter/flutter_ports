// Original code, not ported from D3: US state choropleth (@d3/us-state-choropleth/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_geo_port/flutter_d3_geo_port.dart' as d3g;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart'
    as d3c;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart' as d3s;
import 'package:material_ui/material_ui.dart';

final class const _UsStateMetric({
  required final String code,
  required final String name,
  required final double unemployment,
  required final double medianIncome,
  required final double renewableShare,
  required final d3g.GeoPolygon geometry,
});

/// 50 US states (clockwise spherical winding for `d3-geo`) with state-level
/// unemployment (%), median household income ($k), and renewable energy
/// generation share (%).
const List<_UsStateMetric> _usStateData = <_UsStateMetric>[
  _UsStateMetric(
    code: 'WA',
    name: 'Washington',
    unemployment: 4.5,
    medianIncome: 91.3,
    renewableShare: 74.2,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-124.7, 48.4),
        (-122.7, 49.0),
        (-117.0, 49.0),
        (-117.0, 46.0),
        (-124.0, 46.2),
        (-124.7, 48.4),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'OR',
    name: 'Oregon',
    unemployment: 4.2,
    medianIncome: 76.6,
    renewableShare: 68.5,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-124.0, 46.2),
        (-117.0, 46.0),
        (-117.0, 42.0),
        (-124.5, 42.0),
        (-124.0, 46.2),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'CA',
    name: 'California',
    unemployment: 5.4,
    medianIncome: 91.9,
    renewableShare: 54.1,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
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
    ]),
  ),
  _UsStateMetric(
    code: 'ID',
    name: 'Idaho',
    unemployment: 3.3,
    medianIncome: 72.8,
    renewableShare: 76.4,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-117.0, 49.0),
        (-116.0, 49.0),
        (-114.5, 45.5),
        (-111.0, 44.5),
        (-111.0, 42.0),
        (-117.0, 42.0),
        (-117.0, 49.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'NV',
    name: 'Nevada',
    unemployment: 5.5,
    medianIncome: 72.4,
    renewableShare: 39.2,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-120.0, 42.0),
        (-114.0, 42.0),
        (-114.0, 37.0),
        (-114.6, 35.0),
        (-120.0, 39.0),
        (-120.0, 42.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'MT',
    name: 'Montana',
    unemployment: 3.2,
    medianIncome: 67.6,
    renewableShare: 52.8,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-116.0, 49.0),
        (-104.0, 49.0),
        (-104.0, 45.0),
        (-111.0, 45.0),
        (-111.0, 44.5),
        (-114.5, 45.5),
        (-116.0, 49.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'WY',
    name: 'Wyoming',
    unemployment: 3.1,
    medianIncome: 70,
    renewableShare: 24.5,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-111.0, 45.0),
        (-104.0, 45.0),
        (-104.0, 41.0),
        (-111.0, 41.0),
        (-111.0, 45.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'UT',
    name: 'Utah',
    unemployment: 2.9,
    medianIncome: 89.2,
    renewableShare: 18.4,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-114.0, 42.0),
        (-111.0, 42.0),
        (-111.0, 41.0),
        (-109.0, 41.0),
        (-109.0, 37.0),
        (-114.0, 37.0),
        (-114.0, 42.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'AZ',
    name: 'Arizona',
    unemployment: 4.1,
    medianIncome: 74.6,
    renewableShare: 17.8,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-114.0, 37.0),
        (-109.0, 37.0),
        (-109.0, 31.3),
        (-111.1, 31.3),
        (-114.7, 32.7),
        (-114.6, 35.0),
        (-114.0, 37.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'CO',
    name: 'Colorado',
    unemployment: 3.6,
    medianIncome: 89.3,
    renewableShare: 38.6,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-109.0, 41.0),
        (-102.0, 41.0),
        (-102.0, 37.0),
        (-109.0, 37.0),
        (-109.0, 41.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'NM',
    name: 'New Mexico',
    unemployment: 4.4,
    medianIncome: 59.7,
    renewableShare: 44.2,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-109.0, 37.0),
        (-103.0, 37.0),
        (-103.0, 32.0),
        (-106.5, 32.0),
        (-106.5, 31.8),
        (-109.0, 31.3),
        (-109.0, 37.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'ND',
    name: 'North Dakota',
    unemployment: 2.1,
    medianIncome: 71.9,
    renewableShare: 41.5,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-104.0, 49.0),
        (-96.6, 49.0),
        (-96.6, 45.9),
        (-104.0, 45.9),
        (-104.0, 49.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'SD',
    name: 'South Dakota',
    unemployment: 2,
    medianIncome: 69.5,
    renewableShare: 83.2,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-104.0, 45.9),
        (-96.6, 45.9),
        (-96.4, 43.0),
        (-104.0, 43.0),
        (-104.0, 45.9),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'NE',
    name: 'Nebraska',
    unemployment: 2.5,
    medianIncome: 71.7,
    renewableShare: 33.4,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-104.0, 43.0),
        (-96.4, 43.0),
        (-95.3, 40.0),
        (-102.0, 40.0),
        (-102.0, 41.0),
        (-104.0, 41.0),
        (-104.0, 43.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'KS',
    name: 'Kansas',
    unemployment: 2.8,
    medianIncome: 69.7,
    renewableShare: 48.1,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-102.0, 40.0),
        (-95.3, 40.0),
        (-94.6, 37.0),
        (-102.0, 37.0),
        (-102.0, 40.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'OK',
    name: 'Oklahoma',
    unemployment: 3.4,
    medianIncome: 61.4,
    renewableShare: 45.3,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-103.0, 37.0),
        (-94.6, 37.0),
        (-94.4, 33.6),
        (-100.0, 34.5),
        (-100.0, 36.5),
        (-103.0, 36.5),
        (-103.0, 37.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'TX',
    name: 'Texas',
    unemployment: 4,
    medianIncome: 73,
    renewableShare: 31.2,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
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
    ]),
  ),
  _UsStateMetric(
    code: 'MN',
    name: 'Minnesota',
    unemployment: 2.9,
    medianIncome: 84.3,
    renewableShare: 32.6,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-96.6, 49.0),
        (-95.1, 49.0),
        (-89.5, 48.0),
        (-92.1, 46.8),
        (-91.2, 43.5),
        (-96.5, 43.5),
        (-96.6, 49.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'IA',
    name: 'Iowa',
    unemployment: 2.9,
    medianIncome: 70.6,
    renewableShare: 64.8,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-96.5, 43.5),
        (-91.2, 43.5),
        (-90.4, 42.0),
        (-91.4, 40.6),
        (-95.8, 40.6),
        (-96.4, 43.0),
        (-96.5, 43.5),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'MO',
    name: 'Missouri',
    unemployment: 3.4,
    medianIncome: 65.9,
    renewableShare: 12.1,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-95.8, 40.6),
        (-91.4, 40.6),
        (-90.1, 38.6),
        (-89.2, 36.5),
        (-94.6, 36.5),
        (-95.3, 40.0),
        (-95.8, 40.6),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'AR',
    name: 'Arkansas',
    unemployment: 3.5,
    medianIncome: 56.3,
    renewableShare: 11.4,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-94.6, 36.5),
        (-89.8, 36.5),
        (-91.0, 33.0),
        (-94.4, 33.0),
        (-94.6, 36.5),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'LA',
    name: 'Louisiana',
    unemployment: 4.3,
    medianIncome: 57.9,
    renewableShare: 4.8,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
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
    ]),
  ),
  _UsStateMetric(
    code: 'WI',
    name: 'Wisconsin',
    unemployment: 3,
    medianIncome: 72.5,
    renewableShare: 11.8,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-92.1, 46.8),
        (-87.5, 45.8),
        (-87.5, 42.5),
        (-90.4, 42.5),
        (-91.2, 43.5),
        (-92.1, 46.8),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'IL',
    name: 'Illinois',
    unemployment: 4.8,
    medianIncome: 78.4,
    renewableShare: 15.2,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-90.4, 42.5),
        (-87.5, 42.5),
        (-87.5, 38.0),
        (-89.2, 37.0),
        (-90.1, 38.6),
        (-91.4, 40.6),
        (-90.4, 42.5),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'MI',
    name: 'Michigan',
    unemployment: 4.4,
    medianIncome: 68.5,
    renewableShare: 13.7,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-87.5, 46.4),
        (-84.7, 46.5),
        (-83.5, 45.8),
        (-82.4, 43.0),
        (-83.1, 41.7),
        (-86.8, 41.7),
        (-86.4, 44.8),
        (-87.5, 46.4),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'IN',
    name: 'Indiana',
    unemployment: 3.7,
    medianIncome: 67.2,
    renewableShare: 13.4,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-87.5, 41.7),
        (-84.8, 41.7),
        (-84.8, 38.7),
        (-87.5, 38.0),
        (-87.5, 41.7),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'OH',
    name: 'Ohio',
    unemployment: 4.1,
    medianIncome: 66.9,
    renewableShare: 5.9,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-84.8, 41.7),
        (-80.5, 42.0),
        (-80.5, 39.7),
        (-82.6, 38.4),
        (-84.8, 38.7),
        (-84.8, 41.7),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'KY',
    name: 'Kentucky',
    unemployment: 4.6,
    medianIncome: 60.2,
    renewableShare: 8.1,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-89.2, 37.0),
        (-87.5, 38.0),
        (-84.8, 38.7),
        (-82.6, 38.4),
        (-81.9, 37.2),
        (-83.5, 36.6),
        (-89.2, 36.6),
        (-89.2, 37.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'TN',
    name: 'Tennessee',
    unemployment: 3.3,
    medianIncome: 65.3,
    renewableShare: 13.6,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-89.8, 36.6),
        (-81.7, 36.6),
        (-83.5, 35.0),
        (-90.1, 35.0),
        (-89.8, 36.6),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'MS',
    name: 'Mississippi',
    unemployment: 3.9,
    medianIncome: 52.9,
    renewableShare: 3.9,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-90.1, 35.0),
        (-88.2, 35.0),
        (-88.4, 30.2),
        (-89.4, 30.2),
        (-91.0, 31.0),
        (-91.0, 33.0),
        (-90.1, 35.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'AL',
    name: 'Alabama',
    unemployment: 3.1,
    medianIncome: 59.7,
    renewableShare: 9.2,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-88.2, 35.0),
        (-85.6, 35.0),
        (-85.0, 31.0),
        (-87.5, 30.3),
        (-88.4, 30.2),
        (-88.2, 35.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'GA',
    name: 'Georgia',
    unemployment: 3.5,
    medianIncome: 72.8,
    renewableShare: 12.7,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-85.6, 35.0),
        (-83.1, 35.0),
        (-81.2, 32.0),
        (-81.4, 30.7),
        (-85.0, 31.0),
        (-85.6, 35.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'FL',
    name: 'Florida',
    unemployment: 3.3,
    medianIncome: 69.3,
    renewableShare: 9.8,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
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
    ]),
  ),
  _UsStateMetric(
    code: 'SC',
    name: 'South Carolina',
    unemployment: 3.6,
    medianIncome: 64.1,
    renewableShare: 6.4,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-83.1, 35.0),
        (-80.8, 35.0),
        (-78.6, 33.9),
        (-79.9, 32.8),
        (-81.2, 32.0),
        (-83.1, 35.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'NC',
    name: 'North Carolina',
    unemployment: 3.7,
    medianIncome: 67.5,
    renewableShare: 15.8,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-83.5, 35.0),
        (-81.7, 36.6),
        (-75.9, 36.6),
        (-75.5, 35.2),
        (-77.9, 33.9),
        (-78.6, 33.9),
        (-80.8, 35.0),
        (-83.5, 35.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'WV',
    name: 'West Virginia',
    unemployment: 4.3,
    medianIncome: 55.2,
    renewableShare: 6.9,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-82.6, 38.4),
        (-80.5, 40.6),
        (-80.5, 39.7),
        (-79.5, 39.7),
        (-78.5, 39.5),
        (-80.1, 37.5),
        (-81.9, 37.2),
        (-82.6, 38.4),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'VA',
    name: 'Virginia',
    unemployment: 2.9,
    medianIncome: 87.2,
    renewableShare: 13.2,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-83.5, 36.6),
        (-81.9, 37.2),
        (-80.1, 37.5),
        (-78.5, 39.5),
        (-77.2, 39.0),
        (-76.3, 38.0),
        (-75.9, 36.6),
        (-83.5, 36.6),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'MD',
    name: 'Maryland',
    unemployment: 2.8,
    medianIncome: 98.5,
    renewableShare: 14.1,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-79.5, 39.7),
        (-75.8, 39.7),
        (-75.7, 38.5),
        (-75.2, 38.0),
        (-76.3, 38.0),
        (-77.2, 39.0),
        (-78.5, 39.5),
        (-79.5, 39.7),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'DE',
    name: 'Delaware',
    unemployment: 4.1,
    medianIncome: 82.2,
    renewableShare: 7.4,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-75.8, 39.7),
        (-75.5, 39.7),
        (-75.0, 38.5),
        (-75.7, 38.5),
        (-75.8, 39.7),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'PA',
    name: 'Pennsylvania',
    unemployment: 3.6,
    medianIncome: 73.2,
    renewableShare: 5.5,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-80.5, 42.0),
        (-75.1, 42.0),
        (-74.9, 41.3),
        (-75.1, 40.7),
        (-75.5, 39.7),
        (-80.5, 39.7),
        (-80.5, 42.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'NJ',
    name: 'New Jersey',
    unemployment: 4.7,
    medianIncome: 97.1,
    renewableShare: 9.6,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-74.9, 41.3),
        (-74.2, 40.6),
        (-74.0, 40.0),
        (-74.9, 38.9),
        (-75.5, 39.7),
        (-75.1, 40.7),
        (-74.9, 41.3),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'NY',
    name: 'New York',
    unemployment: 4.4,
    medianIncome: 81.4,
    renewableShare: 30.8,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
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
    ]),
  ),
  _UsStateMetric(
    code: 'CT',
    name: 'Connecticut',
    unemployment: 4.2,
    medianIncome: 90.2,
    renewableShare: 5.1,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-73.5, 42.0),
        (-71.8, 42.0),
        (-71.8, 41.3),
        (-73.6, 41.0),
        (-73.5, 42.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'RI',
    name: 'Rhode Island',
    unemployment: 4.1,
    medianIncome: 81.9,
    renewableShare: 11.9,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-71.8, 42.0),
        (-71.1, 41.7),
        (-71.1, 41.3),
        (-71.8, 41.3),
        (-71.8, 42.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'MA',
    name: 'Massachusetts',
    unemployment: 3.4,
    medianIncome: 96.5,
    renewableShare: 26.4,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-73.3, 42.7),
        (-70.9, 42.7),
        (-70.0, 41.8),
        (-71.1, 41.7),
        (-71.8, 42.0),
        (-73.5, 42.0),
        (-73.3, 42.7),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'VT',
    name: 'Vermont',
    unemployment: 2.2,
    medianIncome: 74,
    renewableShare: 98.5,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-73.4, 45.0),
        (-71.6, 45.0),
        (-72.5, 42.7),
        (-73.3, 42.7),
        (-73.4, 45.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'NH',
    name: 'New Hampshire',
    unemployment: 2.6,
    medianIncome: 90.8,
    renewableShare: 19.3,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-71.6, 45.0),
        (-71.1, 45.2),
        (-70.7, 43.1),
        (-70.9, 42.7),
        (-72.5, 42.7),
        (-71.6, 45.0),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'ME',
    name: 'Maine',
    unemployment: 3.1,
    medianIncome: 69.5,
    renewableShare: 71.6,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-71.1, 45.2),
        (-69.2, 47.4),
        (-67.8, 47.0),
        (-67.0, 44.8),
        (-69.5, 43.8),
        (-70.7, 43.1),
        (-71.1, 45.2),
      ],
    ]),
  ),
  _UsStateMetric(
    code: 'AK',
    name: 'Alaska',
    unemployment: 4.6,
    medianIncome: 86.4,
    renewableShare: 29.1,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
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
    ]),
  ),
  _UsStateMetric(
    code: 'HI',
    name: 'Hawaii',
    unemployment: 3,
    medianIncome: 95.3,
    renewableShare: 36.4,
    geometry: d3g.GeoPolygon(<List<d3g.GeoPosition>>[
      <d3g.GeoPosition>[
        (-158.3, 21.6),
        (-155.8, 20.6),
        (-154.8, 19.5),
        (-155.7, 18.9),
        (-158.2, 21.2),
        (-158.3, 21.6),
      ],
    ]),
  ),
];

final d3g.GeoGeometryCollection _usCollection = d3g.GeoGeometryCollection(
  <d3g.GeoGeometry>[for (final s in _usStateData) s.geometry],
);

enum _StateMetricKind(
  final String label,
  final String legendTitle,
  final double minDomain,
  final double maxDomain,
) {
  unemployment('Unemployment Rate', 'Unemployment rate (%)', 1.8, 5.8),
  medianIncome('Median Income', r'Median household income ($k)', 50, 100),
  renewableShare('Renewable Share', 'Renewable electricity (%)', 0, 100),
}

extension on _StateMetricKind {
  double valueOf(_UsStateMetric state) => switch (this) {
    _StateMetricKind.unemployment => state.unemployment,
    _StateMetricKind.medianIncome => state.medianIncome,
    _StateMetricKind.renewableShare => state.renewableShare,
  };

  String formatValue(double value) => switch (this) {
    _StateMetricKind.unemployment => '${value.toStringAsFixed(1)}%',
    _StateMetricKind.medianIncome => '\$${value.toStringAsFixed(1)}k',
    _StateMetricKind.renewableShare => '${value.toStringAsFixed(1)}%',
  };

  Color Function(double t) get interpolator => switch (this) {
    _StateMetricKind.unemployment =>
      d3c.interpolateBlues.toUiColorInterpolator(),
    _StateMetricKind.medianIncome =>
      d3c.interpolateGreens.toUiColorInterpolator(),
    _StateMetricKind.renewableShare =>
      d3c.interpolateYlGnBu.toUiColorInterpolator(),
  };
}

final class _ProjectedStateItem({
  required final _UsStateMetric state,
  required final Path path,
  required final Rect bounds,
  required final Offset centroid,
});

final class _StateMapLayout({
  required final List<_ProjectedStateItem> items,
  required final Size size,
});

_StateMapLayout _buildStateMapLayout(Size size, {required bool compact}) {
  final padH = compact ? 6.0 : 18.0;
  final padTop = compact ? 6.0 : 48.0;
  final padBottom = compact ? 6.0 : 16.0;
  final w = math.max<double>(20, size.width - padH * 2);
  final h = math.max<double>(20, size.height - padTop - padBottom);
  final proj = d3g.geoAlbersUsa()
    ..fitExtent(((padH, padTop), (padH + w, padTop + h)), _usCollection);
  final geoPath = d3g.geoPath(proj);

  final items = <_ProjectedStateItem>[];
  for (final s in _usStateData) {
    final p = geoPath.toUiPath(s.geometry);
    final ((x0, y0), (x1, y1)) = geoPath.bounds(s.geometry);
    final (cx, cy) = geoPath.centroid(s.geometry);
    final rect = x0.isFinite && y0.isFinite && x1.isFinite && y1.isFinite
        ? Rect.fromLTRB(x0, y0, x1, y1)
        : p.getBounds();
    final centroid = cx.isFinite && cy.isFinite ? Offset(cx, cy) : rect.center;
    items.add(
      _ProjectedStateItem(state: s, path: p, bounds: rect, centroid: centroid),
    );
  }
  return _StateMapLayout(items: items, size: size);
}

Size? _compactLayoutSize;
_StateMapLayout? _compactLayout;

/// The thumbnail layout, computed once for each size.
_StateMapLayout _compactLayoutFor(Size size) {
  final cached = _compactLayout;
  if (cached != null && _compactLayoutSize == size) return cached;
  _compactLayoutSize = size;
  return _compactLayout = _buildStateMapLayout(size, compact: true);
}

/// Live miniature thumbnail for the US state choropleth gallery card.
class const StateChoroplethThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [StateChoroplethThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final layout = _compactLayoutFor(size);
        return CustomPaint(
          size: size,
          painter: _StateChoroplethPainter(
            layout: layout,
            metric: _StateMetricKind.unemployment,
            quantized: false,
            hoveredCode: null,
            colorScheme: scheme,
            compact: true,
          ),
        );
      },
    );
  }
}

/// Interactive US state choropleth (`@d3/us-state-choropleth/2`).
class const StateChoroplethPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [StateChoroplethPage].
  this;

  @override
  State<StateChoroplethPage> createState() => _StateChoroplethPageState();
}

class _StateChoroplethPageState() extends State<StateChoroplethPage> {
  _StateMetricKind _metric = _StateMetricKind.unemployment;
  bool _quantized = false;
  String? _hoveredCode;
  Size _cachedSize = Size.zero;
  _StateMapLayout? _cachedLayout;

  _StateMapLayout _layoutFor(Size size) {
    if (_cachedLayout != null && _cachedSize == size) {
      return _cachedLayout!;
    }
    _cachedSize = size;
    _cachedLayout = _buildStateMapLayout(size, compact: false);
    return _cachedLayout!;
  }

  _UsStateMetric? _hitTest(Offset pt, _StateMapLayout layout) {
    for (var i = layout.items.length - 1; i >= 0; --i) {
      if (layout.items[i].path.contains(pt)) {
        return layout.items[i].state;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hovered = _hoveredCode == null
        ? null
        : _usStateData.where((s) => s.code == _hoveredCode).firstOrNull;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Metric',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final m in _StateMetricKind.values)
            ChoiceChip(
              label: Text(m.label),
              selected: _metric == m,
              onSelected: (_) => setState(() => _metric = m),
            ),
          FilterChip(
            label: const Text('Quantized (7 steps)'),
            selected: _quantized,
            onSelected: (v) => setState(() => _quantized = v),
          ),
        ],
      ),
      readout: Text(
        hovered == null
            ? 'Hover any US state to inspect ${_metric.label.toLowerCase()} · '
                  '${_quantized ? 'scaleQuantize' : 'scaleSequential'}'
            : '${hovered.name} (${hovered.code}) · '
                  '${_metric.label}: '
                  '${_metric.formatValue(_metric.valueOf(hovered))}',
        style: theme.textTheme.bodySmall?.copyWith(
          fontFamily: 'monospace',
          color: scheme.onSurfaceVariant,
        ),
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final layout = _layoutFor(size);
          return MouseRegion(
            onHover: (e) {
              final hit = _hitTest(e.localPosition, layout);
              final code = hit?.code;
              if (code != _hoveredCode) {
                setState(() => _hoveredCode = code);
              }
            },
            onExit: (_) {
              if (_hoveredCode != null) {
                setState(() => _hoveredCode = null);
              }
            },
            child: CustomPaint(
              size: size,
              painter: _StateChoroplethPainter(
                layout: layout,
                metric: _metric,
                quantized: _quantized,
                hoveredCode: _hoveredCode,
                colorScheme: scheme,
                compact: false,
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_geo_port (geoAlbersUsa, geoPath, '
          'GeoPathUi.toUiPath), flutter_d3_scale_port (scaleSequential, '
          'scaleQuantizeOf), and flutter_d3_scale_chromatic_port.',
    );
  }
}

class _StateChoroplethPainter({
  required final _StateMapLayout layout,
  required final _StateMetricKind metric,
  required final bool quantized,
  required final String? hoveredCode,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dark = colorScheme.brightness == Brightness.dark;
    final interp = metric.interpolator;
    final seqScale = d3s.scaleSequential<Color>(interp)
      ..domain = <double>[metric.minDomain, metric.maxDomain]
      ..clamp = true;
    final quantScale = d3s.scaleQuantizeOf<Color>(
      domain: <double>[metric.minDomain, metric.maxDomain],
      range: <Color>[for (var i = 0; i < 7; ++i) interp((i + 0.5) / 7)],
    );

    Color colorFor(double v) => quantized ? quantScale(v) : seqScale(v);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = dark ? const Color(0xFF0F172A) : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1.15;

    _ProjectedStateItem? hoveredItem;
    for (final item in layout.items) {
      if (item.state.code == hoveredCode) hoveredItem = item;
      final value = metric.valueOf(item.state);
      final fill = colorFor(value);
      fillPaint.color = fill;
      canvas.drawPath(item.path, fillPaint);
      // The thumbnail drops the sub-pixel state borders.
      if (!compact) canvas.drawPath(item.path, borderPaint);

      if (!compact && item.bounds.width >= 26 && item.bounds.height >= 16) {
        final onFill = fill.computeLuminance() > 0.42
            ? const Color(0xFF0F172A)
            : Colors.white;
        final tp = TextPainter(
          text: TextSpan(
            text: item.state.code,
            style: TextStyle(
              color: onFill.withValues(alpha: 0.85),
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(
            item.centroid.dx - tp.width * 0.5,
            item.centroid.dy - tp.height * 0.5,
          ),
        );
      }
    }

    if (hoveredItem != null) {
      canvas.drawPath(
        hoveredItem.path,
        Paint()
          ..color = colorScheme.onSurface
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 2.2,
      );
      if (!compact) {
        _paintHoverBadge(canvas, size, hoveredItem);
      }
    }

    if (!compact) {
      _paintLegend(canvas, size, dark, interp, quantScale);
    }
  }

  void _paintHoverBadge(Canvas canvas, Size size, _ProjectedStateItem item) {
    final valText = metric.formatValue(metric.valueOf(item.state));
    final tp = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: '${item.state.name}  ',
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(
            text: valText,
            style: TextStyle(
              color: colorScheme.primary,
              fontSize: 11.5,
              fontFamily: 'monospace',
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final badgeW = tp.width + 18;
    final badgeH = tp.height + 10;
    final bx = (item.centroid.dx - badgeW * 0.5).clamp(
      12.0,
      math.max<double>(12, size.width - badgeW - 12),
    );
    final by = (item.bounds.top - badgeH - 8).clamp(
      52.0,
      math.max<double>(52, size.height - badgeH - 12),
    );
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(bx, by, badgeW, badgeH),
      const Radius.circular(8),
    );
    canvas
      ..drawRRect(
        rrect,
        Paint()..color = colorScheme.surface.withValues(alpha: 0.94),
      )
      ..drawRRect(
        rrect,
        Paint()
          ..color = colorScheme.outlineVariant
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    tp.paint(canvas, Offset(bx + 9, by + 5));
  }

  void _paintLegend(
    Canvas canvas,
    Size size,
    bool dark,
    Color Function(double t) interp,
    d3s.ScaleQuantize<Color> quantScale,
  ) {
    final legendW = math.min<double>(
      260,
      math.max<double>(150, size.width - 32),
    );
    final x0 = math.max<double>(16, size.width - legendW - 22);
    const y0 = 24.0;
    const barH = 10.0;

    TextPainter(
        text: TextSpan(
          text: metric.legendTitle,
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

    final rect = Rect.fromLTWH(x0, y0, legendW, barH);
    if (quantized) {
      final swatches = quantScale.range;
      final sw = legendW / swatches.length;
      final paint = Paint()..style = PaintingStyle.fill;
      for (var i = 0; i < swatches.length; ++i) {
        paint.color = swatches[i];
        canvas.drawRect(Rect.fromLTWH(x0 + i * sw, y0, sw + 0.5, barH), paint);
      }
    } else {
      final stops = <Color>[for (var i = 0; i <= 16; ++i) interp(i / 16)];
      canvas.drawRect(
        rect,
        Paint()..shader = LinearGradient(colors: stops).createShader(rect),
      );
    }

    canvas.drawRect(
      rect,
      Paint()
        ..color = (dark ? Colors.white : Colors.black).withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7,
    );

    final tickPaint = Paint()
      ..color = colorScheme.onSurface.withValues(alpha: 0.65)
      ..strokeWidth = 1;
    const tickCount = 5;
    for (var i = 0; i < tickCount; ++i) {
      final f = i / (tickCount - 1);
      final val = metric.minDomain + f * (metric.maxDomain - metric.minDomain);
      final tx = x0 + f * legendW;
      canvas.drawLine(
        Offset(tx, y0 + barH),
        Offset(tx, y0 + barH + 4),
        tickPaint,
      );
      final label = metric == _StateMetricKind.unemployment
          ? val.toStringAsFixed(1)
          : val.round().toString();
      final tp = TextPainter(
        text: TextSpan(
          text: label,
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

  @override
  bool shouldRepaint(covariant _StateChoroplethPainter oldDelegate) =>
      layout != oldDelegate.layout ||
      metric != oldDelegate.metric ||
      quantized != oldDelegate.quantized ||
      hoveredCode != oldDelegate.hoveredCode ||
      colorScheme != oldDelegate.colorScheme;
}
