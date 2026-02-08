#!/usr/bin/env bash
set -euo pipefail

# port-peek: show listening ports with process details
# Works on macOS (lsof) and Linux (ss)

PORT=""
RANGE_LOW=""
RANGE_HIGH=""
PROCESS_FILTER=""
INCLUDE_UDP=false
OUTPUT_FORMAT="table"
QUIET=false

usage() {
  cat <<'EOF'
Usage: port-peek [OPTIONS]

Show listening ports on localhost with process details.

Options:
  --port <N>         Show only the specified port
  --range <N-M>      Show ports in the given range
  --process <name>   Filter by process name (substring match)
  --udp              Include UDP ports (TCP only by default)
  --json             Output as JSON array
  --csv              Output as CSV
  --quiet            No output, exit code only (0=found, 1=not found)
  --help             Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --port)
      PORT="$2"
      if ! [[ "$PORT" =~ ^[0-9]+$ ]] || [ "$PORT" -lt 1 ] || [ "$PORT" -gt 65535 ]; then
        echo "Error: invalid port '$PORT' (must be 1-65535)" >&2
        exit 1
      fi
      shift 2
      ;;
    --range)
      IFS='-' read -r RANGE_LOW RANGE_HIGH <<< "$2"
      if ! [[ "$RANGE_LOW" =~ ^[0-9]+$ ]] || ! [[ "$RANGE_HIGH" =~ ^[0-9]+$ ]]; then
        echo "Error: invalid range '$2' (use N-M format)" >&2
        exit 1
      fi
      shift 2
      ;;
    --process)
      PROCESS_FILTER="$2"
      shift 2
      ;;
    --udp)
      INCLUDE_UDP=true
      shift
      ;;
    --json)
      OUTPUT_FORMAT="json"
      shift
      ;;
    --csv)
      OUTPUT_FORMAT="csv"
      shift
      ;;
    --quiet)
      QUIET=true
      shift
      ;;
    --help)
      usage
      exit 0
      ;;
    *)
      echo "Error: unknown option '$1'" >&2
      usage >&2
      exit 1
      ;;
  esac
done

# Detect OS and gather port data
gather_ports() {
  local os_type
  os_type="$(uname -s)"

  case "$os_type" in
    Darwin)
      gather_ports_macos
      ;;
    Linux)
      gather_ports_linux
      ;;
    *)
      echo "Error: unsupported OS '$os_type'" >&2
      exit 1
      ;;
  esac
}

gather_ports_macos() {
  local lsof_flags="-iTCP -sTCP:LISTEN -nP"
  if $INCLUDE_UDP; then
    lsof_flags="-iTCP -sTCP:LISTEN -iUDP -nP"
  fi

  # shellcheck disable=SC2086
  lsof $lsof_flags 2>/dev/null | tail -n +2 | while IFS= read -r line; do
    local process pid user proto_port proto port
    process=$(echo "$line" | awk '{print $1}')
    pid=$(echo "$line" | awk '{print $2}')
    user=$(echo "$line" | awk '{print $3}')
    proto_port=$(echo "$line" | awk '{print $9}')
    proto=$(echo "$line" | awk '{print $8}')

    # Extract port from address like *:3000 or 127.0.0.1:80
    port="${proto_port##*:}"

    # Normalize protocol
    if echo "$proto" | grep -qi "UDP"; then
      proto="udp"
    else
      proto="tcp"
    fi

    echo "${proto}|${port}|${pid}|${process}|${user}"
  done | sort -t'|' -k2 -n | uniq
}

gather_ports_linux() {
  local ss_flags="-tlnp"
  if $INCLUDE_UDP; then
    ss_flags="-tulnp"
  fi

  ss $ss_flags 2>/dev/null | tail -n +2 | while IFS= read -r line; do
    local proto local_addr port pid_info pid process user
    proto=$(echo "$line" | awk '{print $1}')
    local_addr=$(echo "$line" | awk '{print $4}')
    port="${local_addr##*:}"
    pid_info=$(echo "$line" | awk '{print $6}')

    # Extract PID and process from users:(("node",pid=1234,fd=12))
    if [[ "$pid_info" =~ pid=([0-9]+) ]]; then
      pid="${BASH_REMATCH[1]}"
    else
      pid="-"
    fi

    if [[ "$pid_info" =~ \"([^\"]+)\" ]]; then
      process="${BASH_REMATCH[1]}"
    else
      process="-"
    fi

    # Get user from PID
    if [ "$pid" != "-" ] && command -v ps &>/dev/null; then
      user=$(ps -o user= -p "$pid" 2>/dev/null || echo "-")
    else
      user="-"
    fi

    echo "${proto}|${port}|${pid}|${process}|${user}"
  done | sort -t'|' -k2 -n | uniq
}

# Apply filters
apply_filters() {
  while IFS='|' read -r proto port pid process user; do
    # Port filter
    if [ -n "$PORT" ] && [ "$port" != "$PORT" ]; then
      continue
    fi

    # Range filter
    if [ -n "$RANGE_LOW" ] && [ -n "$RANGE_HIGH" ]; then
      if [ "$port" -lt "$RANGE_LOW" ] || [ "$port" -gt "$RANGE_HIGH" ]; then
        continue
      fi
    fi

    # Process filter
    if [ -n "$PROCESS_FILTER" ]; then
      if ! echo "$process" | grep -qi "$PROCESS_FILTER"; then
        continue
      fi
    fi

    echo "${proto}|${port}|${pid}|${process}|${user}"
  done
}

# Format output
format_output() {
  local lines
  lines=$(cat)

  if [ -z "$lines" ]; then
    if $QUIET; then
      exit 1
    fi
    if [ -n "$PORT" ]; then
      echo "No process listening on port $PORT"
    else
      echo "No listening ports found"
    fi
    exit 0
  fi

  if $QUIET; then
    exit 0
  fi

  case "$OUTPUT_FORMAT" in
    json)
      echo "["
      local first=true
      while IFS='|' read -r proto port pid process user; do
        if $first; then
          first=false
        else
          echo ","
        fi
        printf '  {"proto": "%s", "port": %s, "pid": %s, "process": "%s", "user": "%s"}' \
          "$proto" "$port" "${pid:--1}" "$process" "$user"
      done <<< "$lines"
      echo ""
      echo "]"
      ;;
    csv)
      echo "proto,port,pid,process,user"
      while IFS='|' read -r proto port pid process user; do
        echo "${proto},${port},${pid},${process},${user}"
      done <<< "$lines"
      ;;
    table)
      # Check if we need proto column (UDP included)
      if $INCLUDE_UDP; then
        printf "%-6s %-6s %-6s %-15s %s\n" "PROTO" "PORT" "PID" "PROCESS" "USER"
        while IFS='|' read -r proto port pid process user; do
          printf "%-6s %-6s %-6s %-15s %s\n" "$proto" "$port" "$pid" "$process" "$user"
        done <<< "$lines"
      else
        printf "%-6s %-6s %-15s %s\n" "PORT" "PID" "PROCESS" "USER"
        while IFS='|' read -r proto port pid process user; do
          printf "%-6s %-6s %-15s %s\n" "$port" "$pid" "$process" "$user"
        done <<< "$lines"
      fi
      ;;
  esac
}

# Main pipeline
gather_ports | apply_filters | format_output
