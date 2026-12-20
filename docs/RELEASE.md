# Content Filter Explorer v0.2.3 · Experimental

**Hardware test** — We updated one Flint 4 (GL-BE14000, firmware 4.11.0 Beta 7, revision `r32295+935-c25265953b`) from RC3 to v0.2.3. We verified device filtering, search, pause and resume, and automatic switching between English and German. A temporary block on the documentation address `192.0.2.123` appeared in the live log. Monitoring resumed after both adding and removing the rule.

The screenshots use fictional devices from the v0.2.3 offline demo. Fresh installation and rollback still need separate hardware tests.

[Installation and upgrade paths](INSTALL.md) · [Deutsch](RELEASE-DE.md)

- [ ] Verify both upgrades and manual rollback on a spare router, including a reboot and a comparison of the original service, rules and autostart state.

## Maintainer verification

Record results for the exact commit used to build the ZIP. Leave unfinished checks open.

- [x] The offline and Chrome tests passed on the original v0.2.3 source tree before the commit metadata was anonymized. See [current test runs](https://github.com/bakaranadnan-a11y/content-filter-explorer/actions).
- [ ] Try the offline demo in Chrome and Safari, English and German. Check mobile layout, pause, search, CSV, keyboard navigation and copy.
- [ ] On a spare, backed-up target, verify the clean preflight and record the precise revision. Confirm unexpected page hashes fail without changes.
- [ ] Install with monitoring off. Check the button, all tabs and access denial for a signed-out or non-admin client.
- [ ] Start monitoring. Check rule ordering, IPv4 events, ambiguous hints, retention, resource use and stability under normal load.
- [ ] Test filter reload, disabled filter, service restart, autostart after reboot and partial rule states. Verify the original filtering decisions still apply.
- [ ] Stop and remove. Confirm the original HTML hash, original rule layout, unrelated extensions and removal of FCE services, links, runtime files and observers.
- [ ] Review filenames, author identity, license, privacy masks and third-party notices. Enable private security reports where available.
- [ ] Build from a clean checkout with `sh tools/package.sh`. Compare the SHA-256 digest and verify the extracted package before attaching it to a GitHub pre-release.
