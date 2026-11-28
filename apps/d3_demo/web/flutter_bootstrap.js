{{flutter_js}}
{{flutter_build_config}}

// Select WebAssembly or JavaScript via ?build=wasm / ?build=js (matching the
// landing page in tool/pages/d3.html), with Gecko and WebKit Wasm enabled.
const build = new URLSearchParams(location.search).get('build');
const config = {preferWebParagraph: true};
if (build === 'js' || (build !== 'wasm' && typeof window.TextCluster !== 'undefined')) {
  config.renderer = 'canvaskit';
}
// ?renderer=wimp selects Impeller, the experimental renderer of Flutter web
// (wimp.wasm), in place of Skia (skwasm) for a WebAssembly build. The loader of
// Flutter 3.50 has Impeller only in a Chromium browser, with image codecs and
// break iterators. Another browser keeps Skia. window.flutterWebRenderer tells
// the app which renderer it got. On a Pixel 8a, Impeller renders most pages
// in half the time of Skia.
if (new URLSearchParams(location.search).get('renderer') === 'wimp' &&
    config.renderer !== 'canvaskit' &&
    typeof ImageDecoder !== 'undefined' &&
    typeof Intl.v8BreakIterator !== 'undefined' &&
    typeof Intl.Segmenter !== 'undefined') {
  config.enableWimp = true;
  window.flutterWebRenderer = 'wimp';
}
config.wasmAllowList = {gecko: true, webkit: true};

_flutter.loader.load({config});
