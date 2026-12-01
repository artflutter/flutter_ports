// Ported from d3-ease v3.0.1 src/index.js (BSD-3-Clause, Mike Bostock).

/// Port of `src/index.js` of d3-ease 3.0.1: the 31 exported names.
///
/// `index.js` renames each easing of the modules, for example
/// `quadInOut as easeQuad`. Each name here is a constant that holds the
/// module easing (D3 ADR 0008 §6), so an alias is identical to its target:
/// `identical(easeQuad, easeQuadInOut)` is true, as `strictEqual` upstream.
/// A plain easing is an [EaseFunction]; a parameterized easing keeps its
/// class, so `easePolyIn.exponent(4)` is an [EasePolyIn].
library;

import 'package:flutter_d3_ease_port/d3_ease.dart';

/// index.js:2 `linear as easeLinear`: the identity.
const EaseFunction easeLinear = linear;

/// index.js:6 `quadInOut as easeQuad`: an alias of [easeQuadInOut].
const EaseFunction easeQuad = quadInOut;

/// index.js:7 `quadIn as easeQuadIn`: `t²`.
const EaseFunction easeQuadIn = quadIn;

/// index.js:8 `quadOut as easeQuadOut`: the reverse of [easeQuadIn].
const EaseFunction easeQuadOut = quadOut;

/// index.js:9 `quadInOut as easeQuadInOut`: the symmetric quadratic easing.
const EaseFunction easeQuadInOut = quadInOut;

/// index.js:13 `cubicInOut as easeCubic`: an alias of [easeCubicInOut].
const EaseFunction easeCubic = cubicInOut;

/// index.js:14 `cubicIn as easeCubicIn`: `t³`.
const EaseFunction easeCubicIn = cubicIn;

/// index.js:15 `cubicOut as easeCubicOut`: the reverse of [easeCubicIn].
const EaseFunction easeCubicOut = cubicOut;

/// index.js:16 `cubicInOut as easeCubicInOut`: the symmetric cubic easing.
const EaseFunction easeCubicInOut = cubicInOut;

/// index.js:20 `polyInOut as easePoly`: an alias of [easePolyInOut].
const EasePolyInOut easePoly = polyInOut;

/// index.js:21 `polyIn as easePolyIn`: `t^e`, with `e = 3` until
/// [EasePolyIn.exponent] gives another exponent.
const EasePolyIn easePolyIn = polyIn;

/// index.js:22 `polyOut as easePolyOut`: the reverse of [easePolyIn].
const EasePolyOut easePolyOut = polyOut;

/// index.js:23 `polyInOut as easePolyInOut`: the symmetric polynomial
/// easing.
const EasePolyInOut easePolyInOut = polyInOut;

/// index.js:27 `sinInOut as easeSin`: an alias of [easeSinInOut].
const EaseFunction easeSin = sinInOut;

/// index.js:28 `sinIn as easeSinIn`: the sinusoidal easing in.
const EaseFunction easeSinIn = sinIn;

/// index.js:29 `sinOut as easeSinOut`: the reverse of [easeSinIn].
const EaseFunction easeSinOut = sinOut;

/// index.js:30 `sinInOut as easeSinInOut`: the symmetric sinusoidal easing.
const EaseFunction easeSinInOut = sinInOut;

/// index.js:34 `expInOut as easeExp`: an alias of [easeExpInOut].
const EaseFunction easeExp = expInOut;

/// index.js:35 `expIn as easeExpIn`: the exponential easing in.
const EaseFunction easeExpIn = expIn;

/// index.js:36 `expOut as easeExpOut`: the reverse of [easeExpIn].
const EaseFunction easeExpOut = expOut;

/// index.js:37 `expInOut as easeExpInOut`: the symmetric exponential easing.
const EaseFunction easeExpInOut = expInOut;

/// index.js:41 `circleInOut as easeCircle`: an alias of [easeCircleInOut].
const EaseFunction easeCircle = circleInOut;

/// index.js:42 `circleIn as easeCircleIn`: the circular easing in.
const EaseFunction easeCircleIn = circleIn;

/// index.js:43 `circleOut as easeCircleOut`: the reverse of [easeCircleIn].
const EaseFunction easeCircleOut = circleOut;

/// index.js:44 `circleInOut as easeCircleInOut`: the symmetric circular
/// easing.
const EaseFunction easeCircleInOut = circleInOut;

/// index.js:48 `bounceOut as easeBounce`: an alias of [easeBounceOut].
const EaseFunction easeBounce = bounceOut;

/// index.js:49 `bounceIn as easeBounceIn`: the reverse of [easeBounceOut].
const EaseFunction easeBounceIn = bounceIn;

/// index.js:50 `bounceOut as easeBounceOut`: a bouncing ball.
const EaseFunction easeBounceOut = bounceOut;

/// index.js:51 `bounceInOut as easeBounceInOut`: the symmetric bounce.
const EaseFunction easeBounceInOut = bounceInOut;

/// index.js:55 `backInOut as easeBack`: an alias of [easeBackInOut].
const EaseBackInOut easeBack = backInOut;

/// index.js:56 `backIn as easeBackIn`: the anticipatory easing in, with the
/// overshoot 1.70158 until [EaseBackIn.overshoot] gives another one.
const EaseBackIn easeBackIn = backIn;

/// index.js:57 `backOut as easeBackOut`: the reverse of [easeBackIn].
const EaseBackOut easeBackOut = backOut;

/// index.js:58 `backInOut as easeBackInOut`: the symmetric anticipatory
/// easing.
const EaseBackInOut easeBackInOut = backInOut;

/// index.js:62 `elasticOut as easeElastic`: an alias of [easeElasticOut].
const EaseElasticOut easeElastic = elasticOut;

/// index.js:63 `elasticIn as easeElasticIn`: the elastic easing in, with
/// the amplitude 1 and the period 0.3 until [EaseElasticIn.amplitude] and
/// [EaseElasticIn.period] give others.
const EaseElasticIn easeElasticIn = elasticIn;

/// index.js:64 `elasticOut as easeElasticOut`: the reverse of
/// [easeElasticIn].
const EaseElasticOut easeElasticOut = elasticOut;

/// index.js:65 `elasticInOut as easeElasticInOut`: the symmetric elastic
/// easing.
const EaseElasticInOut easeElasticInOut = elasticInOut;
