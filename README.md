# Content Filter Explorer for Flint 4

**v0.2.4** · Experimental · English / Deutsch · [MIT](LICENSE) · [Deutsche Anleitung](docs/DE.md)

When a page stops loading after you turn on Content Filtering, which rule got in the way? Content Filter Explorer (FCE) adds a button below the counters in the GL.iNet Admin Panel. Pick a device, reload the page, then pause the log to inspect the blocked IPv4 packets.

[Try the offline demo](#try-the-offline-demo) · [Installation and removal](docs/INSTALL.md) · [How it works](docs/DATA.md) · [Forum discussion](https://forum.gl-inet.com/t/flint-4-content-filter-explorer-see-what-your-router-is-actually-blocking/74004)

**Hardware test** — We updated one Flint 4 (GL-BE14000, firmware 4.11.0 Beta 7, revision `r32295+935-c25265953b`) from RC3 to v0.2.3. We verified device filtering, search, pause and resume, and automatic switching between English and German. A temporary block on the documentation address `192.0.2.123` appeared in the live log. Monitoring resumed after both adding and removing the rule.

The screenshots use fictional devices from the v0.2.3 offline demo. Fresh installation and rollback still need separate hardware tests.

![Live log with fictional devices](docs/en/03-Live.png)

## Try the offline demo

[Download the current source ZIP](https://github.com/bakaranadnan-a11y/content-filter-explorer/archive/refs/heads/main.zip), extract it, then open [demo/index.html](demo/index.html) locally in a modern browser. Keep the directory structure intact. The demo uses the same interface as the router with two fictional clients and reserved example addresses. No login, network connection or router is required.

1. Click **Open Content Filter Explorer** → **Live log**.
2. Select **Laptop**. Its two rows show an IP list match and a Netify match.
3. Click an app name in the DNS / app hint column to search Google for that name. The search opens in a new tab. Clicking the **Netify** rule searches for “Netify”.
4. Click **Ambiguous** to see two possible domains for one IP. Search for `east.example.test` to find the row again.

## Update 0.2.3 to 0.2.4

From this working copy, run `sh flint4.sh update-check ROUTER`, followed by `sh flint4.sh update ROUTER`. Reload the Admin Panel without cache. The maintainer confirmed the update from 0.2.3 to 0.2.4 on a Flint 4. The maintainer also confirmed the corrected app-name-only Google searches on the Flint 4. See the [installation guide](docs/INSTALL.md).

## Using FCE on the router

When the panel rebuilds the filter rules, the watcher can reuse compatible, unreferenced FCE sets and restore the two observers. If the log stays inactive, see [monitoring checks](docs/INSTALL.md#optional-monitoring).

For an existing RC3 installation, first use the [v0.2.3 package](https://github.com/bakaranadnan-a11y/content-filter-explorer/archive/refs/tags/v0.2.3.zip). Run `sh flint4.sh final-check ROUTER`, then `sh flint4.sh final-update ROUTER` on success. The update includes the watcher recovery fix and retains monitoring settings. `final-revert` restores the verified RC3 files.

The Explorer follows the panel language automatically (German or English, with English for other panel languages). There is no separate language selector. Hover over the version badge to see technical version details.

## What the four tabs tell you

| Tab | What you can check |
| --- | --- |
| Domains | Domain-to-app mappings from the configured filter rules |
| Apps | Selected applications, matching categories and domain counts |
| IP entries | IPv4 addresses and ranges currently in the router’s filter set |
| Live log | Last hit, source, destination, matching rule, packet count and possible DNS names |

Search, sort and export the filtered results as CSV. Live view refreshes every five seconds. **Pause** freezes the display while the router keeps collecting.

In v0.2.4, every app name shown in the live log is a Google search link, including apps listed under **Ambiguous**. New apps work automatically. If several apps share the same domain, each gets its own link. The **Netify** rule links to a search for “Netify”. Search links open a new tab only when clicked. They include only the app name, with no device names, IP addresses, DNS names or referrer. A blank hint has no app link.

**A packet count is not a website count.** Many websites can use the same destination address. DNS answers observed by the router apply across the network. Even a single suggested domain cannot establish what a particular person visited.

| Domain mappings | Selected apps | Shared destination |
| --- | --- | --- |
| [![Domains](docs/en/01-Domains.png)](docs/en/01-Domains.png) | [![Apps](docs/en/02-Apps.png)](docs/en/02-Apps.png) | [![Possible domains](docs/en/04-Shared-IP.png)](docs/en/04-Shared-IP.png) |

## Router compatibility

The installer targets **GL-BE14000, firmware 4.11.0 Beta 7, revision `r32295+935-c25265953b`** with the expected stock Admin Panel files, Content Filtering enabled and matching nftables rules. It requires root SSH access. Other firmware builds, modified panel files and other source versions are unsupported.

Read the [installation guide](docs/INSTALL.md) before running any commands. Installation changes the Admin Panel and adds two admin RPC modules. Fresh installs leave monitoring and autostart off. Upgrades preserve their state. Starting monitoring adds two temporary observation rules and sets. FCE ships no firmware, app signature database, router backup or captured user logs.

## Project

- [Data and privacy](docs/DATA.md) · [Reporting a security concern](SECURITY.md)
- [Changes](CHANGELOG.md) · [Contributing and local tests](CONTRIBUTING.md)
- [Release checks](docs/RELEASE.md) · [Third-party notices](NOTICE.md)

Independent community project by **bakaran**. GL.iNet and Netify do not maintain this project.
