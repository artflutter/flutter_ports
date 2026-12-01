// Original code, not ported from d3-selection: upstream d3-selection v3.0.0
// benchmark suite (runs in Node.js and in browsers via upstream.html).

import * as d3 from '../../../../third_party/d3-selection/src/index.js';
import { performance } from 'node:perf_hooks';

const perf = typeof globalThis.performance !== 'undefined' ? globalThis.performance : performance;

class BenchNode {
  constructor(tag, namespaceURI = d3.namespaces.svg) {
    this.tagName = tag;
    this.localName = tag.toLowerCase();
    this.namespaceURI = namespaceURI;
    this.parentNode = null;
    this.children = [];
    this.attributes = new Map();
    this._classes = new Set();
    this.ownerDocument = benchDoc;
  }
  get id() { return this.attributes.get('id') || ''; }
  set id(v) { this.attributes.set('id', String(v)); }
  get firstChild() { return this.children[0] || null; }
  get nextSibling() {
    if (!this.parentNode) return null;
    const i = this.parentNode.children.indexOf(this);
    return i >= 0 && i + 1 < this.parentNode.children.length ? this.parentNode.children[i + 1] : null;
  }
  getAttribute(k) { return this.attributes.has(k) ? this.attributes.get(k) : null; }
  setAttribute(k, v) {
    this.attributes.set(k, String(v));
    if (k === 'class') {
      this._classes.clear();
      for (const t of String(v).trim().split(/\s+/)) if (t) this._classes.add(t);
    }
  }
  removeAttribute(k) {
    this.attributes.delete(k);
    if (k === 'class') this._classes.clear();
  }
  get classList() {
    const self = this;
    return {
      add(c) { self._classes.add(c); },
      remove(c) { self._classes.delete(c); },
      contains(c) { return self._classes.has(c); },
    };
  }
  appendChild(child) {
    if (child.parentNode) child.parentNode.removeChild(child);
    child.parentNode = this;
    this.children.push(child);
    return child;
  }
  insertBefore(child, ref) {
    if (ref == null) return this.appendChild(child);
    if (child.parentNode) child.parentNode.removeChild(child);
    const idx = this.children.indexOf(ref);
    if (idx < 0) throw new Error('ref not child');
    child.parentNode = this;
    this.children.splice(idx, 0, child);
    return child;
  }
  removeChild(child) {
    const idx = this.children.indexOf(child);
    if (idx >= 0) this.children.splice(idx, 1);
    child.parentNode = null;
    return child;
  }
  compareDocumentPosition(other) {
    if (this === other) return 0;
    if (this.parentNode === other.parentNode && this.parentNode) {
      return this.parentNode.children.indexOf(this) < this.parentNode.children.indexOf(other) ? 4 : 2;
    }
    return 1;
  }
  matches(sel) {
    if (sel === '*') return true;
    if (sel.startsWith('#')) return this.id === sel.slice(1);
    if (sel.startsWith('.')) return this._classes.has(sel.slice(1));
    if (sel === 'g.even > rect.highlight') {
      return this.localName === 'rect' && this._classes.has('highlight')
        && this.parentNode && this.parentNode.localName === 'g' && this.parentNode._classes.has('even');
    }
    return this.localName === sel;
  }
  querySelectorAll(sel) {
    const out = [];
    const walk = (n) => {
      for (const c of n.children) {
        if (c.matches(sel)) out.push(c);
        walk(c);
      }
    };
    walk(this);
    return out;
  }
  querySelector(sel) {
    const walk = (n) => {
      for (const c of n.children) {
        if (c.matches(sel)) return c;
        const found = walk(c);
        if (found) return found;
      }
      return null;
    };
    return walk(this);
  }
}

const benchDoc = {
  documentElement: null,
  createElement(tag) { return new BenchNode(tag, d3.namespaces.xhtml); },
  createElementNS(ns, tag) { return new BenchNode(tag, ns); },
};
benchDoc.documentElement = new BenchNode('html', d3.namespaces.xhtml);

function buildTree() {
  const root = new BenchNode('svg', d3.namespaces.svg);
  for (let g = 0; g < 4; g++) {
    const group = root.appendChild(new BenchNode('g', d3.namespaces.svg));
    group.id = `g-${g}`;
    group.classList.add(g % 2 === 0 ? 'even' : 'odd');
    group.setAttribute('data-group', String(g));
    for (let i = 0; i < 25; i++) {
      const rect = new BenchNode('rect', d3.namespaces.svg);
      rect.id = `r-${g}-${i}`;
      rect.classList.add('bar');
      rect.setAttribute('data-idx', String(i));
      if (i % 3 === 0) rect.classList.add('highlight');
      if (i % 5 === 0) rect.classList.add('enter');
      group.appendChild(rect);
    }
  }
  return root;
}

const keysA = Array.from({ length: 200 }, (_, i) => `item-${i}`);
const keysB = [
  ...Array.from({ length: 100 }, (_, i) => `item-${199 - i}`),
  ...Array.from({ length: 100 }, (_, i) => `item-${200 + i}`),
];
const gupA = Array.from({ length: 100 }, (_, i) => `k-${i}`);
const gupB = Array.from({ length: 100 }, (_, i) => `k-${40 + i}`);

const tree = buildTree();

const joinRoot = new BenchNode('g', d3.namespaces.svg);
for (const k of keysA) {
  const n = joinRoot.appendChild(new BenchNode('rect', d3.namespaces.svg));
  n.__data__ = k;
}
const joinSel = d3.select(joinRoot).selectAll('rect');
let toggleKey = false;

const sortedRoot = new BenchNode('g', d3.namespaces.svg);
const sortedNodes = Array.from({ length: 200 }, (_, i) => {
  const n = sortedRoot.appendChild(new BenchNode('rect', d3.namespaces.svg));
  n.__data__ = i;
  return n;
});
const sortedSel = d3.selectAll(sortedNodes);

const revRoot = new BenchNode('g', d3.namespaces.svg);
const revNodes = Array.from({ length: 200 }, (_, i) => {
  const n = revRoot.appendChild(new BenchNode('rect', d3.namespaces.svg));
  n.__data__ = i;
  return n;
});
const revSelFwd = d3.selectAll(revNodes);
const revSelBwd = d3.selectAll([...revNodes].reverse());
let toggleRev = false;

const sortRoot = new BenchNode('g', d3.namespaces.svg);
const sortNodes = Array.from({ length: 200 }, (_, i) => {
  const n = sortRoot.appendChild(new BenchNode('rect', d3.namespaces.svg));
  n.__data__ = (i * 73) % 200;
  return n;
});
const sortSel = d3.selectAll(sortNodes);
let sortAsc = true;

const mergeSelA = d3.selectAll(sortedNodes.map((n, i) => (i % 2 === 0 ? n : null)));
const mergeSelB = d3.selectAll(sortedNodes.map((n, i) => (i % 2 === 1 ? n : null)));

const gupRoot = new BenchNode('g', d3.namespaces.svg);
let toggleGup = false;

const cases = {
  'selector.tag.100': () => tree.querySelectorAll('rect').length,
  'selector.class.100': () => tree.querySelectorAll('.highlight').length,
  'selector.id.100': () => (tree.querySelector('#r-3-12') ? 1 : 0),
  'selector.compound.100': () => tree.querySelectorAll('g.even > rect.highlight').length,
  'data.keyed.200': () => {
    toggleKey = !toggleKey;
    const data = toggleKey ? keysB : keysA;
    const res = joinSel.data(data, (d) => d);
    return res._groups[0].length + res._enter[0].length;
  },
  'data.index.200': () => {
    const res = joinSel.data(keysA);
    return res._groups[0].length + res._exit[0].length;
  },
  'order.sorted.200': () => {
    sortedSel.order();
    return sortedRoot.children.length;
  },
  'order.reverse.200': () => {
    toggleRev = !toggleRev;
    (toggleRev ? revSelBwd : revSelFwd).order();
    return revRoot.children.length;
  },
  'sort.200': () => {
    sortAsc = !sortAsc;
    const out = sortSel.sort(sortAsc ? (a, b) => a - b : (a, b) => b - a);
    return out.node().__data__;
  },
  'merge.200': () => mergeSelA.merge(mergeSelB)._groups[0].length,
  'gup.cycle.100': () => {
    toggleGup = !toggleGup;
    const data = toggleGup ? gupA : gupB;
    d3.select(gupRoot)
      .selectAll('rect')
      .data(data, (d) => d)
      .join(
        (enter) => enter.append('rect').classed('enter', true).attr('x', (_, i) => String(i * 8)),
        (update) => update.classed('enter', false).classed('update', true).attr('x', (_, i) => String(i * 8)),
      );
    return gupRoot.children.length;
  },
};

let sink = 0;
for (const [name, fn] of Object.entries(cases)) {
  const t0 = perf.now();
  let warmCalls = 0;
  while (perf.now() - t0 < 150) {
    sink ^= fn();
    warmCalls++;
  }
  const warmMs = Math.max(1, perf.now() - t0);
  const batchCalls = Math.max(1, Math.round((warmCalls / warmMs) * 16));
  const samples = [];
  for (let b = 0; b < 9; b++) {
    const s0 = perf.now();
    for (let i = 0; i < batchCalls; i++) sink ^= fn();
    const dtMs = perf.now() - s0;
    samples.push((dtMs * 1e6) / batchCalls);
  }
  samples.sort((a, b) => a - b);
  console.log(JSON.stringify({
    case: name,
    ns: samples[4],
    min: samples[0],
    max: samples[samples.length - 1],
    sink: sink & 1,
  }));
}
