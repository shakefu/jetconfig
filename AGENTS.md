# jetconfig

etcd v3 gRPC-backed configuration library and CLI for Node.js (`>=20.19`) with namespacing, inheritance, in-process/filesystem caching, and live watch updates.

## Layout

- `index.js`, `config.js`, `log.js` — public `Config` / `FileCache` API, inheritance, cache, and watcher handling.
- `etcd3-client.js`, `etcd3-ops.js`, `etcd3-worker.js` — `node-etcd`-shaped adapter over `etcd3`; synchronous `*Sync` calls dispatch gRPC work to `etcd3-worker.js` and block the main thread via `SharedArrayBuffer` + `Atomics.wait` (never re-introduce `deasync`).
- `cli.js` — `jetconfig` CLI (`dump`, `list`, `clear`, `load`, `get`, `set`).
- `test/index.js` — Mocha + Chai integration suite against a live etcd v3 server (`test/ssl/` holds static test certs/keys excluded from `detect-private-key`).
- `script/` — `scripts-to-rule-them-all` harness and drop-ins (`script/.setup/20-npm.sh`, `script/.test/10-lint.sh`, `script/.test/20-mocha.sh`).
- `.common-repo.yaml`, `.common-repo/` — `common-repo` manifest and `cog.toml` pre-bump fragment (`semantic-release`, `mise`, `renovate`).

## Required

- Install git hooks with `prek install` (`pre-commit` + `commit-msg`); all commits and PR titles must follow Conventional Commits (`cog.toml` drives releases on `main`).
- Never hand-edit `common-repo`-managed files without updating `.common-repo.yaml` / `.common-repo/*` and verifying `common-repo validate && common-repo diff` exits 0 (`CI / Validate` enforces zero drift).
- Keep `package.json` `"files"` accurate whenever runtime `.js` files are added or renamed (`npm pack --dry-run` verifies the published tarball).
- `test/index.js` refuses to run if `JETCONFIG_ETCD` is set in the environment (safety guard against wiping non-local clusters) and clears `/jetconfig/` on `127.0.0.1:2379` in `after()`.
- Watched `Etcd3Watcher` streams open asynchronously (`_watcher._watcher` is `null` until the gRPC watch resolves); wait for stream readiness in tests before issuing synchronous `*Sync` writes.

```bash
script/setup      # mise install --locked && npm ci
script/lint       # ESLint (80-col CommonJS rules in eslint.config.js)
script/test       # lint + Mocha (spawns ephemeral etcd on :2379 and refuses an occupied port)
```

## Key libraries

- `etcd3` (`^1.1.2`) — etcd v3 gRPC client used on both the main thread (async/watchers) and `etcd3-worker.js` (blocking calls).
- `lodash`, `fs-extra`, `minimist` — object/key manipulation, JSON file cache I/O, and CLI flag parsing.

## Maintaining this index

- Update the affected `AGENTS.md` files in the same change when paths,
  responsibilities, commands, dependencies, or conventions change.
- Keep indexes brief: record semantic entry points and non-obvious
  constraints; link to existing documentation instead of duplicating it.
- Add a directory index only when it provides useful navigation beyond its
  parent; omit generated, vendored, and fixture trees.
- Do not add `CLAUDE.md` files; Claude Code reads `AGENTS.md` natively, and
  a `CLAUDE.md` anywhere in the tree stops every `AGENTS.md` from loading.
