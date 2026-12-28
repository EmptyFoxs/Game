from http.server import SimpleHTTPRequestHandler,ThreadingHTTPServer
import os
from pathlib import Path
os.chdir(Path(__file__).resolve().parent)
class Web(SimpleHTTPRequestHandler):
    extensions_map = dict(SimpleHTTPRequestHandler.extensions_map, **{'.wasm':'application/wasm','.js':'application/javascript','.pck':'application/octet-stream'})
with ThreadingHTTPServer(('127.0.0.1',8134),Web) as srv:
    print('http://127.0.0.1:8134/',flush=True)
    try: srv.serve_forever()
    except KeyboardInterrupt: pass
