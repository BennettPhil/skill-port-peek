# port-peek

Shows listening ports on localhost with process details. Works on both macOS and Linux.

## Quick Start

```bash
./scripts/run.sh
```

```
PORT   PID    PROCESS         USER
80     1234   nginx           root
3000   5678   node            phil
5432   9012   postgres        postgres
```

## Check a Specific Port

```bash
./scripts/run.sh --port 3000
```

## JSON Output

```bash
./scripts/run.sh --json
```

## Prerequisites

- macOS or Linux
- No extra dependencies (`lsof` on Mac, `ss` on Linux)

## More Examples

See `examples/` for detailed usage patterns.
