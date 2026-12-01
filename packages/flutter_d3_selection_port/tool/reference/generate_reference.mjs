// Original code, not ported from d3-selection: generates Node.js upstream
// reference fixtures from third_party/d3-selection v3.0.0.
// Run: node packages/flutter_d3_selection_port/tool/reference/generate_reference.mjs

import * as d3 from '../../../../third_party/d3-selection/src/index.js';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

class MiniNode {
  constructor(tag, namespaceURI = d3.namespaces.xhtml) {
    this.tagName = namespaceURI === d3.namespaces.xhtml ? tag.toUpperCase() : tag;
    this.localName = tag.toLowerCase();
    this.namespaceURI = namespaceURI;
    this.parentNode = null;
    this.children = [];
    this.attributes = new Map();
    this.textContent = '';
    this.ownerDocument = miniDoc;
  }
  get id() { return this.attributes.get('id') || ''; }
  set id(v) { this.attributes.set('id', String(v)); }
  get firstChild() { return this.children[0] || null; }
  get nextSibling() {
    if (!this.parentNode) return null;
    const i = this.parentNode.children.indexOf(this);
    return i >= 0 && i + 1 < this.parentNode.children.length ? this.parentNode.children[i + 1] : null;
  }
  get previousSibling() {
    if (!this.parentNode) return null;
    const i = this.parentNode.children.indexOf(this);
    return i > 0 ? this.parentNode.children[i - 1] : null;
  }
  getAttribute(k) { return this.attributes.has(k) ? this.attributes.get(k) : null; }
  setAttribute(k, v) { this.attributes.set(k, String(v)); }
  removeAttribute(k) { this.attributes.delete(k); }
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
    if (sel.startsWith('.')) {
      const cls = (this.getAttribute('class') || '').split(/\s+/);
      return cls.includes(sel.slice(1));
    }
    return this.localName === sel.toLowerCase();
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
  querySelector(sel) { return this.querySelectorAll(sel)[0] || null; }
}

const miniDoc = {
  documentElement: null,
  createElement(tag) { return new MiniNode(tag, d3.namespaces.xhtml); },
  createElementNS(ns, tag) { return new MiniNode(tag, ns); },
};
miniDoc.documentElement = new MiniNode('html', d3.namespaces.xhtml);

function runGupTrace(steps, keyed) {
  const root = new MiniNode('g', d3.namespaces.svg);
  const trace = [];
  for (const data of steps) {
    const joined = d3.select(root).selectAll('rect').data(
      data,
      keyed ? (d) => d : undefined,
    );
    const enterData = [];
    const enterNext = [];
    for (const e of joined.enter()._groups[0]) {
      enterData.push(e ? e.__data__ : null);
      enterNext.push(e && e._next ? e._next.__data__ : null);
    }
    const updateData = Array.from(joined._groups[0], (n) => (n ? n.__data__ : null));
    const exitData = Array.from(joined.exit()._groups[0], (n) => (n ? n.__data__ : null));

    const merged = joined.join(
      (enter) => enter.append('rect').attr('data-k', (d) => d),
      (update) => update.attr('data-k', (d) => d),
      (exit) => exit.remove(),
    );

    const domOrder = root.children.map((c) => c.__data__);
    const selOrder = merged.nodes().map((c) => c.__data__);
    trace.push({ data, enterData, enterNext, updateData, exitData, domOrder, selOrder });
  }
  return trace;
}

const keyedSteps = [
  ['A', 'B', 'C', 'D', 'E'],
  ['D', 'B', 'F', 'A', 'G'],
  ['G', 'A', 'H'],
  ['C', 'B', 'A'],
  [],
  ['X', 'Y', 'Z'],
];

const indexSteps = [
  ['A', 'B', 'C'],
  ['D', 'E', 'F', 'G', 'H'],
  ['X', 'Y'],
  ['Z'],
];

const duplicateSteps = [
  ['a', 'b', 'c'],
  ['a', 'a', 'c', 'd', 'd'],
  ['c', 'b'],
];

// Local inheritance trace.
const locA = d3.local();
const locB = d3.local();
const r = new MiniNode('g', d3.namespaces.svg);
const c1 = r.appendChild(new MiniNode('g', d3.namespaces.svg));
const c2 = r.appendChild(new MiniNode('g', d3.namespaces.svg));
const leaf1 = c1.appendChild(new MiniNode('rect', d3.namespaces.svg));
const leaf2 = c2.appendChild(new MiniNode('rect', d3.namespaces.svg));
locA.set(r, 'root-A');
locA.set(c1, 'c1-A');
locB.set(c2, 'c2-B');
const localTraceBeforeRemove = {
  rA: locA.get(r) ?? null,
  c1A: locA.get(c1) ?? null,
  c2A: locA.get(c2) ?? null,
  leaf1A: locA.get(leaf1) ?? null,
  leaf2A: locA.get(leaf2) ?? null,
  rB: locB.get(r) ?? null,
  leaf1B: locB.get(leaf1) ?? null,
  leaf2B: locB.get(leaf2) ?? null,
};
const removedC1 = locA.remove(c1);
const removedLeaf1 = locA.remove(leaf1);
const localTraceAfterRemove = {
  removedC1,
  removedLeaf1,
  leaf1A: locA.get(leaf1) ?? null,
};

// Sort & order trace.
const sortRoot = new MiniNode('g', d3.namespaces.svg);
for (const val of [5, 1, 4, 2, 3]) {
  const n = sortRoot.appendChild(new MiniNode('rect', d3.namespaces.svg));
  n.__data__ = val;
}
d3.select(sortRoot).selectAll('rect').sort((a, b) => a - b);
const sortedAsc = sortRoot.children.map((c) => c.__data__);
d3.select(sortRoot).selectAll('rect').sort((a, b) => b - a);
const sortedDesc = sortRoot.children.map((c) => c.__data__);

// Namespace resolution table.
const nsInputs = ['foo', 'foo:bar', 'svg', 'svg:g', 'xhtml:div', 'xlink:href', 'xml:lang', 'xmlns:xlink'];
const nsResults = nsInputs.map((name) => {
  const res = d3.namespace(name);
  return typeof res === 'string'
    ? { name, space: null, local: res }
    : { name, space: res.space, local: res.local };
});

const payload = {
  nodeVersion: process.version,
  keyedTrace: runGupTrace(keyedSteps, true),
  indexTrace: runGupTrace(indexSteps, false),
  duplicateTrace: runGupTrace(duplicateSteps, true),
  localTraceBeforeRemove,
  localTraceAfterRemove,
  sortedAsc,
  sortedDesc,
  nsResults,
};

const outPath = path.resolve(__dirname, '../../test/port/reference_data.dart');
const dartContent = `// Original code, not ported from d3-selection: Node.js ${process.version}
// upstream reference data generated from third_party/d3-selection v3.0.0.
// ignore_for_file: lines_longer_than_80_chars

/// Recorded General Update Pattern join step from upstream Node.js d3-selection.
final class const RefJoinStep({
  required final List<String> data,
  required final List<String?> enterData,
  required final List<String?> enterNext,
  required final List<String?> updateData,
  required final List<String?> exitData,
  required final List<String> domOrder,
  required final List<String> selOrder,
}) {
  /// Creates a reference join step.
  this;
}

/// Recorded namespace resolution from upstream Node.js d3-selection.
final class const RefNamespaceCase({
  required final String name,
  required final String? space,
  required final String local,
}) {
  /// Creates a reference namespace case.
  this;
}

String _str(Object? v) => v == null ? 'null' : "'\${v}'";
`;

function fmtStr(v) {
  return v == null ? 'null' : `'${v}'`;
}
function fmtStrList(arr) {
  return `<String>[${arr.map(fmtStr).join(', ')}]`;
}
function fmtOptStrList(arr) {
  return `<String?>[${arr.map(fmtStr).join(', ')}]`;
}
function fmtSteps(steps) {
  return steps.map((s) => `  RefJoinStep(
    data: ${fmtStrList(s.data)},
    enterData: ${fmtOptStrList(s.enterData)},
    enterNext: ${fmtOptStrList(s.enterNext)},
    updateData: ${fmtOptStrList(s.updateData)},
    exitData: ${fmtOptStrList(s.exitData)},
    domOrder: ${fmtStrList(s.domOrder)},
    selOrder: ${fmtStrList(s.selOrder)},
  ),`).join('\n');
}

const finalDart = `// Original code, not ported from d3-selection: Node.js ${process.version}
// upstream reference data generated from third_party/d3-selection v3.0.0.
// ignore_for_file: lines_longer_than_80_chars

/// Recorded General Update Pattern join step from upstream Node.js d3-selection.
final class const RefJoinStep({
  required final List<String> data,
  required final List<String?> enterData,
  required final List<String?> enterNext,
  required final List<String?> updateData,
  required final List<String?> exitData,
  required final List<String> domOrder,
  required final List<String> selOrder,
}) {
  /// Creates a reference join step.
  this;
}

/// Recorded namespace resolution from upstream Node.js d3-selection.
final class const RefNamespaceCase({
  required final String name,
  required final String? space,
  required final String local,
}) {
  /// Creates a reference namespace case.
  this;
}

/// Upstream Node.js version used to generate this reference file.
const String refNodeVersion = '${payload.nodeVersion}';

/// Keyed General Update Pattern reference trace.
const List<RefJoinStep> refKeyedTrace = <RefJoinStep>[
${fmtSteps(payload.keyedTrace)}
];

/// Index-based General Update Pattern reference trace.
const List<RefJoinStep> refIndexTrace = <RefJoinStep>[
${fmtSteps(payload.indexTrace)}
];

/// Duplicate-key General Update Pattern reference trace.
const List<RefJoinStep> refDuplicateTrace = <RefJoinStep>[
${fmtSteps(payload.duplicateTrace)}
];

/// Upstream sorted ascending order.
const List<int> refSortedAsc = <int>[${payload.sortedAsc.join(', ')}];

/// Upstream sorted descending order.
const List<int> refSortedDesc = <int>[${payload.sortedDesc.join(', ')}];

/// Upstream local inheritance expectations before removal.
const Map<String, String?> refLocalBeforeRemove = <String, String?>{
${Object.entries(payload.localTraceBeforeRemove).map(([k, v]) => `  '${k}': ${fmtStr(v)},`).join('\n')}
};

/// Upstream local removal return values and post-remove lookup.
const bool refLocalRemovedC1 = ${payload.localTraceAfterRemove.removedC1};
const bool refLocalRemovedLeaf1 = ${payload.localTraceAfterRemove.removedLeaf1};
const String refLocalLeaf1After = ${fmtStr(payload.localTraceAfterRemove.leaf1A)};

/// Upstream namespace() resolutions.
const List<RefNamespaceCase> refNamespaceCases = <RefNamespaceCase>[
${payload.nsResults.map((c) => `  RefNamespaceCase(name: '${c.name}', space: ${fmtStr(c.space)}, local: '${c.local}'),`).join('\n')}
];
`;

fs.mkdirSync(path.dirname(outPath), { recursive: true });
fs.writeFileSync(outPath, finalDart, 'utf8');
console.log('Wrote reference data to', outPath);
