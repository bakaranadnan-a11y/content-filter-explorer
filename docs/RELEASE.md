# Content Filter Explorer v0.2.4 · Experimental

Click **Netify** in the live log to open an explanation and details of the selected hit. The dialog follows the Admin Panel language and includes source, destination, packet count and approximate last-seen time.

The explanation covers the `netify-block` connection label and the limits of app and domain attribution. It also explains why packets in both directions may appear. A Netify hit alone does not establish that a website is malicious.

Update an unchanged 0.2.3 installation from the working copy with `sh flint4.sh update-check ROUTER` and `sh flint4.sh update ROUTER`. The updater verifies installed files, checks its backup and restores the previous files if replacement fails. Reload the panel without cache after updating.

Existing `fce023` service and RPC paths are retained for compatibility. The interface and snapshot RPC report 0.2.4.

The maintainer confirmed a successful 0.2.3 to 0.2.4 update on a Flint 4. A separate on-device check of the new dialog remains pending. Offline tests cover both UI languages, preflight, integrity checks, repeated installation and automatic restoration after a simulated write failure. Local browser launch was blocked in the development environment. See the [installation guide](INSTALL.md) and [changelog](../CHANGELOG.md). The repository screenshots show the earlier 0.2.3 demo.
