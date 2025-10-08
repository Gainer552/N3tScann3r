N3tScann3r

Overview
N3tScann3r is a compact, read-only Bash utility that collects and summarizes a wide range of host-level network information. It is designed for quick diagnostics, baselining, and triage in lab, dev, or admin environments. The script focuses on gathering useful facts (interfaces, addresses, routes, ARP/ND, DNS, listening sockets, firewall rules, link speeds, wireless state, and more) and presenting them in a concise, colorized snapshot.

Features
- Single-file Bash script (n3tscann3r.sh).
- Read-only: gathers data using standard system commands; it does not change system state.
- Graceful fallbacks for systems without certain tools (ip/ss/nft/ethtool/netstat/etc.)
- Colorized output with an option to disable color for logging.
- Quick checks and warnings (e.g., default route missing, not running as root).
- Compact but informative sections suitable for human reading or piping to files.

Quick start

1. Copy the script to a host you control and make it executable: chmod +x n3tscann3r.sh
2. Run it (sudo recommended for full visibility): sudo ./n3tscann3r.sh
3. To disable colors (for log files or systems without ANSI support): ./n3tscann3r.sh --no-color

Installation & requirements

N3tScann3r is intentionally minimal. It runs on typical Linux distributions with Bash and will attempt to use the following tools when available:

- ip, ss - (preferred)
- ethtool - (link speed)
- nft or iptables-save or ufw - (firewall rules)
- dig or nslookup - (DNS checks)
- nmcli or iw - (wireless info)
- netstat - (fallback)
- systemctl - (for service hints)

None of these are strictly required — the script checks for each binary and prints friendly notes if a command is missing. For the richest output run with root privileges so tools like iptables-save and ethtool can access necessary data.

Usage / Options
- --no-color  - disable ANSI colors (recommended when redirecting to a file)
- (no args)   - default, color output when terminal supports it

Example
Save current output to a file:

sudo ./n3tscann3r.sh --no-color > /var/log/n3tscann3r-$(date +%F-%T).log

Integration ideas
- Add a --json mode to emit machine-readable snapshots for ingestion into inventory systems.
- Implement a --diff mode to compare current snapshot with a stored baseline and highlight changes.
- Schedule periodic runs with cron or a systemd timer to build a change history for drift detection.

Security & safety
- N3tScann3r is read-only and will not modify network settings, firewall rules, or files. Nevertheless, run it only on systems you own or manage.
- The script avoids sending any collected data off-host. If you add upload/telemetry features, ensure you have explicit permission and secure transport (TLS + authentication).

Legal disclaimer
Use of N3tScann3r is at your own risk. The author(s) provide this software "as is" without warranty of any kind, express or implied, including but not limited to warranties of merchantability, fitness for a particular purpose, or noninfringement. In no event shall the author(s) be liable for any claim, damages, or other liability arising from, out of, or in connection with the software or the use or other dealings in the software.

You are solely responsible for ensuring you have the legal right to run this software on any systems. Do not use N3tScann3r to access, scan, or otherwise collect data from networks or systems for which you do not have explicit authorization. Misuse of this tool may violate laws and could lead to civil and criminal penalties. If you are unsure about permissions, obtain written authorization or consult your legal counsel.

By using N3tScann3r you agree to indemnify and hold harmless the author(s) from any claims, damages, losses, liabilities, costs, or expenses resulting from your use of the software.

If you require a formal license, contact the author(s) to arrange one; otherwise this README and the script are provided under the above disclaimer.
