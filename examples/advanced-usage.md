# Advanced Usage

## JSON Output

```bash
./scripts/run.sh --json
```

Output:
```json
[
  {"proto": "tcp", "port": 80, "pid": 1234, "process": "nginx", "user": "root"},
  {"proto": "tcp", "port": 443, "pid": 1234, "process": "nginx", "user": "root"},
  {"proto": "tcp", "port": 3000, "pid": 5678, "process": "node", "user": "phil"}
]
```

## CSV Output

```bash
./scripts/run.sh --csv
```

Output:
```
proto,port,pid,process,user
tcp,80,1234,nginx,root
tcp,443,1234,nginx,root
tcp,3000,5678,node,phil
```

## Combine Filters

```bash
./scripts/run.sh --range 3000-4000 --process node --json
```

Output:
```json
[
  {"proto": "tcp", "port": 3000, "pid": 5678, "process": "node", "user": "phil"}
]
```

## Pipe to Other Tools

Find all ports used by root:
```bash
./scripts/run.sh --json | jq '.[] | select(.user == "root") | .port'
```

Count listening ports:
```bash
./scripts/run.sh --json | jq length
```
