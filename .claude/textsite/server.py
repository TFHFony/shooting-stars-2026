# Tiny server for the level text review page: static files + /api/load and /api/save (review.json next to this file)
import http.server, json, os, sys
HERE=os.path.dirname(os.path.abspath(__file__)); PORT=int(sys.argv[1]) if len(sys.argv)>1 else 8931
REV=os.path.join(HERE,'review.json')
class H(http.server.SimpleHTTPRequestHandler):
    def __init__(s,*a,**k): super().__init__(*a,directory=HERE,**k)
    def end_headers(s):
        s.send_header('Cache-Control','no-store'); super().end_headers()
    def do_GET(s):
        if s.path.startswith('/api/load'):
            b=open(REV,'rb').read() if os.path.exists(REV) else b'{}'
            s.send_response(200); s.send_header('Content-Type','application/json'); s.send_header('Content-Length',str(len(b))); s.end_headers(); s.wfile.write(b)
        else: super().do_GET()
    def do_POST(s):
        if s.path.startswith('/api/save'):
            n=int(s.headers.get('Content-Length',0)); d=json.loads(s.rfile.read(n))
            open(REV,'w',encoding='utf-8').write(json.dumps(d,indent=1,ensure_ascii=False))
            s.send_response(200); s.send_header('Content-Length','2'); s.end_headers(); s.wfile.write(b'ok')
        else: s.send_error(404)
    def log_message(s,*a): pass
http.server.ThreadingHTTPServer(('localhost',PORT),H).serve_forever()
