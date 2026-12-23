# Changelog

## 0.2.4 · 2026-12-23

- Make every app in the live log and shared-domain details a Google search link. Search for the app name with “Netify” in a new tab. Send no device, IP, DNS or referrer data. Link the Netify rule to a “Netify DPI” search.
- Accept the known first 0.2.4 build when updating to the revised links.
- Add `update-check` and `update` for verified v0.2.3 installations, with a checked backup and automatic recovery after a failed file replacement. Keep the existing service and monitoring paths.

## 0.2.3 · Private testing

- Follow the panel language automatically; use English for unsupported panel languages.
- Simplify the version badge and expose RPC details in its tooltip.
- Recover known orphan observer sets after firewall rebuilds.
- Update a known RC3 installation with verified backup, integrity checks and `final-revert`.

## 0.2.3-rc.3 · Private testing

- Check known v0.2.2 and RC2 installations before upgrading and verify a local rollback copy.
- Preserve monitoring settings and test automatic recovery from failed file replacement and startup.
- Reject changed source files, unexpected rule layouts and damaged backups. Hardware checks remain open.

## 0.2.3-rc.2 · Private testing

- Switch between English, German and browser detection in the explorer header. The browser remembers the choice when storage is available.
- Show the English offline demo in the project overview and keep the original screenshots in the German guide.
- Exercise both locales in Chrome and use Node 24 actions for checkout and test artifacts.

[Deutsche Versionshinweise](docs/RELEASE-DE.md)

## 0.2.3-rc.1 · Private testing

- Bring the rule snapshot backend and live monitor into one clean-install package.
- Require an explicit SSH target. Check stock firmware files and reject older FCE installations.
- Separate UI installation, monitoring and boot startup. Verify file integrity before removal.
- Give this candidate its own service, live RPC and observer names.
- Add English and German browser labels, an offline demo, test fixtures and a release checklist.

This is a new installation path. The earlier prototypes are not upgrade packages for this candidate.

## 0.2.2 · Private prototype

Device selection, shared-IP details, summary cards, configurable RAM history and a watcher for filter reloads. [Forum screenshots and feedback](https://forum.gl-inet.com/t/flint-4-content-filter-explorer-see-what-your-router-is-actually-blocking/74004).

## 0.2.0–0.2.1 · Private prototypes

Live IPv4 packet groups and network-wide DNS hints.

## 0.1.0–0.1.1 · Private prototypes

Domain, application and IP views inside the GL.iNet Admin Panel.
