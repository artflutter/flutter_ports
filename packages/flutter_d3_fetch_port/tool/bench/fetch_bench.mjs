// Original code, not ported from d3-fetch: upstream Node.js & browser benchmark
// running pinned third_party/d3-fetch 3.0.1 against identical in-memory payloads.

import { performance } from 'node:perf_hooks';
import blob from '../../../../third_party/d3-fetch/src/blob.js';
import buffer from '../../../../third_party/d3-fetch/src/buffer.js';
import json from '../../../../third_party/d3-fetch/src/json.js';
import text from '../../../../third_party/d3-fetch/src/text.js';
import xml from '../../../../third_party/d3-fetch/src/xml.js';
import { csvParse, tsvParse } from '../../../../third_party/d3-dsv/src/index.js';

function dsvParse(parse) {
  return function (input, init, row) {
    if (arguments.length === 2 && typeof init === 'function') (row = init), (init = undefined);
    return text(input, init).then((response) => parse(response, row));
  };
}
const csv = dsvParse(csvParse);
const tsv = dsvParse(tsvParse);

const enc = new TextEncoder();
const textSmall = enc.encode(
  'D3 Fetch benchmark payload · Zurich, Tokyo, São Paulo · ' +
    '0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ\n' +
    'Second line with UTF-8 accents: café, naïve, résumé, 東京.\n',
);
let s64k = '';
for (let i = 0; i < 1024; i++) {
  s64k += `row-${i}: The quick brown fox jumps over the lazy dog 0123456\n`;
}
const text64k = enc.encode(s64k);

const bin64k = new Uint8Array(65536);
for (let i = 0; i < bin64k.length; i++) {
  bin64k[i] = (i * 31 + 17) & 0xff;
}

const jsonSmall = enc.encode(
  '{"id":42,"name":"d3-fetch","active":true,"score":98.75,' +
    '"tags":["http","csv","json","xml"],"meta":{"v":3,"ok":true}}',
);
const jsonRows = [];
for (let i = 0; i < 1000; i++) {
  jsonRows.push({
    id: i,
    city: `City_${i}`,
    lat: (i % 180) - 90.0 + 0.125,
    lon: (i % 360) - 180.0 + 0.25,
    pop: 10000 + i * 73,
    ok: i % 2 === 0,
  });
}
const json1000 = enc.encode(JSON.stringify(jsonRows));

let csvStr = 'id,city,region,pop,temp\n';
let tsvStr = 'id\tcity\tregion\tpop\ttemp\n';
const regions = ['EU', 'NA', 'APAC', 'LATAM'];
for (let i = 0; i < 500; i++) {
  const reg = regions[i & 3];
  const pop = 50000 + i * 913;
  const temp = (10 + (i % 25) + 0.5).toFixed(1);
  csvStr += `${i},City_${i},${reg},${pop},${temp}\n`;
  tsvStr += `${i}\tCity_${i}\t${reg}\t${pop}\t${temp}\n`;
}
const csv500 = enc.encode(csvStr);
const tsv500 = enc.encode(tsvStr);

let xmlStr = '<svg xmlns="http://www.w3.org/2000/svg">';
for (let i = 0; i < 200; i++) {
  xmlStr += `<circle id="c${i}" cx="${i * 4}" cy="${(i * 7) % 400}" r="${(i % 9) + 2}"/>`;
}
xmlStr += '</svg>';
const xml200 = enc.encode(xmlStr);

const routes = new Map([
  ['https://bench.test/text-small', [textSmall, 'text/plain; charset=utf-8']],
  ['https://bench.test/text-64k', [text64k, 'text/plain; charset=utf-8']],
  ['https://bench.test/bin-64k', [bin64k, 'application/octet-stream']],
  ['https://bench.test/json-small', [jsonSmall, 'application/json; charset=utf-8']],
  ['https://bench.test/json-1000', [json1000, 'application/json; charset=utf-8']],
  ['https://bench.test/csv-500', [csv500, 'text/csv; charset=utf-8']],
  ['https://bench.test/tsv-500', [tsv500, 'text/tab-separated-values; charset=utf-8']],
  ['https://bench.test/xml-200', [xml200, 'image/svg+xml; charset=utf-8']],
]);

const origFetch = globalThis.fetch;
globalThis.fetch = (input) => {
  const url = String(input);
  if (url === 'https://bench.test/json-204') {
    return Promise.resolve(new Response(null, { status: 204 }));
  }
  const entry = routes.get(url);
  if (!entry) return origFetch(input);
  return Promise.resolve(
    new Response(entry[0], { status: 200, headers: { 'content-type': entry[1] } }),
  );
};

const cases = [
  ['text.small', async () => (await text('https://bench.test/text-small')).length],
  ['text.64k', async () => (await text('https://bench.test/text-64k')).length],
  [
    'buffer.64k',
    async () => {
      const b = new Uint8Array(await buffer('https://bench.test/bin-64k'));
      return b.length + b[0] + b[b.length - 1];
    },
  ],
  [
    'blob.64k',
    async () => {
      const b = await blob('https://bench.test/bin-64k');
      return b.size + b.type.length;
    },
  ],
  ['json.small', async () => (await json('https://bench.test/json-small')).id],
  ['json.1000', async () => (await json('https://bench.test/json-1000')).length],
  ['json.204', async () => ((await json('https://bench.test/json-204')) === undefined ? 1 : 0)],
  ['csv.500', async () => (await csv('https://bench.test/csv-500')).length],
  [
    'csvAs.500',
    async () => (await csv('https://bench.test/csv-500', (r) => Number.parseInt(r.pop, 10))).length,
  ],
  ['tsv.500', async () => (await tsv('https://bench.test/tsv-500')).length],
];

if (typeof DOMParser !== 'undefined') {
  cases.push([
    'xml.200',
    async () => (await xml('https://bench.test/xml-200')).documentElement.childNodes.length,
  ]);
}

let sink = 0;
for (const [name, fn] of cases) {
  const warmStart = performance.now();
  let warmCalls = 0;
  while (performance.now() - warmStart < 150) {
    sink += await fn();
    warmCalls++;
  }
  const warmMs = performance.now() - warmStart;
  const callsPerMs = warmCalls / (warmMs > 0 ? warmMs : 1);
  const batchCalls = Math.max(1, Math.round(callsPerMs * 16));

  const samples = [];
  for (let b = 0; b < 9; b++) {
    const t0 = performance.now();
    for (let i = 0; i < batchCalls; i++) {
      sink += await fn();
    }
    const elapsedMs = performance.now() - t0;
    samples.push((elapsedMs * 1e6) / batchCalls);
  }
  samples.sort((a, b) => a - b);
  console.log(
    JSON.stringify({
      case: name,
      ns: samples[4],
      min: samples[0],
      max: samples[samples.length - 1],
      sink: Number.isFinite(sink) ? 1 : 0,
    }),
  );
}
globalThis.fetch = origFetch;
