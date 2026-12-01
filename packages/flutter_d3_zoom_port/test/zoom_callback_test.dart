// Ported from d3-zoom v3.0.0 test/zoom-callback-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_zoom_port/d3_zoom.dart';
import 'package:test/test.dart';

// DIVERGES(d3-zoom): harness-zoom-dom-free, typed callbacks replace DOM datum.
void main() {
  test("zoom.on('zoom') callback", () {
    final z = zoom();
    ZoomEvent? received;
    z
      ..on('zoom', (event) => received = event)
      ..transform(zoomIdentity);
    expect(
      received,
      ZoomEvent(ZoomEventType.zoom, transform: zoomIdentity, target: z),
    );
    received = null;
    z
      ..on('zoom')
      ..transform(zoomIdentity);
    expect(received, isNull);
  });

  test("zoom.on('start') callback", () {
    final z = zoom();
    ZoomEvent? received;
    z
      ..on('start', (event) => received = event)
      ..transform(zoomIdentity);
    expect(
      received,
      ZoomEvent(ZoomEventType.start, transform: zoomIdentity, target: z),
    );
    received = null;
    z
      ..on('start')
      ..transform(zoomIdentity);
    expect(received, isNull);
  });

  test("zoom.on('end') callback", () {
    final z = zoom();
    ZoomEvent? received;
    z
      ..on('end', (event) => received = event)
      ..transform(zoomIdentity);
    expect(
      received,
      ZoomEvent(ZoomEventType.end, transform: zoomIdentity, target: z),
    );
    received = null;
    z
      ..on('end')
      ..transform(zoomIdentity);
    expect(received, isNull);
  });

  test("zoom.on('start zoom end') callback order", () {
    final z = zoom();
    final order = <String>[];
    z
      ..on('start zoom end', (event) => order.add(event.type.name))
      ..transform(zoomIdentity);
    expect(order, ['start', 'zoom', 'end']);
    order.clear();
    z
      ..on('start zoom end')
      ..transform(zoomIdentity);
    expect(order, isEmpty);
  });
}
