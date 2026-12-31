"""A small server for the tests. It answers with what it was sent."""
import base64
import gzip
import hashlib
import http.server
import json
import re
import socket
import ssl
import subprocess
import tempfile
import threading
import time
import urllib.parse

challenges = {}
clients = {}
seen = []
flaky_hits = {}


def md5(text):
    return hashlib.md5(text.encode()).hexdigest()


class Handler(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def log_message(self, *args):
        pass

    def token(self, form):
        """A sign-in service that knows one app, `me`, and one user, `ann`."""
        basic = base64.b64decode((self.headers.get("Authorization") or "Basic ")[6:]).decode()
        who, secret = basic.split(":") if basic else (form.get("client_id"), form.get("client_secret"))
        grant = form.get("grant_type")
        if who != "me" or (secret != "s" and grant not in ("authorization_code", "refresh_token")):
            return 401, {"error": "invalid_client", "error_description": "Wrong secret"}
        good = True
        if grant == "password":
            good = form.get("username") == "ann" and form.get("password") == "p w"
        elif grant == "authorization_code":
            made = base64.urlsafe_b64encode(hashlib.sha256(form.get("code_verifier", "").encode()).digest()).decode().rstrip("=")
            good = challenges.pop(form.get("code"), None) == (made, form.get("redirect_uri"))
        elif grant == "refresh_token":
            good = form.get("refresh_token") == "again"
        if not good:
            return 400, {"error": "invalid_grant"}
        return 200, {"access_token": grant + "-1", "token_type": "Bearer", "expires_in": 3600, "refresh_token": "again"}

    def socket(self):
        """A WebSocket that sends its messages back, apart from a few that ask for something else."""
        key = self.headers["Sec-WebSocket-Key"] + "258EAFA5-E914-47DA-95CA-C5AB0DC85B11"
        self.send_response(101)
        self.send_header("Upgrade", "websocket")
        self.send_header("Connection", "Upgrade")
        self.send_header("Sec-WebSocket-Accept", base64.b64encode(hashlib.sha1(key.encode()).digest()).decode())
        if "Sec-WebSocket-Protocol" in self.headers:
            self.send_header("Sec-WebSocket-Protocol", self.headers["Sec-WebSocket-Protocol"])
        self.end_headers()
        self.close_connection = True

        def send(kind, data, last=True):
            size = bytes([len(data)]) if len(data) < 126 else b"\x7e" + len(data).to_bytes(2, "big") if len(data) < 65536 else b"\x7f" + len(data).to_bytes(8, "big")
            self.wfile.write(bytes([kind | (128 if last else 0)]) + size + data)

        while True:
            kind, size = self.rfile.read(2)
            size &= 127
            if size > 125:
                size = int.from_bytes(self.rfile.read(2 if size == 126 else 8), "big")
            mask, data = self.rfile.read(4), self.rfile.read(size)
            data = (int.from_bytes(data, "big") ^ int.from_bytes((mask * (size // 4 + 1))[:size], "big")).to_bytes(size, "big")
            kind &= 15
            seen.append("WS %x %s" % (kind, data[:40].decode("latin-1")))
            if kind == 8:
                return send(8, data)
            if kind == 10:
                send(1, b"pong " + data)
            elif data == b"headers":
                send(1, json.dumps({"path": self.path, **self.headers}).encode())
            elif data == b"ping":
                send(9, b"p1")
            elif data == b"bytes":
                send(2, bytes(range(20)))
            elif data == b"parts":
                send(1, b"one ", False)
                send(0, b"two")
            elif data == b"bye":
                return send(8, (4001).to_bytes(2, "big") + b"done")
            elif data == b"drop":
                return
            elif data == b"wrong":
                send(3, b"")
            else:
                send(kind, data)

    def do_CONNECT(self):
        """A proxy whose every address leads to the encrypted port."""
        seen.append("CONNECT %s %s" % (self.path, self.headers.get("Proxy-Authorization")))
        self.close_connection = True
        if "refuse" in self.path:
            return self.send_error(407)
        self.send_response(200)
        self.end_headers()
        with socket.create_connection(("127.0.0.1", 8766)) as there:
            def carry(a, b):
                try:
                    while data := a.recv(65536):
                        b.sendall(data)
                    b.shutdown(socket.SHUT_WR)
                except OSError:
                    pass
            back = threading.Thread(target=carry, args=(there, self.connection))
            back.start()
            carry(self.connection, there)
            back.join()

    def events(self):
        """A stream of events: three that end, two that don't end, or one that breaks off."""
        self.send_response(200)
        self.send_header("Content-Type", "text/event-stream; charset=utf-8")
        self.send_header("Transfer-Encoding", "chunked")
        self.end_headers()
        self.close_connection = True

        def send(data):
            self.wfile.write(b"%x\r\n%s\r\n" % (len(data), data))

        try:
            send(b": hello\n\nid: 1\ndata: {\"n\": 1}\n\nda")
            time.sleep(.2)
            send("ta: é\r\ndata: two\r\n\r\n".encode())
            if self.path == "/events/broken":
                return
            while self.path == "/events/forever":
                time.sleep(.2)
                send(b":\n")
            send(b"event: done\ndata: [DONE]\n\n")
            self.wfile.write(b"0\r\n\r\n")
        except OSError:
            seen.append("STREAM closed")

    def answer(self):
        global flaky_hits
        # A client that uses this server as its proxy asks for a whole address.
        if self.path.startswith("http://"):
            host, _, path = self.path[7:].partition("/")
            seen.append("PROXY %s %s" % (host, self.headers.get("Proxy-Authorization")))
            self.path = "/" + path
        if self.headers.get("Upgrade") == "websocket" and self.path != "/no":
            return self.socket()
        body = self.rfile.read(int(self.headers.get("Content-Length") or 0)).decode()
        out = json.dumps({"method": self.command, "path": self.path, "headers": dict(self.headers), "body": body}, ensure_ascii=False).encode()
        status, extra = 200, {"Content-Type": "application/json"}
        if self.server.server_port == 8767:
            out = json.dumps({"client": dict(pair[0] for pair in self.connection.getpeercert()["subject"])["commonName"]}).encode()
        if self.path == "/proxied":
            out = json.dumps([line for line in seen if line.startswith(("PROXY", "CONNECT"))]).encode()
        elif self.path != "/seen":
            seen.append(self.command + " " + self.path)
        if self.path == "/seen":
            out = json.dumps(seen[-20:]).encode()
        elif self.path.startswith("/latest"):
            out = {"/latest/same": b"0.0.1\n", "/latest/wrong": b"<html>Sign in</html>"}.get(self.path, b"99.0.0\n")
        elif self.path == "/users":
            out = b'{"users":[{"id":1,"name":"Ada Lovelace","langs":["\xe6\x97\xa5\xe6\x9c\xac\xe8\xaa\x9e","\xc3\xa9"],"admin":true},{"id":2,"name":"Alan Turing","admin":false}],"page":1,"next":null}'
        elif self.path == "/moved":
            status, out, extra["Location"] = 302, b"", "/after"
        elif self.path == "/gzip":
            out, extra["Content-Encoding"] = gzip.compress(out), "gzip"
        elif self.path == "/binary":
            out, extra["Content-Type"] = bytes(range(256)), "image/png"
        elif self.path == "/big":
            out = b"[" + b'"0123456789",' * 300_000 + b"0]"
        elif self.path.startswith("/events"):
            return self.events()
        elif self.path == "/teapot":
            status = 418
        elif self.path in clients:
            out = clients[self.path]
        elif self.path == "/away":
            status, out, extra["Location"] = 302, b"", "https://localhost:8766/there"
        elif self.path == "/login":
            extra["Set-Cookie"] = "sid=c1; Path=/; HttpOnly"
        elif self.path == "/account":
            status = 200 if "sid=c1" in (self.headers.get("Cookie") or "") else 401
        elif self.path == "/flow/login":
            out = b'{"data":{"token":"tok-1"}}'
        elif self.path in ("/flow/items", "/flow/items/7"):
            if self.headers.get("Authorization") != "Bearer tok-1":
                status, out = 401, b'{"error":"who are you"}'
            elif self.path == "/flow/items" and self.command == "POST":
                status, out = 201, b'{"data":{"id":7,"name":"widget"}}'
            else:
                out = b'{"data":{"id":"7","items":[1,2,3],"kind":"widget","empty":""}}'
        elif self.path.startswith("/flow/flaky"):
            flaky_hits[self.path] = flaky_hits.get(self.path, 0) + 1
            if flaky_hits[self.path] == 1:
                status, out = 500, b'{"error":"try again"}'
            else:
                out = b'{"ok":true}'
        elif self.path == "/flow/fail":
            status, out = 500, b'{"error":"nope"}'
        elif self.path == "/digest":
            sent = dict((a, b or c) for a, b, c in re.findall(r'(\w+)=(?:"([^"]*)"|([^\s,]+))', self.headers.get("Authorization") or ""))
            want = md5(":".join([md5("ann:test:p w"), "n1", sent.get("nc", ""), sent.get("cnonce", ""), "auth", md5(self.command + ":/digest")]))
            if sent.get("response") != want:
                status, out, extra["WWW-Authenticate"] = 401, b"no", 'Digest realm="test", nonce="n1", qop="auth"'
        elif self.path.startswith("/oauth/authorize?"):
            asked = dict(urllib.parse.parse_qsl(self.path.split("?")[1]))
            code = "c%d" % len(challenges)
            challenges[code] = asked["code_challenge"], asked["redirect_uri"]
            status, out = 302, b""
            extra["Location"] = asked["redirect_uri"] + "?" + urllib.parse.urlencode({"code": code, "state": asked["state"]})
        elif self.path == "/oauth/token":
            status, out = self.token(dict(urllib.parse.parse_qsl(body)))
            out = json.dumps(out).encode()
        self.send_response(status)
        for name, value in extra.items():
            self.send_header(name, value)
        self.send_header("Content-Length", str(len(out)))
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(out)

    do_GET = do_POST = do_PUT = do_PATCH = do_DELETE = do_HEAD = do_OPTIONS = do_QUERY = answer


def secure():
    """The same on port 8766, encrypted with a certificate that nobody trusts."""
    with tempfile.TemporaryDirectory() as box:
        cert, key = box + "/cert.pem", box + "/key.pem"
        made = subprocess.run(["openssl", "req", "-x509", "-newkey", "rsa:2048", "-nodes", "-keyout", key, "-out", cert, "-days", "2",
                               "-subj", "/CN=localhost", "-addext", "subjectAltName=DNS:localhost"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        if made.returncode:
            return
        context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
        context.load_cert_chain(cert, key)
        if ssl.HAS_TLSv1_3:
            context.minimum_version = ssl.TLSVersion.TLSv1_3
        client(box, cert, key)
    serve(8766, context)


def serve(port, context):
    server = http.server.ThreadingHTTPServer(("127.0.0.1", port), Handler)
    server.socket = context.wrap_socket(server.socket, server_side=True, do_handshake_on_connect=False)
    server.serve_forever()


def client(box, cert, key):
    """The same on port 8767, only for clients with a certificate. The tests get that one from here, in two formats."""
    own, own_key, both = box + "/client.pem", box + "/client.key", box + "/client.p12"
    for words in [["req", "-x509", "-newkey", "rsa:2048", "-keyout", own_key, "-out", own, "-days", "2", "-subj", "/CN=ann", "-passout", "pass:p w"],
                  ["pkcs12", "-export", "-in", own, "-inkey", own_key, "-out", both, "-passin", "pass:p w", "-passout", "pass:p w"]]:
        if subprocess.run(["openssl"] + words, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode:
            return
    context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    context.load_cert_chain(cert, key)
    context.load_verify_locations(own)
    context.verify_mode = ssl.CERT_REQUIRED
    for path in [own, own_key, both]:
        with open(path, "rb") as f:
            clients[path[len(box):]] = f.read()
    threading.Thread(target=serve, args=(8767, context), daemon=True).start()


threading.Thread(target=secure, daemon=True).start()
http.server.ThreadingHTTPServer(("127.0.0.1", 8765), Handler).serve_forever()
