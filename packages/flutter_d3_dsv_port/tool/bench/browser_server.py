"""Serve compiled benchmarks and save browser results; no third-party modules."""
import argparse
import json
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler
from pathlib import Path
from urllib.parse import urlparse, parse_qs

parser = argparse.ArgumentParser()
parser.add_argument('--baseline', required=True)
parser.add_argument('--optimized', required=True)
parser.add_argument('--output', required=True)
parser.add_argument('--port', type=int, default=8769)
args = parser.parse_args()
repo = Path(__file__).resolve().parents[4]
output = Path(args.output)
output.mkdir(parents=True, exist_ok=True)

class Handler(SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header('Cross-Origin-Opener-Policy', 'same-origin')
        self.send_header('Cross-Origin-Embedder-Policy', 'require-corp')
        super().end_headers()

    def do_GET(self):
        if urlparse(self.path).path != '/run':
            return super().do_GET()
        page = '''<!doctype html><meta charset="utf-8"><title>DSV benchmark</title>
<pre id="status">Running DSV benchmarks…</pre><script type="module">
const q=new URLSearchParams(location.search), label=q.get('label')||'browser';
const modes=['upstream','base-js','opt-js','base-wasm','opt-wasm'];
const index=Number(q.get('index')||0), mode=modes[index], lines=[];
const log=console.log.bind(console);
console.log=(...values)=>{const text=values.join(' ');log(text);if(text.startsWith('BENCH '))lines.push(JSON.parse(text.slice(6)));};
try {
  if(mode==='upstream') await import('/repo/packages/flutter_d3_dsv_port/tool/bench/d3_dsv_bench.mjs');
  else if(mode.endsWith('-js')) {
    globalThis.dartMainRunner=m=>m(['--target='+label+'-'+mode]);
    await new Promise((resolve,reject)=>{const s=document.createElement('script');s.src='/'+mode.split('-')[0]+'/bench.js';s.onload=resolve;s.onerror=reject;document.head.append(s);});
  } else {
    const root='/'+mode.split('-')[0], m=await import(root+'/bench.mjs');
    const bytes=await (await fetch(root+'/bench.wasm')).arrayBuffer();
    const app=await (await m.compile(bytes)).instantiate({});
    app.invokeMain('--target='+label+'-'+mode);
  }
  if(lines.length!==6)throw new Error('Expected six cases, got '+lines.length);
  await fetch('/results',{method:'POST',body:JSON.stringify({label,mode,userAgent:navigator.userAgent,lines})});
  document.querySelector('#status').textContent=JSON.stringify({label,mode,lines},null,2);
  if(index+1<modes.length)location.href='/run?label='+encodeURIComponent(label)+'&index='+(index+1);
} catch(error) {
  await fetch('/results',{method:'POST',body:JSON.stringify({label,mode,error:String(error)})});
  document.querySelector('#status').textContent=String(error);
}
</script>'''.encode()
        self.send_response(200)
        self.send_header('Content-Type', 'text/html; charset=utf-8')
        self.end_headers()
        self.wfile.write(page)

    def translate_path(self, path):
        path=urlparse(path).path
        for prefix, root in [('/base/', args.baseline), ('/opt/', args.optimized), ('/repo/', repo)]:
            if path.startswith(prefix):
                return str(Path(root)/path[len(prefix):])
        return '/nonexistent'

    def do_POST(self):
        data=json.loads(self.rfile.read(int(self.headers['Content-Length'])))
        name=''.join(c for c in data['label']+'-'+data['mode'] if c.isalnum() or c=='-')
        (output/(name+'.json')).write_text(json.dumps(data,indent=2))
        print(name, 'ERROR '+data['error'] if 'error' in data else 'complete', flush=True)
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b'ok')

ThreadingHTTPServer(('0.0.0.0',args.port),Handler).serve_forever()
