// Ported from d3-selection v3.0.0 test/namespace-test.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

void main() {
  test('namespace(name) returns name if there is no namespace prefix', () {
    expect(namespace('foo'), const D3LocalName('foo'));
    expect(namespace('foo:bar'), const D3LocalName('bar'));
  });

  test(
    'namespace(name) coerces name to a string',
    () {},
    skip: 'diverges: adapt-selection-native-scene',
  );

  test(
    'namespace(name) returns the expected values for built-in namespaces',
    () {
      expect(
        namespace('svg'),
        const D3QualifiedName(
          space: 'http://www.w3.org/2000/svg',
          local: 'svg',
        ),
      );
      expect(
        namespace('xhtml'),
        const D3QualifiedName(
          space: 'http://www.w3.org/1999/xhtml',
          local: 'xhtml',
        ),
      );
      expect(
        namespace('xlink'),
        const D3QualifiedName(
          space: 'http://www.w3.org/1999/xlink',
          local: 'xlink',
        ),
      );
      expect(
        namespace('xml'),
        const D3QualifiedName(
          space: 'http://www.w3.org/XML/1998/namespace',
          local: 'xml',
        ),
      );
      expect(
        namespace('svg:g'),
        const D3QualifiedName(space: 'http://www.w3.org/2000/svg', local: 'g'),
      );
      expect(
        namespace('xhtml:b'),
        const D3QualifiedName(
          space: 'http://www.w3.org/1999/xhtml',
          local: 'b',
        ),
      );
      expect(
        namespace('xlink:href'),
        const D3QualifiedName(
          space: 'http://www.w3.org/1999/xlink',
          local: 'href',
        ),
      );
      expect(
        namespace('xml:lang'),
        const D3QualifiedName(
          space: 'http://www.w3.org/XML/1998/namespace',
          local: 'lang',
        ),
      );
    },
  );

  test('namespace("xmlns:…") treats the whole name as the local name', () {
    expect(
      namespace('xmlns:xlink'),
      const D3QualifiedName(
        space: 'http://www.w3.org/2000/xmlns/',
        local: 'xmlns:xlink',
      ),
    );
  });

  test('namespace(name) observes modifications to namespaces', () {
    namespaces['d3js'] = 'https://d3js.org/2016/namespace';
    try {
      expect(
        namespace('d3js:pie'),
        const D3QualifiedName(
          space: 'https://d3js.org/2016/namespace',
          local: 'pie',
        ),
      );
    } finally {
      namespaces.remove('d3js');
    }
    expect(namespace('d3js:pie'), const D3LocalName('pie'));
  });
}
