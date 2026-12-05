import socket, sys, time
code = open(sys.argv[1]).read() if sys.argv[1] != '-' else sys.stdin.read()
s = socket.create_connection(("127.0.0.1", 5593))
s.sendall((code + "\n:b3-done\n").encode())
buf = b""
s.settimeout(int(sys.argv[2]) if len(sys.argv) > 2 else 600)
while True:
    d = s.recv(65536)
    if not d: break
    buf += d
    if b":b3-done" in buf: break
sys.stdout.write(buf.decode(errors="replace"))
