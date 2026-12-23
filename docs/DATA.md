# How FCE reads filter data

## Rules and live hits

The snapshot RPC reads the router's existing Netify rules, category index and app definitions. It joins them by application ID. Some categories have no static list. The IP tab reads `GL_DPI_BLOCK` from the `inet filter` table. A listed address or domain alone does not establish a connection attempt.

Starting monitoring adds two observers to `parental_control`. They update dynamic sets immediately before the existing IP and Netify block rules. They issue no drop or accept verdicts. The router's original rules still make those decisions. FCE does not alter DNS servers or install custom signatures.

- Each set holds up to 500 IPv4 source/destination pairs, expiring after five minutes of inactivity. Additional targets can be missed.
- The UI estimates the last hit from the remaining timeout. It groups packets by source, destination and rule. Repeated packets and retries count separately.
- A watcher checks the chain every 20 seconds. It can reinsert missing observers when the complete known stock layout returns. A partial layout requires inspection. During reloads there can be gaps.
- Source names come from current DHCP leases, when available. Addresses can be reassigned. Device filtering uses source IP.

## DNS hints

The DNS worker receives network-wide IPv4 answers through `dnsmasq.dns` on ubus. It keeps matching filter names for at most their TTL or five minutes, whichever is shorter. It retains up to four names per address and tracks up to 4,096 addresses. For unrelated names it tracks an expiry against the address to flag ambiguity. It refreshes the rule list about once a minute.

A suggestion requires a current DNS mapping first observed no later than the estimated hit. Encrypted DNS that bypasses the router, cached answers and shared addresses can leave gaps or produce misleading matches. No reverse lookup or decryption is performed. A blank hint means there is no usable association. A single hint still provides no proof of the requesting device.

## Storage and access

The two RPC modules check for the root ACL group. The watcher and DNS worker run as root. The local runtime directory is restricted to root. Data includes source and destination IPs, rule, approximate time, packet count, DNS hints and aggregate counters. No payloads are captured by FCE.

The default five-minute view reads dynamic counters. Longer windows keep at most 1,000 current or last-seen groups in RAM. The extra history omits DNS names. It keeps the last packet count for each group, so totals are neither daily counts nor precise rolling-window totals. Switching back to five minutes clears the extra history. The retention selection is shared by admins and resets when the runtime state is cleared.

The interface polls every five seconds while the live tab is visible. Pausing or closing the dialog does not stop the service. Use the stop command to end collection. Exported CSVs and screenshots are separate copies that survive a restart. Redact them before sharing. FCE contains no telemetry or remote database download. Existing router services operate independently.


## Optional Google searches

Live app labels and app labels in shared-domain details are links to `https://www.google.com/search`. The query contains only the displayed app tag. The Netify rule label searches for “Netify”. No request is made until a link is clicked. Links open a new tab with `noopener`, `noreferrer` and `referrerpolicy="no-referrer"`. FCE does not append source or destination addresses, device names, DNS hints or packet counts to the search. Google receives the search query and the normal connection information associated with opening its website.
