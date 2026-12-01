// Original code, not ported from d3-fetch: generates reference_data.dart from
// pinned third_party/d3-fetch 3.0.1 in Node.js using an in-memory mock fetch.

import { writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, resolve } from 'node:path';

import blob from '../../../../third_party/d3-fetch/src/blob.js';
import buffer from '../../../../third_party/d3-fetch/src/buffer.js';
import json from '../../../../third_party/d3-fetch/src/json.js';
import text from '../../../../third_party/d3-fetch/src/text.js';
import { csvParse, dsvFormat, tsvParse } from '../../../../third_party/d3-dsv/src/index.js';

// Upstream src/dsv.js imports "d3-dsv" bare specifier; mirror its exact logic
// with pinned third_party/d3-dsv so the generator runs without node_modules.
function dsvParse(parse) {
  return function (input, init, row) {
    if (arguments.length === 2 && typeof init === 'function') (row = init), (init = undefined);
    return text(input, init).then((response) => parse(response, row));
  };
}
function dsv(delimiter, input, init, row) {
  if (arguments.length === 3 && typeof init === 'function') (row = init), (init = undefined);
  const format = dsvFormat(delimiter);
  return text(input, init).then((response) => format.parse(response, row));
}
const csv = dsvParse(csvParse);
const tsv = dsvParse(tsvParse);

const bomPrefix = new Uint8Array([0xef, 0xbb, 0xbf]);
function withBom(str) {
  const encoded = new TextEncoder().encode(str);
  const out = new Uint8Array(bomPrefix.length + encoded.length);
  out.set(bomPrefix, 0);
  out.set(encoded, bomPrefix.length);
  return out;
}

const fixtures = {
  'https://example.test/hello.txt': () =>
    new Response('Hello, 世界! 🌍\nLine 2', {
      status: 200,
      headers: { 'content-type': 'text/plain; charset=utf-8' },
    }),
  'https://example.test/bom.txt': () =>
    new Response(withBom('BOM stripped text'), { status: 200 }),
  'https://example.test/data.json': () =>
    new Response(JSON.stringify({ name: 'd3-fetch', version: 3, items: [1, 2, 3], ok: true }), {
      status: 200,
      headers: { 'content-type': 'application/json' },
    }),
  'https://example.test/bom.json': () =>
    new Response(withBom('{"bom":true,"count":42}'), { status: 200 }),
  'https://example.test/empty-204': () => new Response(null, { status: 204 }),
  'https://example.test/reset-205': () => new Response(null, { status: 205 }),
  'https://example.test/missing': () =>
    new Response('gone', { status: 404, statusText: 'Not Found' }),
  'https://example.test/error': () =>
    new Response('boom', { status: 500, statusText: 'Internal Server Error' }),
  'https://example.test/bin.dat': () =>
    new Response(new Uint8Array([0, 1, 2, 127, 128, 255]), {
      status: 200,
      headers: { 'content-type': 'application/octet-stream' },
    }),
  'https://example.test/cities.csv': () =>
    new Response('city,pop,region\nZurich,434008,EU\nTokyo,13960000,APAC\n"New York, NY",8336817,NA\n', {
      status: 200,
      headers: { 'content-type': 'text/csv' },
    }),
  'https://example.test/metrics.tsv': () =>
    new Response('id\tscore\nalpha\t98.5\nbeta\t84.0\ngamma\t91.25\n', {
      status: 200,
      headers: { 'content-type': 'text/tab-separated-values' },
    }),
  'https://example.test/pipes.dsv': () =>
    new Response('k|v\nx|10\ny|20\nz|30\n', {
      status: 200,
      headers: { 'content-type': 'text/plain' },
    }),
};

globalThis.fetch = async (input) => {
  const key = String(input);
  const make = fixtures[key];
  if (!make) return new Response('unknown', { status: 404, statusText: 'Not Found' });
  return make();
};

async function captureError(fn) {
  try {
    await fn();
    return null;
  } catch (err) {
    return err.message;
  }
}

const results = {
  nodeVersion: process.version,
  textHello: await text('https://example.test/hello.txt'),
  textBom: await text('https://example.test/bom.txt'),
  text204: await text('https://example.test/empty-204'),
  text205: await text('https://example.test/reset-205'),
  jsonData: await json('https://example.test/data.json'),
  jsonBom: await json('https://example.test/bom.json'),
  json204IsUndefined: (await json('https://example.test/empty-204')) === undefined,
  json205IsUndefined: (await json('https://example.test/reset-205')) === undefined,
  bufferBytes: Array.from(new Uint8Array(await buffer('https://example.test/bin.dat'))),
  buffer204Length: (await buffer('https://example.test/empty-204')).byteLength,
  blobInfo: await blob('https://example.test/bin.dat').then(async (b) => ({
    size: b.size,
    type: b.type,
    bytes: Array.from(new Uint8Array(await b.arrayBuffer())),
  })),
  csvRows: await csv('https://example.test/cities.csv').then((t) => ({
    columns: t.columns,
    rows: Array.from(t),
  })),
  csvFiltered: await csv('https://example.test/cities.csv', (d) =>
    Number(d.pop) > 1000000 ? { city: d.city, pop: Number(d.pop) } : null,
  ).then((t) => ({
    columns: t.columns,
    rows: Array.from(t),
  })),
  tsvRows: await tsv('https://example.test/metrics.tsv').then((t) => ({
    columns: t.columns,
    rows: Array.from(t),
  })),
  dsvPipeRows: await dsv('|', 'https://example.test/pipes.dsv').then((t) => ({
    columns: t.columns,
    rows: Array.from(t),
  })),
  err404Text: await captureError(() => text('https://example.test/missing')),
  err500Json: await captureError(() => json('https://example.test/error')),
  err404Buffer: await captureError(() => buffer('https://example.test/missing')),
  err500Blob: await captureError(() => blob('https://example.test/error')),
};

const outPath = resolve(dirname(fileURLToPath(import.meta.url)), '../../test/port/reference_data.dart');
const dart = `// Original code, not ported from d3-fetch: Node.js reference parity dataset.
// Generated by tool/reference/generate_reference.mjs on ${results.nodeVersion}.
// Generated JSON literals use double quotes.
// ignore_for_file: prefer_single_quotes

const String referenceNodeVersion = ${JSON.stringify(results.nodeVersion)};
const String referenceTextHello = ${JSON.stringify(results.textHello)};
const String referenceTextBom = ${JSON.stringify(results.textBom)};
const String referenceText204 = ${JSON.stringify(results.text204)};
const String referenceText205 = ${JSON.stringify(results.text205)};
const Map<String, Object?> referenceJsonData = ${JSON.stringify(results.jsonData, null, 2)};
const Map<String, Object?> referenceJsonBom = ${JSON.stringify(results.jsonBom, null, 2)};
const bool referenceJson204IsNull = ${results.json204IsUndefined};
const bool referenceJson205IsNull = ${results.json205IsUndefined};
const List<int> referenceBufferBytes = ${JSON.stringify(results.bufferBytes)};
const int referenceBuffer204Length = ${results.buffer204Length};
const int referenceBlobSize = ${results.blobInfo.size};
const String referenceBlobType = ${JSON.stringify(results.blobInfo.type)};
const List<int> referenceBlobBytes = ${JSON.stringify(results.blobInfo.bytes)};
const List<String> referenceCsvColumns = ${JSON.stringify(results.csvRows.columns)};
const List<Map<String, String>> referenceCsvRows = ${JSON.stringify(results.csvRows.rows, null, 2)};
const List<String> referenceCsvFilteredColumns = ${JSON.stringify(results.csvFiltered.columns)};
const List<Map<String, Object?>> referenceCsvFilteredRows = ${JSON.stringify(results.csvFiltered.rows, null, 2)};
const List<String> referenceTsvColumns = ${JSON.stringify(results.tsvRows.columns)};
const List<Map<String, String>> referenceTsvRows = ${JSON.stringify(results.tsvRows.rows, null, 2)};
const List<String> referenceDsvColumns = ${JSON.stringify(results.dsvPipeRows.columns)};
const List<Map<String, String>> referenceDsvRows = ${JSON.stringify(results.dsvPipeRows.rows, null, 2)};
const String referenceErr404Text = ${JSON.stringify(results.err404Text)};
const String referenceErr500Json = ${JSON.stringify(results.err500Json)};
const String referenceErr404Buffer = ${JSON.stringify(results.err404Buffer)};
const String referenceErr500Blob = ${JSON.stringify(results.err500Blob)};
`;

writeFileSync(outPath, dart);
console.log('Wrote', outPath);
