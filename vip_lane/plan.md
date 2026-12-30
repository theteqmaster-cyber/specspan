# Project: The VIP Lane (App-Specific Network Splitting)
## Vision
To eliminate latency and congestion for urgent tasks while allowing heavy multitasking to continue uninterrupted in the background.

## Goal
To route specific, high-priority applications exclusively through the high-speed 5GHz USB WiFi 6 adapter, while all other background traffic defaults to the stable 2.4GHz PCI WiFi adapter.

## How we will build it (July 15)
Armed with knowledge of network layers and routing from the computer science course, we will utilize Linux Network Namespaces (`netns`). 
1. The PCI adapter handles standard `eth0`/`wlan0` traffic.
2. We create an isolated namespace for the USB WiFi 6 adapter.
3. We create a terminal command wrapper (`vip <command>`) that executes tasks inside that high-speed isolated namespace.

## Phases
* **Phase 1 (Theory & Prep):** Learn about Linux networking, routing tables, and network namespaces.
* **Phase 2 (Namespace Creation):** Manually isolate the USB adapter into a new namespace and test pinging from it.
* **Phase 3 (Script Wrapper):** Build the `vip` bash/Python script to easily launch commands into the namespace.
* **Phase 4 (Testing):** Test running heavy background downloads on main net, while executing urgent git/npm tasks on the VIP net.

## Changelog
* *[2026-06-28] - Project specspan initialized, concept planned for July 15.*
