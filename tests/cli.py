"""Uses the app from a terminal, beside tests/server.py and tests/grpc. Usage: cli.py APP"""
import atexit
import concurrent.futures
import http.client
import os
import socket
import subprocess
import sys
import tempfile
import threading
import time

home = tempfile.mkdtemp()
box = os.path.join(home, "Transfuse")
other = os.path.join(home, "repo", "api")
env = dict(os.environ, HOME=home, USERPROFILE=home)
# It has to work without a screen.
for name in ["DISPLAY", "WAYLAND_DISPLAY"]:
    env.pop(name, None)


def put(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", newline="", encoding="utf-8") as f:
        f.write(text)


def run(*words, cwd=home):
    p = subprocess.run([os.path.abspath(sys.argv[1]), *words], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE, env=env, cwd=cwd, timeout=60)
    return p.returncode, p.stdout.decode(), p.stderr.decode()


put(box + "/Local.env", "host=localhost:8765\napi_token=s3cret\n")
put(box + "/Bad.env", "host=localhost:1\n")
put(box + "/.environment", "Local\n")
put(box + "/Shop/1 Sign in.http", "GET {{host}}/users\n# @set who = users[1].name\n\n")
put(box + "/Shop/2 é.http", "GET {{host}}/x?who={{who}}\nX-T: {{api_token}}\n\n")
put(box + "/Shop.http", "GET {{host}}/teapot\n\n")
put(box + "/Odd/Host.http", "GET {{api_token}}.invalid/\n\n")
put(box + "/Odd/In.http", "GET {{host}}/users\n# @set no = data.token\n\n")
put(box + "/Odd/Name.http", "GET {{nope}}/\n\n")
put(box + "/Odd/Oauth.http", "GET {{host}}/x\nAuthorization: OAuth2 grant=authorization_code token_url=localhost:8765/oauth/token auth_url=http://localhost:8765/oauth/authorize client_id=me\n\n")
put(box + "/Checks/Bad.http", "GET {{host}}/users\n# @check users[0].name is Bob\n# @check header Content-Type contains {{api_token}}\n\n")
put(box + "/Checks/Good.http", "GET {{host}}/teapot\n# @check status is 418\n# @check headers.Host is {{host}}\n\n")
put(box + "/Checks/Stream.http", "GET {{host}}/events\n# @check body contains [DONE]\n\n")
put(box + "/Rows/Get.http", "GET {{host}}/{{path}}\n\n")

for words in [["--help"], ["-h"], ["run", "Shop", "--help"]]:
    code, out, err = run(*words)
    assert code == 0 and "transfuse run NAME" in out and not err, (words, out, err)
for words in [["rnu"], ["run"], ["run", "Nope"], ["run", "Shop", "Rows"], ["run", "Shop", "--nope"], ["run", "Shop", "--env"], ["run", "Shop", "--env", "Nope"],
              ["run", "Shop", "--data", "nope.csv"], ["run", "Shop", "--dir", "nope"]]:
    code, out, err = run(*words)
    assert code == 2 and not out and "transfuse --help" in err, (words, code, out, err)

code, out, err = run("run", "shop/")
lines = out.splitlines()
assert code == 0 and not err and len(lines) == 3, out + err
assert lines[0].startswith("ok    200  GET  Shop/1 Sign in  ") and lines[1].startswith("ok    200  GET  Shop/2 é  ") and lines[2] == "2 requests, 0 failed. Environment: Local", out
code, out, err = run("run", "Shop")
assert code == 1 and out.startswith("FAIL  418  GET  Shop  ") and "1 request, 1 failed" in out, out
code, out, err = run("run", "Shop/", "--env=bad")
assert code == 1 and out.count("FAIL  ---") == 2 and "{{who}} has no value" in out and "Environment: Bad" in out, out
code, out, err = run("run", "Odd")
assert code == 1 and out.count("FAIL") == 4 and "s3cret" not in out + err and "(hidden)" in out, out
assert "FAIL  200  GET  Odd/In" in out and "{{no}} wasn't saved" in out and "{{nope}} has no value" in out and "needs a sign-in in the browser" in out, out

code, out, err = run("run", "Checks")
lines = out.splitlines()
assert code == 1 and lines[0].startswith("FAIL  200  GET  Checks/Bad") and "Check failed: users[0].name is Bob. It is Ada Lovelace." in out and "s3cret" not in out, out
assert lines[1].startswith("ok    418  GET  Checks/Good") and lines[1].endswith("  2 checks passed") and lines[2].startswith("ok    200") and lines[2].endswith("  1 check passed"), out

# gRPC, with the servers of tests/grpc. Go builds these first.
end = time.time() + 90
for port in (8771, 8774):
    while True:
        try:
            socket.create_connection(("127.0.0.1", port), 2).close()
            break
        except OSError:
            assert time.time() < end, "tests/grpc isn't running"
            time.sleep(0.2)
orders = "grpc://127.0.0.1:8771/shop.Orders"
proto = os.path.join(os.path.dirname(os.path.abspath(__file__)), "grpc", "shop.proto")
put(box + "/Rpc/1 Add.http", "POST " + orders + "/Add\n# @set sum = n\n# @check n is 42\n\n[{\"n\": 40}, {\"n\": 2}]")
put(box + "/Rpc/2 Count.http", "POST " + orders + "/Count\n\n{\"n\": 3}")
put(box + "/Rpc/3 Web.http", "GET {{host}}/x?sum={{sum}}\n\n")
put(box + "/Rpc/4 Proto.http", "POST grpc://127.0.0.1:8774/shop.Orders/Fail\n# @proto " + proto + "\n\n{}")
code, out, err = run("run", "Rpc")
lines = out.splitlines()
assert code == 0 and not err and len(lines) == 5, out + err
assert lines[0].startswith("ok    0 OK  gRPC  Rpc/1 Add  ") and lines[0].endswith("  1 check passed") and lines[1].startswith("ok    0 OK  gRPC  Rpc/2 Count  "), out
assert lines[2].startswith("ok    200  GET  Rpc/3 Web  ") and lines[3].startswith("ok    0 OK  gRPC  Rpc/4 Proto  "), out
put(box + "/Bad rpc/1 Fail.http", "POST " + orders + "/Fail\n\n{\"n\": 5}")
put(box + "/Bad rpc/2 None.http", "POST grpc://127.0.0.1:8771\n\n")
put(box + "/Bad rpc/3 Gone.http", "POST grpc://127.0.0.1:9/a.B/C\n\n")
code, out, err = run("run", "Bad rpc")
lines = out.splitlines()
assert code == 1 and lines[0].startswith("FAIL  5 NOT_FOUND  gRPC  Bad rpc/1 Fail  ") and "no order" not in out, out
assert lines[1].startswith("FAIL  ---  gRPC  ") and "The address has no method" in lines[1] and "refused the connection" in lines[2] and lines[3].startswith("3 requests, 3 failed"), out

put(box + "/Bad rpc.http", "POST " + orders + "/Nope\n\n")
assert "Choose one in the Message tab." in run("run", "Bad rpc")[1]
put(home + "/d.csv", '\ufeffpath\r\nusers\r\nteapot\r\n"a,b"\r\n')
code, out, err = run("run", "Rows", "--data", "d.csv")
lines = out.splitlines()
assert code == 1 and lines[0].startswith("ok    row 1  200  GET  Rows/Get") and lines[1].startswith("FAIL  row 2  418") and lines[2].startswith("ok    row 3  200"), out
assert lines[3] == "3 requests for 3 rows, 1 failed. Environment: Local", out

# Flows are files in Flows/: they say the order, retry, skip, loop and cleanup.
put(box + "/Chain/1 Login.http", "GET {{host}}/flow/login\n# @set token = data.token\n# @check status is 200\n# @check data.token is a string\n\n")
put(box + "/Chain/2 Make.http", "POST {{host}}/flow/items\nAuthorization: Bearer {{token}}\n# @set id = data.id\n# @check status is 201\n# @check data.id is one of 6, 7\n# @check data.id above 0\n# @check data.id is a number\n\n")
put(box + "/Chain/3 Read.http", "GET {{host}}/flow/items/{{id}}\nAuthorization: Bearer {{token}}\n# @check status is 200\n# @check data.items has 3 items\n# @check data.kind is one of widget, gadget\n# @check data.kind does not contain z\n# @check data.empty is empty\n# @check data.id is a string\n\n")
put(box + "/Chain/0 Clean.http", "GET {{host}}/flow/items/7\nAuthorization: Bearer {{token}}\n# @check status is 200\n\n")
put(box + "/Flows/Chain.flow", "# the end-to-end flow\nChain/0 Clean cleanup\nChain/1 Login\nChain/2 Make retry 2 every 20ms\nChain/3 Read\n")
code, out, err = run("run", "Flows/Chain")
lines = out.splitlines()
assert code == 0 and not err and len(lines) == 5, out + err
assert lines[0].startswith("ok    200  GET  Chain/1 Login  ") and lines[1].startswith("ok    201  POST  Chain/2 Make  "), out
assert lines[2].startswith("ok    200  GET  Chain/3 Read  ") and lines[3].startswith("ok    200  GET  Chain/0 Clean  "), out
assert lines[4] == "4 requests, 0 failed. Environment: Local", out

put(box + "/Fail/1 Bad.http", "GET {{host}}/flow/fail\n# @check status is 200\n\n")
put(box + "/Fail/2 Next.http", "GET {{host}}/teapot\n\n")
put(box + "/Fail/3 Clean.http", "GET {{host}}/teapot\n# @check status is 418\n\n")
put(box + "/Flows/Fail.flow", "Fail/3 Clean cleanup\nFail/1 Bad\nFail/2 Next\n")
code, out, err = run("run", "Flows/Fail")
lines = out.splitlines()
assert code == 1 and lines[0].startswith("FAIL  500  GET  Fail/1 Bad") and lines[1].startswith("skip  ---  GET  Fail/2 Next  stopped after a failure"), out + err
assert lines[2].startswith("ok    418  GET  Fail/3 Clean") and "3 requests, 1 failed, 1 skipped" in lines[3], out

put(box + "/Retry/Flaky.http", "GET {{host}}/flow/flaky/a\n# @check status is 200\n\n")
put(box + "/Retry/Other.http", "GET {{host}}/flow/flaky/b\n# @check status is 200\n\n")
put(box + "/Retry/Third.http", "GET {{host}}/flow/flaky/c\n# @check status is 200\n\n")
put(box + "/Flows/Retry.flow", "Retry/Flaky retry 2 every 20ms\n")
code, out, err = run("run", "Flows/Retry")
lines = out.splitlines()
assert code == 0 and lines[0].startswith("ok    200  GET  Retry/Flaky  ") and "(2 tries)" in lines[0] and lines[1].startswith("1 request, 0 failed"), out + err
# A retry only for another status does not try again.
put(box + "/Flows/RetryIf.flow", "Retry/Other retry 2 every 20ms if status is 503\n")
code, out, err = run("run", "Flows/RetryIf")
assert code == 1 and "(2 tries)" not in out and "1 request, 1 failed" in out, out + err
# A retry that matches the failed reply tries again.
put(box + "/Flows/RetryIf2.flow", "Retry/Third retry 2 every 20ms if status is 500\n")
code, out, err = run("run", "Flows/RetryIf2")
assert code == 0 and "(2 tries)" in out and "1 request, 0 failed" in out, out + err

put(box + "/SkipIf/One.http", "GET {{host}}/teapot\n# @check status is 418\n\n")
put(box + "/Flows/SkipIf.flow", "SkipIf/One skip if env host contains localhost\n")
code, out, err = run("run", "Flows/SkipIf")
lines = out.splitlines()
assert code == 0 and lines[0].startswith("skip  ---  GET  SkipIf/One  ") and "1 request, 0 failed, 1 skipped" in lines[1], out + err

put(box + "/Loop/Ping.http", "GET {{host}}/users\n# @check status is 200\n\n")
put(box + "/Loop/Again.http", "GET {{host}}/users\n# @check status is 200\n\n")
put(box + "/Flows/Loop.flow", "Loop/Ping loop 2\nloop 2\n  Loop/Again\nend\n")
code, out, err = run("run", "Flows/Loop")
lines = out.splitlines()
assert code == 0 and len(lines) == 5, out + err
assert lines[0].startswith("ok    200  GET  Loop/Ping (1/2)  ") and lines[1].startswith("ok    200  GET  Loop/Ping (2/2)  "), out
assert lines[2].startswith("ok    200  GET  Loop/Again (1/2)  ") and lines[3].startswith("ok    200  GET  Loop/Again (2/2)  "), out
assert lines[4].startswith("4 requests, 0 failed"), out

put(box + "/Iter/One.http", "GET {{host}}/teapot\n# @check status is 418\n\n")
code, out, err = run("run", "Iter", "--iterations", "2")
lines = out.splitlines()
assert code == 0 and lines[0].startswith("ok    iteration 1  418  GET  Iter/One") and lines[1].startswith("ok    iteration 2  418  GET  Iter/One"), out + err
assert lines[2] == "2 requests for 2 iterations, 0 failed. Environment: Local", out

xml = os.path.join(home, "out.xml")
js = os.path.join(home, "out.json")
code, out, err = run("run", "Flows/Chain", "--report", xml)
assert code == 0 and "Report saved" in out and 'tests="4"' in open(xml).read() and 'failures="0"' in open(xml).read(), out + err
assert "tok-1" not in open(xml).read()
code, out, err = run("run", "Flows/Fail", "--report", js)
assert code == 1 and '"failed": 1' in open(js).read() and '"skipped": 1' in open(js).read() and "tok-1" not in open(js).read(), out + err
for words in [["run", "Flows/Chain", "--report", "x.txt"], ["run", "Flows/Chain", "--iterations", "0"], ["run", "Flows/Chain", "--iterations", "2", "--data", "d.csv"], ["run", "Flows/Chain", "--delay", "soon"], ["run", "Flows/Chain", "--stop-on-failure"]]:
    code, out, err = run(*words)
    assert code == 2 and not out and "transfuse --help" in err, (words, code, out, err)

put(box + "/BadFlow/1 A.http", "GET {{host}}/users\n\n")
put(box + "/Flows/Bad.flow", "BadFlow/1 A\nNope\n")
code, out, err = run("run", "Flows/Bad")
assert code == 2 and not out and "Line 2 of Bad" in err and "Nope" in err, (code, out, err)
put(box + "/Flows/Open.flow", "loop 2\nBadFlow/1 A\n")
code, out, err = run("run", "Flows/Open")
assert code == 2 and "no `end`" in err, (code, out, err)
put(box + "/Flows/Wink.flow", "BadFlow/1 A wink\n")
code, out, err = run("run", "Flows/Wink")
assert code == 2 and "wink" in err, (code, out, err)

# A folder that came with a Git repository, without ~/Transfuse.
put(other + "/In/Get.http", "GET http://localhost:8765/users\n\n")
code, out, err = run("run", "In", "--dir", "api", cwd=home + "/repo")
assert code == 0 and "1 request, 0 failed. No environment was used." in out, out + err
assert os.listdir(other) == ["In"]
# It neither looks for updates nor keeps anything.
assert not [f for f in os.listdir(box) if f in (".updates", ".sent", ".history", ".tokens")]
# A mock server, with an example, a request without one, and clients that behave badly.
put(box + "/Mock/List.http", "GET {{host}}/users\n# @example 200\n# | [1, \"é\"]\n\n")
put(box + "/Mock/Big.http", "GET {{host}}/big\n# @example 200 text/plain\n# | " + "x" * 3_000_000 + "\n\n")
put(box + "/Mock/Add.http", "POST {{host}}/users\n# @example 201\n# | {}\n\n")
put(box + "/Mock/None.http", "GET {{host}}/none\n\n")
for words in [["mock"], ["mock", "Nope"], ["mock", "Shop", "--data", "x"], ["mock", "Mock", "--port", "0"], ["mock", "Mock", "--port", "8765"]]:
    code, out, err = run(*words)
    assert code == 2 and not out and "transfuse --help" in err, (words, code, out, err)
p = subprocess.Popen([os.path.abspath(sys.argv[1]), "mock", "mock/", "--port", "4123"], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, env=env, cwd=home)
atexit.register(p.kill)
assert b"http://localhost:4123" in p.stdout.readline()


def ask(method, path, body=None, headers={}):
    c = http.client.HTTPConnection("127.0.0.1", 4123, timeout=10)
    c.request(method, path, body, headers, encode_chunked="Transfer-Encoding" in headers)
    r = c.getresponse()
    return r.status, r.read(), r


silent = [socket.create_connection(("127.0.0.1", 4123)) for _ in range(5)]
status, body, r = ask("GET", "/users?x=1", headers={"Origin": "http://localhost:3000"})
assert (status, body) == (200, '[1, "é"]'.encode()) and r.getheader("Content-Type") == "application/json" and r.getheader("Access-Control-Allow-Origin") == "http://localhost:3000"
assert p.stdout.readline().decode().split() == ["200", "GET", "/users?x=1", "Mock/List"]
# The server waits when nobody reads its lines, and a pipe on Windows holds only a few of them.
threading.Thread(target=p.stdout.read, daemon=True).start()
assert ask("GET", "/users", headers={"Origin": "https://evil.test"})[2].getheader("Access-Control-Allow-Origin") is None
assert ask("GET", "/users", headers={"Host": "evil.test"})[0] == 403
assert len(ask("GET", "/big")[1]) == 3_000_000
assert ask("POST", "/users", b"y" * 2_000_000)[:2] == (201, b"{}")
assert ask("POST", "/users", iter([b"a" * 70_000, b"b" * 10]), {"Transfer-Encoding": "chunked"})[:2] == (201, b"{}")
assert ask("GET", "/none")[0] == 501 and ask("GET", "/nope")[0] == 404 and ask("HEAD", "/users")[:2] == (200, b"")
with concurrent.futures.ThreadPoolExecutor(20) as many:
    assert all(x[0] == 200 for x in many.map(lambda _: ask("GET", "/users"), range(200)))
put(box + "/Mock/None.http", "GET {{host}}/none\n# @example 200\n# | new\n\n")
time.sleep(0.6)
assert ask("GET", "/none")[:2] == (200, b"new")
p.kill()

# Settings can name another folder, and a time limit that the server is too slow for.
silent_server = socket.create_server(("127.0.0.1", 0))
team = os.path.join(home, "team é")
put(team + "/Ours/Slow.http", f"GET 127.0.0.1:{silent_server.getsockname()[1]}/\n\n")
put(team + "/.view", "limit 10\n")
put(box + "/.folder", team + "\n")
began = time.time()
code, out, err = run("run", "Ours")
assert code == 1 and "time limit" in out + err and 9 < time.time() - began < 20, (code, out, err)
os.remove(box + "/.folder")
assert run("run", "Ours")[0] == 2
print("RESULT cli worked", flush=True)
