# Pre-release checklist

**Proposed tag** `v0.2.3-rc.2` · **Title** Content Filter Explorer for Flint 4 — English and German language switch

## Draft release notes

This is the English and German language switch of Content Filter Explorer. Try the included offline demo to explore the live log and shared-IP details. The router package targets a clean GL-BE14000 on 4.11.0 Beta 7 with matching panel files. Existing prototype users should stay on their current build. Live monitoring and autostart require separate commands. Read the installation and privacy guides before testing.

## Maintainer verification

Record results for the exact commit used to build the ZIP. Leave unfinished checks open.

- [ ] Run the offline suite on the release commit and confirm CI on Linux.
- [ ] Try the offline demo in Chrome and Safari, English and German. Check mobile layout, pause, search, CSV, keyboard navigation and copy.
- [ ] On a spare, backed-up target, verify the clean preflight and record the precise revision. Confirm unexpected page hashes fail without changes.
- [ ] Install with monitoring off. Check the button, all tabs and access denial for a signed-out or non-admin client.
- [ ] Start monitoring. Check rule ordering, IPv4 events, ambiguous hints, retention, resource use and stability under normal load.
- [ ] Test filter reload, disabled filter, service restart, autostart after reboot and partial rule states. Verify the original filtering decisions still apply.
- [ ] Stop and remove. Confirm the original HTML hash, original rule layout, unrelated extensions and removal of FCE services, links, runtime files and observers.
- [ ] Review filenames, author identity, license, privacy masks and third-party notices. Enable private security reports where available.
- [ ] Build from a clean checkout with `sh tools/package.sh`. Compare the SHA-256 digest and verify the extracted package before attaching it to a GitHub pre-release.

Do not label the candidate stable based on simulated tests. Preserve the existing working router until a separate migration has been tested.
