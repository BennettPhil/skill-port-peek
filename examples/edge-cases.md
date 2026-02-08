# Edge Cases

## No Listening Ports

If nothing is listening (unlikely but possible):

```bash
./scripts/run.sh
```

Output:
```
No listening ports found
```

## Port Not in Use

```bash
./scripts/run.sh --port 99999
```

Output:
```
No process listening on port 99999
```

## Permission Issues

Some ports (especially low-numbered ones) may require root to see the process details:

```bash
./scripts/run.sh
```

Output (without sudo):
```
PORT   PID    PROCESS         USER
80     -      -               -
443    -      -               -
3000   5678   node            phil
```

With sudo:
```bash
sudo ./scripts/run.sh
```

Now all process details are visible.

## Invalid Arguments

```bash
./scripts/run.sh --port abc
```

Output:
```
Error: invalid port 'abc' (must be 1-65535)
```

Exit code: 1
