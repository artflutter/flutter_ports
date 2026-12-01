// Original code, not ported from d3-drag: resolve exact pinned dependencies.
import { registerHooks } from 'node:module';
registerHooks({resolve(specifier, context, next) {
  if (specifier === 'd3-dispatch' || specifier === 'd3-selection') {
    return next(new URL(`../../../../third_party/${specifier}/src/index.js`, import.meta.url).href, context);
  }
  return next(specifier, context);
}});
