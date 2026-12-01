// Original code, not ported from d3-zoom: generates Node.js reference parity
// vectors from pinned third_party/d3-zoom v3.0.0.

import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { Transform, identity } from "../../../../third_party/d3-zoom/src/transform.js";
import interpolateZoom from "../../../../third_party/d3-interpolate/src/zoom.js";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const outPath = path.resolve(__dirname, "../../test/port/reference_data.dart");

// Upstream defaultConstrain from third_party/d3-zoom/src/zoom.js:42-51.
function defaultConstrain(transform, extent, translateExtent) {
  const dx0 = transform.invertX(extent[0][0]) - translateExtent[0][0];
  const dx1 = transform.invertX(extent[1][0]) - translateExtent[1][0];
  const dy0 = transform.invertY(extent[0][1]) - translateExtent[0][1];
  const dy1 = transform.invertY(extent[1][1]) - translateExtent[1][1];
  return transform.translate(
    dx1 > dx0 ? (dx0 + dx1) / 2 : Math.min(0, dx0) || Math.max(0, dx1),
    dy1 > dy0 ? (dy0 + dy1) / 2 : Math.min(0, dy0) || Math.max(0, dy1)
  );
}

// Upstream defaultWheelDelta from third_party/d3-zoom/src/zoom.js:34-36.
function defaultWheelDelta(deltaY, deltaMode, ctrlKey) {
  return -deltaY * (deltaMode === 1 ? 0.05 : deltaMode ? 1 : 0.002) * (ctrlKey ? 10 : 1);
}

function scale(t, k, se) {
  k = Math.max(se[0], Math.min(se[1], k));
  return k === t.k ? t : new Transform(k, t.x, t.y);
}

function translate(t, p0, p1) {
  const x = p0[0] - p1[0] * t.k;
  const y = p0[1] - p1[1] * t.k;
  return x === t.x && y === t.y ? t : new Transform(t.k, x, y);
}

function fmt(n) {
  if (Object.is(n, -0)) return "-0.0";
  if (!Number.isFinite(n)) {
    if (Number.isNaN(n)) return "double.nan";
    return n > 0 ? "double.infinity" : "double.negativeInfinity";
  }
  return Number.isInteger(n) ? `${n}.0` : `${n}`;
}

// 1. Transform operations
const transformCases = [
  { k: 1, x: 0, y: 0, sk: 2.5, tx: 12, ty: -8, px: 42, py: -17 },
  { k: 2.5, x: -120.5, y: 74.25, sk: 0.4, tx: -30.5, ty: 18.75, px: 310.2, py: 220.8 },
  { k: 0.125, x: 960, y: -540, sk: 8, tx: 100, ty: -250, px: 0, py: 0 },
  { k: 16, x: -4096.125, y: 2048.5, sk: 1, tx: 0, ty: 0, px: 123.456, py: -789.012 },
];

const transformRows = transformCases.map((c) => {
  const t = new Transform(c.k, c.x, c.y);
  const ts = t.scale(c.sk);
  const tt = t.translate(c.tx, c.ty);
  const ap = t.apply([c.px, c.py]);
  const iv = t.invert([c.px, c.py]);
  return {
    ...c,
    skK: ts.k, skX: ts.x, skY: ts.y,
    ttK: tt.k, ttX: tt.x, ttY: tt.y,
    apX: ap[0], apY: ap[1],
    ivX: iv[0], ivY: iv[1],
    str: t.toString(),
  };
});

// 2. Constrain cases
const constrainInputs = [
  { t: [1, 50, -30], e: [[0, 0], [800, 600]], te: [[0, 0], [800, 600]] },
  { t: [2, -100, -100], e: [[0, 0], [800, 600]], te: [[0, 0], [800, 600]] },
  { t: [2, 200, 150], e: [[0, 0], [800, 600]], te: [[0, 0], [800, 600]] },
  { t: [2, -1200, -900], e: [[0, 0], [800, 600]], te: [[0, 0], [800, 600]] },
  { t: [0.5, 0, 0], e: [[0, 0], [800, 600]], te: [[0, 0], [800, 600]] },
  { t: [3, -500, 200], e: [[20, 40], [780, 560]], te: [[-100, -50], [900, 700]] },
  { t: [4, -200, 100], e: [[0, 0], [800, 600]], te: [[-Infinity, -Infinity], [Infinity, Infinity]] },
];

const constrainRows = constrainInputs.map((c) => {
  const r = defaultConstrain(new Transform(c.t[0], c.t[1], c.t[2]), c.e, c.te);
  return { ...c, rk: r.k, rx: r.x, ry: r.y };
});

// 3. Wheel delta & scaleTo/translateTo sequence
const wheelInputs = [
  { dy: -120, mode: 0, ctrl: false },
  { dy: 120, mode: 0, ctrl: false },
  { dy: -3, mode: 1, ctrl: false },
  { dy: 1, mode: 2, ctrl: false },
  { dy: -12, mode: 0, ctrl: true },
];

const wheelRows = wheelInputs.map((w) => ({
  ...w,
  delta: defaultWheelDelta(w.dy, w.mode, w.ctrl),
}));

// 4. Programmatic sequence (scaleBy, scaleTo, translateBy, translateTo)
const seqExtent = [[0, 0], [800, 600]];
const seqScaleExtent = [0.5, 8];
const seqTranslateExtent = [[-200, -100], [1000, 700]];
let cur = identity;
const seqSteps = [];
function record(op) {
  seqSteps.push({ op, k: cur.k, x: cur.x, y: cur.y });
}
// step 1: scaleBy(2, [300, 200])
cur = defaultConstrain(translate(scale(cur, cur.k * 2, seqScaleExtent), [300, 200], cur.invert([300, 200])), seqExtent, seqTranslateExtent);
record("scaleBy(2, (300, 200))");
// step 2: translateBy(50, -40)
cur = defaultConstrain(cur.translate(50, -40), seqExtent, seqTranslateExtent);
record("translateBy(50, -40)");
// step 3: translateTo(400, 300, [400, 300])
cur = defaultConstrain(identity.translate(400, 300).scale(cur.k).translate(-400, -300), seqExtent, seqTranslateExtent);
record("translateTo(400, 300)");
// step 4: scaleTo(12, [100, 100]) -> clamped to 8
cur = defaultConstrain(translate(scale(cur, 12, seqScaleExtent), [100, 100], cur.invert([100, 100])), seqExtent, seqTranslateExtent);
record("scaleTo(12, (100, 100))");
// step 5: scaleTo(0.2, [400, 300]) -> clamped to 0.5
cur = defaultConstrain(translate(scale(cur, 0.2, seqScaleExtent), [400, 300], cur.invert([400, 300])), seqExtent, seqTranslateExtent);
record("scaleTo(0.2, (400, 300))");

// 5. interpolateZoom flight trajectory samples
const flightA = identity;
const flightB = new Transform(4, -900, -600);
const p = [400, 300];
const w = 800;
const interp = interpolateZoom(
  flightA.invert(p).concat(w / flightA.k),
  flightB.invert(p).concat(w / flightB.k)
);
const flightSamples = [0, 0.1, 0.25, 0.5, 0.75, 0.9, 1.0].map((u) => {
  if (u === 1.0) return { u, k: flightB.k, x: flightB.x, y: flightB.y };
  const l = interp(u);
  const k = w / l[2];
  return { u, k, x: p[0] - l[0] * k, y: p[1] - l[1] * k };
});

const lines = [];
lines.push("// Original code, not ported from d3-zoom: Node.js v3.0.0 reference vectors.");
lines.push("// Generated by tool/reference/generate_reference.mjs — do not edit by hand.");
lines.push("");
lines.push("typedef TransformRefCase = ({");
lines.push("  double k, double x, double y,");
lines.push("  double sk, double tx, double ty,");
lines.push("  double px, double py,");
lines.push("  double skK, double skX, double skY,");
lines.push("  double ttK, double ttX, double ttY,");
lines.push("  double apX, double apY,");
lines.push("  double ivX, double ivY,");
lines.push("  String str,");
lines.push("});");
lines.push("");
lines.push("const List<TransformRefCase> transformReferenceCases = [");
for (const r of transformRows) {
  lines.push("  (");
  lines.push(`    k: ${fmt(r.k)}, x: ${fmt(r.x)}, y: ${fmt(r.y)},`);
  lines.push(`    sk: ${fmt(r.sk)}, tx: ${fmt(r.tx)}, ty: ${fmt(r.ty)},`);
  lines.push(`    px: ${fmt(r.px)}, py: ${fmt(r.py)},`);
  lines.push(`    skK: ${fmt(r.skK)}, skX: ${fmt(r.skX)}, skY: ${fmt(r.skY)},`);
  lines.push(`    ttK: ${fmt(r.ttK)}, ttX: ${fmt(r.ttX)}, ttY: ${fmt(r.ttY)},`);
  lines.push(`    apX: ${fmt(r.apX)}, apY: ${fmt(r.apY)},`);
  lines.push(`    ivX: ${fmt(r.ivX)}, ivY: ${fmt(r.ivY)},`);
  lines.push(`    str: '${r.str}',`);
  lines.push("  ),");
}
lines.push("];");
lines.push("");
lines.push("typedef ConstrainRefCase = ({");
lines.push("  double k, double x, double y,");
lines.push("  double ex0, double ey0, double ex1, double ey1,");
lines.push("  double tx0, double ty0, double tx1, double ty1,");
lines.push("  double rk, double rx, double ry,");
lines.push("});");
lines.push("");
lines.push("const List<ConstrainRefCase> constrainReferenceCases = [");
for (const r of constrainRows) {
  lines.push("  (");
  lines.push(`    k: ${fmt(r.t[0])}, x: ${fmt(r.t[1])}, y: ${fmt(r.t[2])},`);
  lines.push(`    ex0: ${fmt(r.e[0][0])}, ey0: ${fmt(r.e[0][1])}, ex1: ${fmt(r.e[1][0])}, ey1: ${fmt(r.e[1][1])},`);
  lines.push(`    tx0: ${fmt(r.te[0][0])}, ty0: ${fmt(r.te[0][1])}, tx1: ${fmt(r.te[1][0])}, ty1: ${fmt(r.te[1][1])},`);
  lines.push(`    rk: ${fmt(r.rk)}, rx: ${fmt(r.rx)}, ry: ${fmt(r.ry)},`);
  lines.push("  ),");
}
lines.push("];");
lines.push("");
lines.push("const List<({double dy, int mode, bool ctrl, double delta})> wheelDeltaReferenceCases = [");
for (const w of wheelRows) {
  lines.push(`  (dy: ${fmt(w.dy)}, mode: ${w.mode}, ctrl: ${w.ctrl}, delta: ${fmt(w.delta)}),`);
}
lines.push("];");
lines.push("");
lines.push("const List<({String op, double k, double x, double y})> sequenceReferenceCases = [");
for (const s of seqSteps) {
  lines.push(`  (op: '${s.op}', k: ${fmt(s.k)}, x: ${fmt(s.x)}, y: ${fmt(s.y)}),`);
}
lines.push("];");
lines.push("");
lines.push("const List<({double u, double k, double x, double y})> flightReferenceCases = [");
for (const f of flightSamples) {
  lines.push(`  (u: ${fmt(f.u)}, k: ${fmt(f.k)}, x: ${fmt(f.x)}, y: ${fmt(f.y)}),`);
}
lines.push("];");
lines.push("");

fs.writeFileSync(outPath, lines.join("\n"));
console.log(`Wrote ${outPath}`);
