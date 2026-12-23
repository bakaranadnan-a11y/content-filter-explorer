# Installing and updating FCE v0.2.4

## Update 0.2.3 or the first 0.2.4 build

Use the current source package. Close the Admin Panel and run the following commands with your router address.

```sh
sh flint4.sh update-check 192.168.8.1 &&
sh flint4.sh update 192.168.8.1
```

The check verifies the supported firmware, installed source files and complete checksum list. The update saves the previous interface, snapshot RPC and checksum list in a verified `/root/fce-netify.*` directory. Failed replacements trigger automatic restoration. No service restart is needed. Reload the Admin Panel without cache and confirm **v0.2.4**, then open **Live log** and click an app name in the DNS / app hint column. It opens Google in a new tab.

The update retains the `fce023` file paths and RPC names for compatibility with the running service. The UI and snapshot RPC report 0.2.4. The maintainer confirmed a successful update from 0.2.3 to 0.2.4 on a Flint 4. The maintainer also confirmed the corrected app-name-only Google searches on the Flint 4. The known first 0.2.4 interface is also accepted by this updater.

The sections below describe the previous v0.2.3 release and its installation paths. Use the linked v0.2.3 package for those steps.

[English overview](../README.md) · [Deutsch](DE.md) · [Privacy](DATA.md)

[Download v0.2.3](https://github.com/bakaranadnan-a11y/content-filter-explorer/archive/refs/tags/v0.2.3.zip) and extract the ZIP. The RC3 update was tested on one Flint 4 running 4.11.0 Beta 7. FCE remains experimental. Use a spare device for fresh installation and rollback tests.

Choose the section for your current installation.

- [RC3 to v0.2.3](#update-rc3-to-023)
- [v0.2.2 or RC2 to v0.2.3](#upgrading-an-existing-installation)
- [Fresh installation](#check-a-fresh-installation)

## Before you start

- Confirm model GL-BE14000, firmware 4.11.0 Beta 7 and revision `r32295+935-c25265953b`. This is a compatibility target, not a recommendation to change firmware.
- Use a trusted LAN and a macOS or Linux terminal with a POSIX shell, tar, SSH, mktemp and shasum or sha256sum. Verify the router's SSH host key. Keep a second way to reach the router.
- Back up your router settings and any custom files separately. A fresh install backs up the stock panel HTML. An upgrade saves the previous FCE files as well. Do not start a firmware upgrade or change filters during setup or removal.
- Content Filtering must already be active, with at least one usable app and domain mapping. The router must provide its normal GL.iNet RPC runtime, Lua with cjson, ubus and uloop, dnsmasq DNS events, nftables, procd, UCI, flock and sha256sum.
- Review the package before running it as root. The included checksums detect accidental changes within a package. They cannot authenticate the publisher.

## Upgrading an existing installation

Use this section only on a test router running an unmodified v0.2.2 or v0.2.3-rc.2. RC1 and other builds are unsupported. From the extracted v0.2.3 directory, replace the example address and run the check first.

```sh
ROUTER=192.0.2.1
sh flint4.sh upgrade-check "$ROUTER"
```

This checks the firmware, original page, source hashes, monitor state, rules and DNS subscription without changing the installed version. For v0.2.2 keep the original file under `/root/flint4-fce-0.1.0/original`. If anything differs, investigate before continuing. Keep the panel closed during migration. After a successful check, run `sh flint4.sh upgrade "$ROUTER"`, record the backup directory and check `sh flint4.sh status "$ROUTER"`. Hard-refresh the panel and verify the version, live tab and retention.

The upgrade saves and checks a private copy under `/root/fce-upgrade.XXXXXX`. The upgrade from RC2 replaces the snapshot RPC, JavaScript, observer script and checksums without restarting the service. Version 0.2.2 leaves its old files available, disables its service and switches the two observer rules if monitoring was running. Monitoring, boot preference and the active retention interval carry over. Live counters can reset. RAM history is excluded from the backup. The old runtime directory may remain until reboot.

Use **`sh flint4.sh rollback "$ROUTER"`** from the same package to revert an intact upgrade. For v0.2.2 this restores the original service settings. RC2 keeps current monitoring settings. Reload the panel and check with the previous version's tools. Regular removal is blocked while a migration record exists.

The installer attempts automatic restoration on handled errors during the switch. Power loss, an interrupted rollback, lack of space or unrelated changes can require manual recovery. Keep the backup, terminal output and independent access. Never copy the whole directory onto a different firmware.

## Check a fresh installation

Open a terminal in the extracted project directory. Replace the example router address with your LAN hostname or IPv4 address. Use the same terminal for the remaining commands.

```sh
ROUTER=192.0.2.1
sh flint4.sh check "$ROUTER"
```

The example is a documentation address. There is no default target. Every invocation uploads a fixed list of files into a temporary directory on the router over SSH. The preflight compares file hashes, checks access controls with mock sessions, reads filter data, tests the DNS subscription and validates an nftables plan with `nft -c`. Temporary files are cleaned up at exit. No service is installed or started by the check.

Proceed only after **Preflight passed**. A mismatch means stop and investigate. Never remove compatibility checks or replace hashes to force an installation.

## Install the interface

```sh
sh flint4.sh install "$ROUTER"
```

The installer repeats the checks, saves a verified copy under `/root/fce-023.*/gl_home.html`, places the extension files and switches the script reference in `/www/gl_home.html`. Keep the backup path printed in the terminal.

Reload **Admin Panel → Flow Control → Content Filter** and open the explorer below the counters. Verify Domains, Apps and IP entries. Live monitoring should be off.

## Optional monitoring

Only start this on a network you administer and where users are aware of the monitoring.

```sh
sh flint4.sh start "$ROUTER"
sh flint4.sh status "$ROUTER"
```

Expect a running service and two observers ahead of the existing drop rules. After a filter rebuild, allow a watcher cycle, then check status again. If the observers are missing, inspect `/tmp/fce023/action` before making changes. A healthy watcher reports a Unix timestamp. The DNS status fields are snapshot time, IPv4 answers observed, active mappings and a capacity flag. Zero rows may simply mean no recent matching packets.

| Command after `sh flint4.sh` | Effect |
| --- | --- |
| `perf "$ROUTER"` | Five-second CPU and memory sample. Short-lived work can be missed. |
| `enable "$ROUTER"` | Enable boot startup after a successful start. |
| `disable "$ROUTER"` | Disable boot startup. Current monitoring continues. |
| `stop "$ROUTER"` | Disable startup, stop monitoring, clear FCE runtime data and remove recognized observers. The UI remains. |

## Update RC3 to 0.2.3

From the extracted v0.2.3 directory, replace the example address with your router address.

```sh
ROUTER=192.0.2.1
sh flint4.sh final-check "$ROUTER" &&
sh flint4.sh final-update "$ROUTER"
```

Run the update only after the check passes. The UI, snapshot RPC and observer are replaced together, with a verified backup under `/root/fce-final.*`. Monitoring, retention and boot preference remain in place. The observer can reuse matching unreferenced FCE sets left after a firewall rebuild. Reload the panel without cache. Use `final-revert` to restore the prior RC3 files before using the earlier package for rollback or removal.

## Remove before upgrading firmware

Use the exact package you installed. Run this while the matching firmware is still in place.

```sh
sh flint4.sh remove "$ROUTER"
```

Removal verifies the installed files, stops monitoring, restores the verified original page and deletes FCE components. Reload the panel. The separate backup under `/root` remains. FCE adds no sysupgrade entries.

If hashes or rules have changed, a command may stop before cleanup finishes. Record the error, run `sh flint4.sh status "$ROUTER"` and inspect the actual state over SSH. Do not flush the firewall, delete unrelated files or copy an old panel over another firmware. If the panel becomes unavailable, use your independent recovery plan.

## Installed paths

| Purpose | Paths |
| --- | --- |
| Admin Panel | `/www/gl_home.html`, `/www/js/fce-023.js` |
| Admin RPCs | `/usr/lib/oui-httpd/rpc/fce`, `/usr/lib/oui-httpd/rpc/fcelive023` |
| Service and scripts | `/etc/init.d/fce023`, `/usr/lib/fce023/`, optional rc.d links |
| RAM | `/tmp/fce023/`, nftables sets `fce023_ip` and `fce023_dpi` |
