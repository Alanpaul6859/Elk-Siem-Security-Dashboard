# ELK SIEM Security Dashboard

This repository contains a ready-to-run lab for a **custom SIEM dashboard** built on the Elastic Stack (ELK).
It focuses on visualising three critical categories of security events:

- Brute-force attacks
- Privilege escalation
- Data exfiltration / anomalous outbound traffic

The project is designed so you can:

- Spin up a small single-node Elastic & Kibana stack with Docker
- Ship example Windows / Linux auth logs and network flow logs
- Import pre-built visualisations and saved searches
- Extend it into a real environment (production or homelab)

---

## Features

- `docker-compose.yml` for a minimal ELK stack (Elasticsearch + Kibana)
- Example **Filebeat** configs for:
  - Linux auth logs (`/var/log/auth.log` or `/var/log/secure`)
  - Generic JSON firewall / network logs
- Example **Winlogbeat** config for Windows Security logs
- Predefined **KQL queries** and **dashboard design** for:
  - Brute-force detection (Windows + SSH)
  - Privilege escalation (Windows events + sudo)
  - Data exfiltration (high-volume outbound connections)
- Sample synthetic log data and a helper script to ingest it

This is intentionally small but realistic enough to be used as a **portfolio / GitHub project** that demonstrates
knowledge of SIEM design, detections, and dashboards.

---

## Architecture overview

High level components:

- **Elasticsearch** – storage and search engine for logs
- **Kibana** – UI for dashboards, saved searches, and detection rules
- **Ingest** – Filebeat and Winlogbeat examples for:
  - Windows Security logs (4624, 4625, 4672, 4728–4732, etc.)
  - Linux auth logs (SSH, sudo, su)
  - Network flow / firewall logs (bytes in/out, src/dst IP)
- **Dashboards** – one main dashboard with 3 sections:
  - Brute-force
  - Privilege escalation
  - Exfiltration

Architecture diagrams and more details are in `docs/ARCHITECTURE.md`.

---

## Prerequisites

- Docker + Docker Compose
- At least 4 GB free RAM (for Elastic + Kibana)
- Linux or macOS host (Windows with WSL also works)
- Optional:
  - A Windows VM or host to run Winlogbeat
  - A Linux machine to run Filebeat and generate real logs

---

## Quick start

### 1. Clone the repository

```bash
git clone https://github.com/<your-username>/elk-siem-security-dashboard.git
cd elk-siem-security-dashboard
```

### 2. Configure environment

Copy the example environment file and tweak if needed:

```bash
cp .env.example .env
```

The defaults use:

- Elasticsearch user: `elastic`
- Password: `changeme` (you **must** change this for anything beyond a lab)

### 3. Start the Elastic stack

```bash
docker-compose up -d
```

First run may take a few minutes while Docker pulls the images.

Check that services are up:

```bash
docker ps
```

Kibana should be available at:

- http://localhost:5601

Log in with `elastic` / the password you configured in `.env`.

---

## Shipping logs (lab mode)

For convenience, a small set of **synthetic sample logs** is provided under `sample-data/`.

The `scripts/load_sample_data.sh` script will:

- Create simple indices in Elasticsearch
- Bulk-load sample events for:
  - Windows auth
  - Linux auth
  - Network flows

Run:

```bash
bash scripts/load_sample_data.sh
```

After this, you can open Kibana and:

1. Create data views for:
   - `logs-windows-sample-*`
   - `logs-linux-sample-*`
   - `logs-network-sample-*`
2. Import / recreate the dashboard following `docs/DASHBOARD_DESIGN.md`.

The sample data is small, but enough to see the visualisations and interact with filters.

---

## Shipping logs from real systems (optional, recommended)

### Linux auth logs (Filebeat)

1. Install Filebeat on the Linux host.
2. Copy `beats/filebeat-linux-auth.yml` to that host.
3. Update:
   - `hosts` to point to your Elasticsearch instance
   - credentials (`username`, `password`)
4. Start Filebeat with that config.

### Windows Security logs (Winlogbeat)

1. Install Winlogbeat on the Windows host.
2. Copy `beats/winlogbeat-windows-security.yml`.
3. Update Elasticsearch output host + credentials.
4. Enable and start the Winlogbeat service.

### Network / firewall logs

If you have:

- A firewall exporting logs as JSON or CSV over syslog, you can:
  - Use Filebeat (`beats/filebeat-network-generic.yml`) as a collector
- Or export Netflow/IPFIX to something like softflowd and log in JSON.

The project is flexible: just index your network events into
`logs-network-*` with fields:

- `@timestamp`
- `source.ip`
- `destination.ip`
- `destination.port`
- `network.bytes`
- `network.direction` (if possible)

---

## Dashboard & detection design

Detailed breakdown of the dashboard panels, KQL queries, and example detection logic
is documented in:

- `docs/DASHBOARD_DESIGN.md`
- `docs/DETECTION_RULES.md`

These docs are written as if this were a real internal SIEM design document.

---

## Project goals

This repository is meant to:

- Be **cloneable and runnable** as a small SIEM lab
- Demonstrate **good documentation** and **clean structure**
- Show that you understand:
  - log sources
  - detection logic
  - dashboard design
  - basic Elastic configuration

Feel free to fork and adapt it to your own environment.

---

## License

This project is released under the MIT License – see `LICENSE` for details.
