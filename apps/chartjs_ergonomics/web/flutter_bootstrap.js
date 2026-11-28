{{flutter_js}}
{{flutter_build_config}}

// The address can select the build: ?build=js gives the JavaScript build with
// CanvasKit. With no parameter, the loader keeps its default choice. The root
// page of the site has a link for each build (tool/pages/index.html).
const config = {};
if (new URLSearchParams(location.search).get('build') === 'js') {
  config.renderer = 'canvaskit';
}

// ?renderer=wimp selects Impeller, the experimental renderer of Flutter web
// (wimp.wasm), in place of Skia (skwasm) for a WebAssembly build. The loader of
// Flutter 3.50 has Impeller only in a Chromium browser, with image codecs and
// break iterators. Another browser keeps Skia. window.flutterWebRenderer tells
// the app which renderer it got.
if (new URLSearchParams(location.search).get('renderer') === 'wimp' &&
    config.renderer !== 'canvaskit' &&
    typeof ImageDecoder !== 'undefined' &&
    typeof Intl.v8BreakIterator !== 'undefined' &&
    typeof Intl.Segmenter !== 'undefined') {
  config.enableWimp = true;
  window.flutterWebRenderer = 'wimp';
}

// The service worker settings are those of the default script of Flutter.
_flutter.loader.load({
  config,
  serviceWorkerSettings: {
    serviceWorkerVersion: {{flutter_service_worker_version}},
  },
});
