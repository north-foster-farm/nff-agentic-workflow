# python3 serve.py <dir> <port>: http.server with a deep backlog, so
# parallel Playwright workers don't get connection resets.
import functools
import http.server
import sys


class Server(http.server.ThreadingHTTPServer):
    request_queue_size = 128


handler = functools.partial(
    http.server.SimpleHTTPRequestHandler, directory=sys.argv[1]
)
handler.log_message = lambda *a: None
Server(("127.0.0.1", int(sys.argv[2])), handler).serve_forever()
