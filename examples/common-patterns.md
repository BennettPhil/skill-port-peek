# Common Patterns

## 1. Check if a Specific Port is in Use

```bash
./scripts/run.sh --port 3000
```

Output:
```
PORT   PID    PROCESS         USER
3000   5678   node            phil
```

If nothing is listening on that port:
```
No process listening on port 3000
```

## 2. Filter by Port Range

```bash
./scripts/run.sh --range 8000-9000
```

Output:
```
PORT   PID    PROCESS         USER
8080   3456   java            phil
8443   3456   java            phil
8888   7890   python3         phil
```

## 3. Show Only Ports for a Specific Process

```bash
./scripts/run.sh --process node
```

Output:
```
PORT   PID    PROCESS         USER
3000   5678   node            phil
3001   5679   node            phil
```

## 4. Include UDP Ports

By default only TCP is shown. Add `--udp` to include UDP:

```bash
./scripts/run.sh --udp
```

Output:
```
PROTO  PORT   PID    PROCESS         USER
tcp    80     1234   nginx           root
tcp    443    1234   nginx           root
udp    53     2345   dnsmasq         nobody
udp    5353   6789   mDNSResponder   _mdnsresponder
```

## 5. Quick Check: Is Anything on Port 8080?

```bash
./scripts/run.sh --port 8080 --quiet
```

Exit code 0 if something is listening, exit code 1 if not. No output. Useful in scripts:

```bash
if ./scripts/run.sh --port 8080 --quiet; then
  echo "Port 8080 is taken"
else
  echo "Port 8080 is free"
fi
```
