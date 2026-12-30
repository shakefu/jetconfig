# script/.test/20-mocha.sh — run Mocha integration suite against etcd v3.
# Starts an ephemeral local etcd on 127.0.0.1:2379 if none is already listening.
# requires: node curl
20-mocha() {
  local etcd_pid=""
  local etcd_dir=""

  if [ -z "${JETCONFIG_ETCD:-}" ] && ! curl -sf http://127.0.0.1:2379/health >/dev/null 2>&1; then
    command -v etcd >/dev/null 2>&1 || return $(fail "etcd is not running on 127.0.0.1:2379 and etcd binary is not on PATH")
    etcd_dir="$(mktemp -d "${TMPDIR:-/tmp}/jetconfig-etcd-XXXXXX")"
    info "starting ephemeral etcd in $etcd_dir"
    etcd --data-dir "$etcd_dir" \
      --listen-client-urls http://127.0.0.1:2379 \
      --advertise-client-urls http://127.0.0.1:2379 \
      --listen-peer-urls http://127.0.0.1:2380 \
      >"$etcd_dir/etcd.log" 2>&1 &
    etcd_pid=$!

    local ready=0
    local attempt
    for attempt in $(seq 1 50); do
      if curl -sf http://127.0.0.1:2379/health >/dev/null 2>&1; then
        ready=1
        break
      fi
      sleep 0.2
    done

    if [ "$ready" -ne 1 ]; then
      kill "$etcd_pid" 2>/dev/null || true
      wait "$etcd_pid" 2>/dev/null || true
      rm -rf "$etcd_dir"
      return $(fail "ephemeral etcd failed to become healthy on 127.0.0.1:2379")
    fi
  fi

  info "running mocha test suite"
  local rc=0
  "$REPO_ROOT/node_modules/.bin/mocha" --timeout 15000 --exit "$REPO_ROOT/test/index.js" "$@" || rc=$?

  if [ -n "$etcd_pid" ]; then
    kill "$etcd_pid" 2>/dev/null || true
    wait "$etcd_pid" 2>/dev/null || true
    rm -rf "$etcd_dir"
  fi

  if [ "$rc" -ne 0 ]; then
    return $(fail "mocha exited with status $rc")
  fi
}
