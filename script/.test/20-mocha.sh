# script/.test/20-mocha.sh — run Mocha integration suite against etcd v3.
# Only run against the etcd process started here.
# requires: node curl etcd
20-mocha() {
  if [ -n "${JETCONFIG_ETCD:-}" ]; then
    return $(fail "JETCONFIG_ETCD is set, refusing to run tests")
  fi
  if ! node -e 'require("net").createServer()
    .on("error", () => process.exit(1))
    .listen(2379, "127.0.0.1", function () { this.close() })'; then
    return $(fail "cannot bind 127.0.0.1:2379, refusing to use an existing server")
  fi

  local etcd_pid etcd_dir
  etcd_dir="$(mktemp -d "${TMPDIR:-/tmp}/jetconfig-etcd-XXXXXX")"
  info "starting ephemeral etcd in $etcd_dir"
  # ETCD_CONFIG_FILE overrides even explicit flags. Inherit no server settings.
  env -i PATH="$PATH" etcd --data-dir "$etcd_dir" \
    --listen-client-urls http://127.0.0.1:2379 \
    --advertise-client-urls http://127.0.0.1:2379 \
    --listen-peer-urls http://127.0.0.1:2380 \
    >"$etcd_dir/etcd.log" 2>&1 &
  etcd_pid=$!

  local ready=0
  local attempt
  for attempt in $(seq 1 50); do
    # A competing listener could have won the race after the bind check.
    kill -0 "$etcd_pid" 2>/dev/null || break
    if grep -q 'ready to serve client requests' "$etcd_dir/etcd.log" &&
      curl --noproxy '*' -sf http://127.0.0.1:2379/health >/dev/null 2>&1; then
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
