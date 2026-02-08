---
name: port-peek
description: Shows listening ports on localhost with process details, works on both macOS and Linux
version: 0.1.0
license: Apache-2.0
---

# port-peek

A cross-platform localhost port scanner that shows you what ports are in use and which processes own them. No more remembering whether it's `lsof` or `ss` or `netstat`.

## See It in Action

Start with [examples/basic-example.md](examples/basic-example.md) to see the simplest usage.

## Examples Index

| File | Description |
|------|-------------|
| [basic-example.md](examples/basic-example.md) | List all listening ports with process info |
| [common-patterns.md](examples/common-patterns.md) | Filter by port, range, process name; quiet mode for scripts |
| [advanced-usage.md](examples/advanced-usage.md) | JSON/CSV output, combining filters, piping to jq |
| [edge-cases.md](examples/edge-cases.md) | No ports, permission issues, invalid input handling |

## Instructions

When a user asks about ports, listening processes, or what's running on localhost:

1. Run `./scripts/run.sh` with appropriate flags based on the user's question
2. If they ask about a specific port, use `--port <number>`
3. If they want machine-readable output, use `--json` or `--csv`
4. If checking port availability in a script, use `--quiet`

## Reference

| Flag | Description |
|------|-------------|
| `--port <N>` | Show only the specified port |
| `--range <N-M>` | Show ports in the given range |
| `--process <name>` | Filter by process name (substring match) |
| `--udp` | Include UDP ports (TCP only by default) |
| `--json` | Output as JSON array |
| `--csv` | Output as CSV |
| `--quiet` | No output, exit code only (0=found, 1=not found) |
| `--help` | Show usage |

## Installation

No dependencies beyond standard system tools (`lsof` on macOS, `ss` on Linux). Just run:

```bash
./scripts/run.sh
```
