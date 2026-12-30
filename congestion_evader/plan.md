# Project: The Congestion Evader (Fresh-Start Scrambler)
## Vision
To combat dynamic network throttling and overcrowded Access Points on the Uni WiFi by actively seeking out fresh, unthrottled connections automatically.

## Goal
To build a background daemon that monitors connection speed and latency. When throttling is detected, the script will drop the connection, randomize the USB adapter's MAC address, and reconnect to a different AP for a fresh session.

## How we will build it (July 15)
With a solid grasp of how DHCP leases, BSSIDs, and network management systems function from the course:
1. We will write a Python daemon that periodically pings a reliable server and checks download throughput.
2. If metrics drop below a threshold, the script uses `ip link`, `wpa_cli`, or `nmcli` to disconnect.
3. It uses `macchanger` to generate a new hardware identity.
4. It scans for the best available BSSID (Access Point) and reconnects, securing a new DHCP lease and priority.

## Phases
* **Phase 1 (Theory & Prep):** Study DHCP, AP roaming, BSSIDs, and network throttling mechanisms.
* **Phase 2 (Monitoring Script):** Write the logic to continuously monitor speed and latency.
* **Phase 3 (Evasion Logic):** Implement the MAC randomization and AP switching logic using `nmcli` or `wpa_supplicant`.
* **Phase 4 (Automation):** Turn the script into a background daemon that runs silently and logs evasions.

## Changelog
* *[2026-06-28] - Project specspan initialized, concept planned for July 15.*
