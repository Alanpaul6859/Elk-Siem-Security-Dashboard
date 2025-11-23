# Dashboard Design – Critical Security Events

The Kibana dashboard is organised into three main sections:

1. Brute-force attacks
2. Privilege escalation
3. Data exfiltration / anomalous outbound traffic

Below is a suggested layout and the KQL used in each panel.
You can recreate this dashboard manually in Kibana or adapt it to your environment.

---

## 1. Brute-force attacks

### 1.1 Failed logons over time (Windows + Linux)

- **Index pattern:** `logs-windows-*`, `logs-linux-*`
- **Type:** Area / line chart (Lens)
- **KQL filter:**

```kql
(event.code: 4625 and winlog.channel: "Security")
or (event.dataset: "system.auth" and system.auth.ssh.event: "Failed password")
```

- **Time field:** `@timestamp`
- **Break down by:**
  - `source.ip` or `user.name` (Top N)

### 1.2 Top source IPs causing failed logons

- **Type:** Bar chart
- **KQL filter:** same as 1.1
- **Metric:** `count`
- **Bucket:** Terms on `source.ip` (Top 10)

### 1.3 Accounts most targeted by brute-force

- **Type:** Horizontal bar
- **KQL filter:** same as 1.1
- **Metric:** `count`
- **Bucket:** Terms on `user.name` (Top 10)

---

## 2. Privilege escalation

### 2.1 Windows privilege events over time

- **Index pattern:** `logs-windows-*`
- **Type:** Stacked bar / line
- **KQL:**

```kql
event.code : (4672 or 4728 or 4729 or 4732 or 4733 or 4688)
and winlog.channel : "Security"
```

- Split by `event.code` or by `user.name` depending on preference.

### 2.2 Users making group changes (admin membership)

- **Type:** Table or bar chart
- **KQL:**

```kql
event.code: (4728 or 4729 or 4732 or 4733)
and winlog.channel: "Security"
```

- Columns:
  - `@timestamp`
  - `user.name` (who made the change)
  - `winlog.event_data.TargetUserName` (user added/removed)
  - `winlog.event_data.GroupName`

### 2.3 Linux sudo / root sessions

- **Index pattern:** `logs-linux-*`
- **Type:** Line chart over time + data table
- **KQL:**

```kql
event.dataset: "system.auth" and (message: "sudo" or message: "session opened for user root")
```

---

## 3. Data exfiltration / network anomalies

### 3.1 Outbound bytes per host over time

- **Index pattern:** `logs-network-*`
- **Type:** Line chart
- **KQL:**

```kql
network.direction: "outbound"
```

- Metric: `sum(network.bytes)`
- Break down by `source.ip`

### 3.2 Top destinations by outbound data

- **Type:** Bar chart
- **KQL:** `network.direction: "outbound"`
- Metric: `sum(network.bytes)`
- Bucket: Terms on `destination.ip` or `destination.domain`

### 3.3 Geo map of outbound connections

- **Type:** Maps / Coordinate map
- Requires:
  - `geoip.location` for `destination.ip`
- **KQL:** `network.direction: "outbound"`

---

## 4. Dashboard filters and usability

Add useful **quick filters**:

- Time picker presets (Last 15 minutes, 1 hour, 24 hours, 7 days)
- Filter pills for:
  - `event.code:4625` – show only Windows login failures
  - `event.dataset:"system.auth"` – only Linux auth
  - `network.bytes >= 100000000` – highlight large flows

Use **drill-downs**:

- Add a "View raw events" link from summary panels to a Discover view
  filtered with the same KQL.

This dashboard is intentionally simple but covers core SOC triage needs.
