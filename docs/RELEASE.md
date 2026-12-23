# Content Filter Explorer v0.2.4 · Experimental

Click any app name in the live log to search Google for its name in a new tab. The same links are available for apps shown in shared-domain details. If a domain maps to several apps, each app is linked individually. New app names require no description database. The Netify rule links to a “Netify” search.

Searches happen only after a click. Queries contain no device names, IP addresses or DNS names, and links suppress the referrer. A blank app hint has no app link.

Update an unchanged 0.2.3 installation or the known first 0.2.4 build from the working copy with `sh flint4.sh update-check ROUTER` and `sh flint4.sh update ROUTER`. The updater verifies installed files, checks its backup and restores the previous files if replacement fails. Reload the panel without cache after updating.

Existing `fce023` service and RPC paths are retained for compatibility. The interface and snapshot RPC report 0.2.4.

The maintainer confirmed a successful 0.2.3 to 0.2.4 update on a Flint 4. The maintainer also confirmed the corrected app-name-only Google searches on the Flint 4. Offline tests cover both UI languages, preflight, integrity checks, repeated installation and automatic restoration after a simulated write failure. Automated browser launch was blocked in the development environment. A manual Chrome check of the German offline demo confirmed app links, a Google search opening in a new tab, and links in shared-domain details. See the [installation guide](INSTALL.md) and [changelog](../CHANGELOG.md). The repository screenshots show the earlier 0.2.3 demo.
