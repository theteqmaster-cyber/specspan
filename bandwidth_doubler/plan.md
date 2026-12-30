# Project: The Bandwidth Doubler
## Vision
To overcome aggressive per-device bandwidth limits and artificial ISP/Uni throttling by appearing as multiple devices to the network.

## Goal
To split file downloads or network traffic across two separate physical network interfaces (PCI WiFi and USB WiFi 6), using MAC spoofing to obtain two IP addresses, effectively doubling the allocated bandwidth limit.

## How we will build it (July 15)
After completing the computer science networking course, we will have a deep understanding of MAC addresses, DHCP, IP allocation, and TCP/IP routing. We will use this knowledge to:
1. Connect both adapters to the same network.
2. Use `macchanger` to spoof the MAC address of the USB adapter.
3. Write a Python script or use tools like `aria2c` to split TCP streams across specific network interfaces using `SO_BINDTODEVICE` or routing tables.

## Phases
* **Phase 1 (Theory & Prep):** Finish networking course to understand MAC, DHCP, and IP routing.
* **Phase 2 (Interface Configuration):** Connect both adapters and successfully pull two separate IPs from the Uni router.
* **Phase 3 (Scripting):** Write the initial script to download a test file utilizing both interfaces simultaneously.
* **Phase 4 (Refinement):** Add error handling and automate the connection process.

## Changelog
* *[2026-06-28] - Project specspan initialized, concept planned for July 15.*
