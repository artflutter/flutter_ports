// Original code, not ported from d3-timer: deterministic pinned-source Node host.
import {readFileSync} from 'node:fs';
import {execFileSync} from 'node:child_process';
import {fileURLToPath} from 'node:url';
import vm from 'node:vm';

const upstream = new URL('../../../../third_party/d3-timer/', import.meta.url);
export function checkPin() {
  if (process.version !== 'v24.22.1' || process.arch !== 'arm64' || process.platform !== 'darwin') {
    throw new Error('D3 ADR 0009 requires Node v24.22.1 darwin-arm64');
  }
  const pin = execFileSync('git', ['-C', fileURLToPath(upstream), 'rev-parse', 'HEAD'], {encoding: 'utf8'}).trim();
  if (pin !== '441e45b3f582762cd20035d47b40e9759ed1b235') throw new Error('wrong upstream pin');
}

export function createHost() {
  let time = 1000, sequence = 0;
  const jobs = new Map();
  function schedule(callback, delay, period = 0) {
    const id = ++sequence;
    jobs.set(id, {callback, due: time + Math.max(0, delay), period});
    return id;
  }
  const context = vm.createContext({
    performance: {now: () => time},
    setTimeout: (callback, delay) => schedule(callback, delay),
    clearTimeout: id => jobs.delete(id),
    setInterval: (callback, delay) => schedule(callback, delay, delay),
    clearInterval: id => jobs.delete(id),
  });
  let source = readFileSync(new URL('src/timer.js', upstream), 'utf8').replaceAll('export ', '');
  for (const name of ['timeout', 'interval']) {
    source += '\n' + readFileSync(new URL(`src/${name}.js`, upstream), 'utf8')
      .replace(/^import .*;\n/, '').replace('export default function(', `function port_${name}(`);
  }
  vm.runInContext(source, context);
  return {
    api: {timer: context.timer, now: context.now, timerFlush: context.timerFlush,
      timeout: context.port_timeout, interval: context.port_interval},
    advance(milliseconds) {
      const end = time + milliseconds;
      let budget = 100000;
      while (true) {
        let next, id;
        for (const [key, job] of jobs) {
          if (job.due <= end && (!next || job.due < next.due)) { next = job; id = key; }
        }
        if (!next) break;
        if (!--budget) throw new Error('clock loop');
        time = next.due;
        if (next.period) next.due += next.period;
        else jobs.delete(id);
        next.callback();
      }
      time = end;
    },
  };
}
