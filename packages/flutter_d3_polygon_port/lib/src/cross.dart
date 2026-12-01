// Ported from d3-polygon v3.0.1 src/cross.js (ISC, Mike Bostock).

import 'package:flutter_d3_polygon_port/d3_polygon.dart';

/// Cross product of AB and AC; positive for a Cartesian left turn.
double polygonCross(PolygonPoint a, PolygonPoint b, PolygonPoint c) =>
    (b.$1 - a.$1) * (c.$2 - a.$2) - (b.$2 - a.$2) * (c.$1 - a.$1);
