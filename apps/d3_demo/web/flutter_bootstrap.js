{{flutter_js}}
{{flutter_build_config}}

// Select WebAssembly or JavaScript via ?build=wasm / ?build=js (matching the
// landing page in tool/pages/d3.html), with Gecko and WebKit Wasm enabled.
const params = new URLSearchParams(location.search);
const build = params.get('build');
const config = {preferWebParagraph: true};
// ?renderer=wimp: the experimental Impeller renderer of Flutter web (wimp.wasm).
// On a Pixel 8a it renders the Geo and Delaunay pages in half the time of
// skwasm, and the Quadtree page slower.
if (params.get('renderer') === 'wimp') {
  config.enableWimp = true;
}
if (build === 'js' || (build !== 'wasm' && typeof window.TextCluster !== 'undefined')) {
  config.renderer = 'canvaskit';
}
config.wasmAllowList = {gecko: true, webkit: true};

_flutter.loader.load({config});
