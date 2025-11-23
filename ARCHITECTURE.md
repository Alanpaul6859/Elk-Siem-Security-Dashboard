# Architecture

This document explains the logical and physical architecture of the **ELK SIEM Security Dashboard** project.

## Logical view

Components:

- **Log sources**
  - Windows Security logs (Winlogbeat)
  - Linux auth logs (Filebeat)
  - Network / firewall logs (Filebeat or other collectors)
- **Ingest**
  - Beats → Elasticsearch HTTP API
- **Storage**
  - Elasticsearch single-node cluster
  - Indices:
    - `logs-windows-*`
    - `logs-linux-*`
    - `logs-network-*`
- **Analytics & UI**
  - Kibana:
    - Data views
    - Dashboard: *Critical Security Events*
    - Saved searches & Lens visualisations

## Detection use cases

### Brute-force

- Windows:
  - Event ID 4625 – failed logon
  - Event ID 4624 – successful logon
- Linux:
  - SSH failures in `/var/log/auth.log` or `/var/log/secure`
- Network:
  - Multiple failed connections from the same IP to SSH/RDP

### Privilege escalation

- Windows:
  - Event ID 4672 – special privileges assigned to new logon
  - Event ID 4728 / 4729 – change in group membership
  - Event ID 4688 – process creation with high integrity level
- Linux:
  - `sudo` usage
  - `su` to root
  - `session opened for user root`

### Data exfiltration

- Network:
  - High outbound `network.bytes` per IP / user
  - Connections to rare destinations / high ports
  - Many HTTP POST uploads
- Potential DNS tunnelling / proxy abuse

## Indices and mappings

For demo purposes, we assume the following index naming:

- `logs-windows-*`
- `logs-linux-*`
- `logs-network-*`

Important fields reused across visualisations:

- `@timestamp`
- `event.code`
- `event.dataset`
- `winlog.channel`
- `user.name`
- `source.ip`
- `destination.ip`
- `destination.port`
- `network.bytes`
- `network.direction`

## Deployment topology

For the lab:

- All components (Elasticsearch and Kibana) run on a single Docker host.
- Beats agents on other hosts communicate over HTTP(S) to:
  - `http://<docker-host-ip>:9200`

For production:

- You would typically run:
  - A multi-node Elasticsearch cluster
  - Kibana behind a reverse proxy
  - TLS everywhere and strong authentication
