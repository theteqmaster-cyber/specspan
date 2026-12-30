# SpecSpan — Multi-Interface Linux Networking Lab

Experimental Linux dual-Wi-Fi traffic splitting, route-isolation CLI, and networking architecture blueprints built while studying TCP/IP, DHCP, MAC allocation, and Linux network namespaces.

## Components
- `dualwifi.sh` — Dual-adapter Wi-Fi manager routing bulk downloads over a dedicated USB Wi-Fi 6 interface while keeping normal interactive traffic clean on the internal PCI Wi-Fi interface.
- `ciRoute/` — Multi-link download routing helper (`ciroute`) with sample manifest (`urls.txt`) and architecture concept diagram.
- `bandwidth_doubler/`, `congestion_evader/`, `vip_lane/` — Architectural plans and visual concept diagrams for multi-interface bandwidth aggregation, congestion mitigation, and Linux `netns` priority-lane routing.

---

*Built by **Mphathisi Ndlovu** (`Teqmaster` / `Mphatic`) under **M.P.A.S** · [mphathisi.com](https://mphathisi.com) · [iDevMight29K](https://idevmight29k.vercel.app) · [@theteqmaster-cyber](https://github.com/theteqmaster-cyber)*
