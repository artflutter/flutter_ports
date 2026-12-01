// Ported from d3-zoom v3.0.0 test/zoom-events-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_zoom_port/d3_zoom.dart';
import 'package:test/test.dart';

// DIVERGES(d3-zoom): harness-zoom-dom-free, DOM dispatch replaced by handlers.
void main() {
  test('zoom.filter receives (event, d) and filters', () {
    final z = zoom()..transform(zoomIdentity);
    expect(z.filter, defaultZoomFilter);

    const fakeEvent = ('fake', 'hello');
    Object? filteredEvent;
    ZoomEvent? zoomEvent;

    z
      ..on('zoom', (event) => zoomEvent = event)
      ..filter = (event) {
        filteredEvent = event;
        return false;
      }
      ..handleDoubleTap(const (0, 0), sourceEvent: fakeEvent);
    expect(filteredEvent, fakeEvent);
    expect(zoomEvent, isNull);

    z
      ..duration = 0
      ..filter = defaultZoomFilter
      ..handleDoubleTap(const (0, 0), sourceEvent: fakeEvent);
    expect(zoomEvent, isNotNull);
    expect(zoomEvent!.sourceEvent, fakeEvent);
    expect(zoomEvent!.transform, const ZoomTransform(2, 0, 0));
    z.interrupt();
  });

  test('zoom.extent receives (d)', () {
    final z = zoom()..transform(zoomIdentity);
    final origExtent = z.extentAccessor;
    var extentCalls = 0;

    z
      ..duration = 0
      ..extentAccessor = () {
        extentCalls++;
        return origExtent();
      }
      ..handleDoubleTap(const (0, 0), sourceEvent: 'fake');
    expect(extentCalls, greaterThanOrEqualTo(1));
    z.interrupt();
  });
}
