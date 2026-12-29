# Serve the static web/ preview with SPA fallback for /tasks and /settings.
# Usage: python3 scripts/serve-web.py <web-dir> <port>
import functools
import http.server
import os
import sys

directory, port = sys.argv[1], int(sys.argv[2])

class SpaHandler(http.server.SimpleHTTPRequestHandler):
    extensions_map = {
        **http.server.SimpleHTTPRequestHandler.extensions_map,
        '.wasm': 'application/wasm',
        '.js': 'application/javascript',
        '.json': 'application/json; charset=utf-8',
        '.wgsl': 'text/plain; charset=utf-8',
        '.svg': 'image/svg+xml',
    }

    def end_headers(self):
        self.send_header('Cache-Control', 'no-cache')
        super().end_headers()

    def do_GET(self):
        raw = self.path
        path = raw.split('?', 1)[0].split('#', 1)[0]
        query = ('?' + raw.split('?', 1)[1]) if '?' in raw else ''
        rel = path.strip('/')
        full = os.path.join(self.directory, rel)
        if path != '/' and rel and not os.path.exists(full) and '.' not in os.path.basename(path):
            self.path = '/index.html' + query
        return super().do_GET()

handler = functools.partial(SpaHandler, directory=directory)
http.server.ThreadingHTTPServer(('127.0.0.1', port), handler).serve_forever()
