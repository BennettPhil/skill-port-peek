# Basic Example

> See what ports are in use on localhost and which processes own them.

## Run It

```bash
./scripts/run.sh
```

## Output

```
PORT   PID    PROCESS         USER
80     1234   nginx           root
443    1234   nginx           root
3000   5678   node            phil
5432   9012   postgres        postgres
8080   3456   java            phil
```

The output shows every listening TCP port, the PID of the process, the process name, and the user running it. Sorted by port number.

## What Just Happened

`port-peek` detected your OS (macOS or Linux), used the appropriate system tool (`lsof` on Mac, `ss` on Linux), and formatted a clean table of all listening TCP ports.

## Next Steps

- Filter by port range: see [Common Patterns](./common-patterns.md)
- JSON output and other formats: see [Advanced Usage](./advanced-usage.md)
