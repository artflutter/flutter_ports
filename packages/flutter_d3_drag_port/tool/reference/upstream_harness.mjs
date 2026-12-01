// Original code, not ported from d3-drag: event host for unchanged upstream code.
import {drag} from '../../../../third_party/d3-drag/src/index.js';
import {select} from '../../../../third_party/d3-selection/src/index.js';

class Host {
  constructor() {
    this.handlers = new Map();
    this.style = {setProperty() {}, removeProperty() {}};
    this.clientLeft = this.clientTop = 0;
  }
  addEventListener(type, callback) { this.handlers.set(type, callback); }
  removeEventListener(type) { this.handlers.delete(type); }
  getBoundingClientRect() { return {left: 0, top: 0}; }
  emit(type, options = {}) {
    const event = {type, currentTarget: this, target: this, button: 0,
      preventDefault() {}, stopImmediatePropagation() {}, ...options};
    this.handlers.get(type)?.call(this, event);
  }
}

export function harness({listeners = 1, record = false, offset = [3, 5], distance = 4, local = false} = {}) {
  const host = new Host();
  const view = new Host();
  view.document = {documentElement: new Host()};
  host.parentNode = host;
  const trace = [];
  let sink = 0;
  const behavior = drag().touchable(true).container(() => host)
    .subject(e => ({x: e.x + offset[0], y: e.y + offset[1]}))
    .clickDistance(distance);
  for (let n = 0; n < listeners; n++) {
    behavior.on(`start.${n} drag.${n} end.${n}`, e => {
      sink += e.x + e.dy;
      if (record && n === 0) trace.push([e.type, e.identifier === 'mouse' ? 0 : e.identifier, e.active, e.x, e.y, e.dx, e.dy]);
      if (local && e.type === 'start') e.on('drag.local', ev => trace.push(['local', ev.identifier, ev.active, ev.x, ev.y, ev.dx, ev.dy]));
    });
  }
  select(host).call(behavior);
  function touch(type, id, x, y) {
    host.emit(type, {changedTouches: [{identifier: id, clientX: x, clientY: y}], view});
  }
  return {trace, behavior, host, view, checksum: () => sink,
    down: (id, x, y) => touch('touchstart', id, x, y),
    move: (id, x, y) => touch('touchmove', id, x, y),
    up: (id, x, y) => touch('touchend', id, x, y),
    mouseDown: (x,y) => host.emit('mousedown', {clientX:x,clientY:y,view}),
    mouseMove: (x,y) => view.emit('mousemove', {clientX:x,clientY:y,view}),
    mouseUp: (x,y) => view.emit('mouseup', {clientX:x,clientY:y,view}),
  };
}
