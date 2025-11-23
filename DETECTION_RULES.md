# Detection Rules

This document describes example detection logic that you can implement
in Elastic Security (or another SIEM) based on the data and dashboard
in this project.

The rules are expressed in terms of **KQL** / **EQL** and can be adapted
to Elastic prebuilt rule formats or any other engine.

---

## 1. Brute-force logon attempts

### 1.1 Windows failed logon threshold

**Goal:** Detect multiple failed Windows logons from the same IP and user
in a short time window.

- **Index pattern:** `logs-windows-*`
- **KQL query:**

```kql
event.code: 4625 and winlog.channel: "Security"
```

- **Grouping:** `source.ip`, `user.name`
- **Threshold:** ≥ 5 events in 5 minutes (tune to environment)

### 1.2 SSH brute-force threshold

**Goal:** Detect multiple failed SSH logons from the same IP.

- **Index pattern:** `logs-linux-*`
- **KQL query:**

```kql
event.dataset: "system.auth" and system.auth.ssh.event: "Failed password"
```

- **Grouping:** `source.ip`, `user.name`
- **Threshold:** ≥ 10 events in 5 minutes

---

## 2. Privilege escalation

### 2.1 Windows – new logon with special privileges

- **Index pattern:** `logs-windows-*`
- **KQL:**

```kql
event.code: 4672 and winlog.channel: "Security"
```

Alert on:

- Accounts that normally should not log on with special privileges
- Service accounts / rarely-used admin accounts

### 2.2 Windows – admin group membership change

- **KQL:**

```kql
event.code: (4728 or 4729 or 4732 or 4733)
and winlog.channel: "Security"
```

Add conditions such as:

- `winlog.event_data.GroupName : "Administrators"`
- `winlog.event_data.SubjectUserName` not in an allowlist

### 2.3 Linux – unusual sudo usage

- **Index pattern:** `logs-linux-*`
- **KQL:**

```kql
event.dataset: "system.auth" and message: "sudo"
```

Enhance with exceptions for:

- Expected admin users
- Scheduled automation accounts

Alert when:

- A non-admin or rare account uses `sudo`
- `sudo` is used with unusual commands

---

## 3. Data exfiltration

### 3.1 High outbound traffic from a host

- **Index pattern:** `logs-network-*`
- **KQL:**

```kql
network.direction: "outbound" and network.bytes >= 100000000
```

(Threshold example: ≥ 100 MB per flow – tune to baseline)

Group and alert on:

- `source.ip`
- `.user.name` if available

### 3.2 Rare destination with high volume

Build a rule or analytics job that looks for:

- Destinations not seen in the last N days
- Combined with large `sum(network.bytes)` or `max(network.bytes)`

In a basic rule, you can approximate this with:

- **KQL filter:** `network.direction: "outbound"`
- Add pipeline/logic:

  - Exclude known destinations with allowlists:
    - backup servers
    - update servers
    - known SaaS apps

### 3.3 Many HTTP POST uploads

If proxy logs or HTTP logs have:

- `http.request.method`
- `http.request.body.bytes`

You can alert on:

```kql
http.request.method: "POST" and http.request.body.bytes >= 50000000
```

Again, thresholds must be tuned to the environment.

---

## 4. Implementation notes

- Start with conservative thresholds to avoid alert fatigue.
- Add exception lists for:
  - Backup jobs
  - Vulnerability scanners
  - Pen-test tools (in known windows)
- Combine rules with dashboards:
  - When a rule fires, SOC analysts can pivot into the
    *Critical Security Events* dashboard using the same filters.

This document can be included in a real-world SIEM design or runbook
as a starting point for tuning and discussion.
