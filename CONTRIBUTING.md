# Contributing

Small changes with a reproducible test case are welcome. Please keep examples synthetic. For a different firmware, describe its model and revision first. Do not remove the compatibility checks to make a test pass.

## Offline tests

You need a POSIX shell, Python 3, Lua and luac, Node.js 18 or later, and shasum or sha256sum. No router, SSH account or root privileges are required.

```sh
sh tests/run.sh
```

The simulator redirects router paths into a disposable directory and supplies fake nftables, UCI, DNS and service responses. It checks refusal cases, a staged copy failure, the install/start/stop/remove cycle, retention and drift detection. The UI test exercises application logic against a small simulated DOM in two locales.

Optional browser check with Playwright and its Chromium browser available locally, from the project root:

```sh
node tests/browser.cjs
```

Set `CHROME_BIN` to an existing Chromium-family executable if needed. The test only opens the local demo. Manual checks are listed in [the release checklist](docs/RELEASE.md).

After intentionally changing the router payload, review the diff and regenerate the checksum file before testing.

```sh
sh tools/manifest.sh > router/manifest
sh tests/run.sh
```

For version changes, update VERSION, the version strings in both RPC and UI code, the demo, tests and docs. Review the on-router paths and removal behavior as a set. No test should need a live router or secrets in CI.
