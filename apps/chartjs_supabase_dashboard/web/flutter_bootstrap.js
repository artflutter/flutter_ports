{{flutter_js}}
{{flutter_build_config}}

// Native text (flutter/flutter#172561). With preferWebParagraph, the browser lays
// out and draws the text, so a page shows the fonts of the system. The engine
// has this path only in the CanvasKit renderer, and only in a browser with the
// Enhanced TextMetrics API (window.TextCluster). Chrome has that API behind the
// flag chrome://flags/#enable-experimental-web-platform-features. A --wasm build
// ignores the setting on skwasm. Thus a browser with the API takes the
// JavaScript build with CanvasKit.
//
// The address can select the build: ?build=js gives the JavaScript build, and
// ?build=wasm skips the rule of the native text. The dashboard page of the site
// has a link for each build of each channel (tool/pages/dashboard.html). The
// loader keeps the JavaScript build for a browser that cannot run the
// WebAssembly build.
const build = new URLSearchParams(location.search).get('build');
const config = {preferWebParagraph: true};
if (build === 'js' || (build !== 'wasm' && typeof window.TextCluster !== 'undefined')) {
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

// WebAssembly in Firefox and Safari. By default, the loader takes the
// WebAssembly build only in a Chromium browser (defaultWasmSupport of
// flutter_js). The loader of Flutter 3.50 keeps the JavaScript build for a
// browser that cannot run the WebAssembly build: Firefox before 147, and a
// Safari without the necessary WebAssembly features (before 26.2).
config.wasmAllowList = {gecko: true, webkit: true};

// No serviceWorkerSettings. With them, the loader sees the worker of isolate.js
// and registers the worker of Flutter in the same scope. That worker unregisters
// itself and reloads the page, so that the page loses the COOP and COEP headers.
_flutter.loader.load({config});
