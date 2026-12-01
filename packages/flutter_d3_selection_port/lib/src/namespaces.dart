// Ported from d3-selection v3.0.0 src/namespaces.js (ISC, Mike Bostock).

/// The XHTML namespace URI.
///
/// Ported from `xhtml` in `d3-selection/src/namespaces.js:1`.
const String xhtml = 'http://www.w3.org/1999/xhtml';

/// Mutable map of registered XML namespace prefixes to namespace URIs.
///
/// Ported from `namespaces` in `d3-selection/src/namespaces.js:3-9`.
final Map<String, String> namespaces = <String, String>{
  'svg': 'http://www.w3.org/2000/svg',
  'xhtml': xhtml,
  'xlink': 'http://www.w3.org/1999/xlink',
  'xml': 'http://www.w3.org/XML/1998/namespace',
  'xmlns': 'http://www.w3.org/2000/xmlns/',
};
