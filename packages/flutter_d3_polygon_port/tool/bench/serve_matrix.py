# Serve compiled benchmarks and record browser/native JSON results.
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler
from pathlib import Path
import json, argparse
parser=argparse.ArgumentParser()
parser.add_argument('directory',type=Path)
args=parser.parse_args()
root=args.directory.resolve()
class Handler(SimpleHTTPRequestHandler):
    def __init__(self,*args,**kwargs): super().__init__(*args,directory=str(root),**kwargs)
    def do_POST(self):
        if self.headers.get('Transfer-Encoding') == 'chunked':
            body=b''
            while True:
                size=int(self.rfile.readline().strip(),16)
                if size == 0:
                    self.rfile.readline()
                    break
                body += self.rfile.read(size)
                self.rfile.read(2)
        else:
            body=self.rfile.read(int(self.headers['Content-Length']))
        data=json.loads(body)
        label=data['label']; mode=data['mode']
        assert all(c.isalnum() or c in '-_' for c in label+mode)
        (root / f'{label}-{mode}.json').write_text(json.dumps(data,indent=2))
        print('RESULT',label,mode,flush=True)
        self.send_response(200);self.end_headers();self.wfile.write(b'ok')
ThreadingHTTPServer(('0.0.0.0',8784),Handler).serve_forever()
