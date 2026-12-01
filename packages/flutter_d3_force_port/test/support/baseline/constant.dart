// Original code, not ported from d3-force: baseline twin of src/constant.js.

/// Port of `src/constant.js` of d3-force 3.0.0.
library;

// First port: adapt-force-typed-api, a typed accessor of three
// arguments in place of a JavaScript function of any arity.
/// Returns an accessor of `(datum, index, data)` that always returns [x].
///
/// The forces take it as the constant form of a node or link accessor, for
/// example `forceConstant<MyNode>(-30)` as a many-body strength.
double Function(T datum, int index, List<T> data) forceConstant<T>(double x) =>
    (_, _, _) => x;
