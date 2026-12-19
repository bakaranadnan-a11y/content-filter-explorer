# Content Filter Explorer for Flint 4

**v0.2.3** · Experimental · English / Deutsch · [MIT](LICENSE) · [Deutsche Anleitung](docs/DE.md)

When a page stops loading after you turn on Content Filtering, which rule got in the way? Content Filter Explorer (FCE) adds a button below the counters in the GL.iNet Admin Panel. Pick a device, reload the page, then pause the log to inspect the blocked IPv4 packets.

[Try the offline demo](#try-the-offline-demo) · [Installation and removal](docs/INSTALL.md) · [How it works](docs/DATA.md) · [Forum discussion](https://forum.gl-inet.com/t/flint-4-content-filter-explorer-see-what-your-router-is-actually-blocking/74004)

> **Test status** — The English screenshots show the offline demo with fictional clients. The German guide includes the earlier v0.2.2 router captures. RC3 adds [upgrade checks, backup and rollback](docs/INSTALL.md#upgrading-an-existing-installation) for v0.2.2 and v0.2.3-rc.2. Tests use a simulated router. Keep production installations in place until hardware testing is complete.

![Live log with fictional devices](docs/en/03-Live.png)

## Try the offline demo

Download the source ZIP, extract it, then open [demo/index.html](demo/index.html) locally in a modern browser. Keep the directory structure intact. The demo uses the same interface as the router with two fictional clients and reserved example addresses. No login, network connection or router is required.

1. Click **Open Content Filter Explorer** → **Live log**.
2. Select **Laptop**. Its two rows show an IP list match and a Netify match.
3. Click **Ambiguous** to see two possible domains for one IP. Search for `east.example.test` to find the row again.

For an existing RC3 installation, run `sh flint4.sh final-check ROUTER`, then `sh flint4.sh final-update ROUTER` on success. The update includes the watcher recovery fix and retains monitoring settings. `final-revert` restores the verified RC3 files.

The Explorer follows the panel language automatically (German or English, with English for other panel languages). There is no separate language selector. Hover over the `v0.2.3` badge to see technical version details.

## What the four tabs tell you

| Tab | What you can check |
| --- | --- |
| Domains | Domain-to-app mappings from the configured filter rules |
| Apps | Selected applications, matching categories and domain counts |
| IP entries | IPv4 addresses and ranges currently in the router’s filter set |
| Live log | Last hit, source, destination, matching rule, packet count and possible DNS names |

Search, sort and export the filtered results as CSV. Live view refreshes every five seconds. **Pause** freezes the display while the router keeps collecting.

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
