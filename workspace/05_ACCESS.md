# Step 5 of 5 — Access

## User Access

| Field              | Value                          |
|--------------------|--------------------------------|
| **Access Type**    | Single-user (Telegram DM delivery to configured recipient) |

### Authorized Teams

| Team               | Access Level | Members (approx) |
|--------------------|-------------|-------------------|
| Engineering Team Lead | Full access — receives weekly digest and can query historical data | 1 |
| Agent Factory Admins | Full access — can configure, redeploy, and modify agent | TBD |

### Restricted From

| Team / Role          | Reason                          |
|----------------------|---------------------------------|
| External users       | Agent outputs are sent only to the pre-configured `TELEGRAM_CHAT_ID` — no public endpoint |
| Unauthenticated API callers | No webhook endpoint exposed; agent is schedule-triggered only |

---

## HiTL Approvers

| Skill                | Action                         | Approver             | Fallback Approver    |
|----------------------|--------------------------------|----------------------|----------------------|
| None                 | No HiTL steps — fully automated | N/A                 | N/A                  |

### Approval Thresholds

Not applicable — this agent has no human-in-the-loop steps. All actions are automated and read-only on source systems.

### Approval SLA

| Priority   | Max Response Time     |
|------------|-----------------------|
| Normal     | N/A — no approvals required |
| High       | N/A                   |
| Critical   | N/A                   |

---

## Model Configuration

| Field                | Value                          |
|----------------------|--------------------------------|
| **Primary Model**    | claude-sonnet-4 (default)      |
| **Fallback Model**   | claude-haiku-3 (lightweight fallback) |
| **Reason**           | Digest formatting and conversational queries are low-complexity; primary model handles edge cases and error narration |

### Model Routing (if Auto mode were selected)

| Task Type                        | Recommended Model  |
|----------------------------------|--------------------|
| Digest formatting (structured output) | claude-haiku-3 |
| Error narration / conversational query | claude-sonnet-4 |
| Data aggregation (deterministic) | No LLM — pure Python script |

---

## Token Budget

| Field                  | Value                  |
|------------------------|------------------------|
| **Monthly Budget**     | 50,000 tokens          |
| **Alert Threshold**    | 40,000 tokens (80%)    |
| **Auto-Pause on Limit**| Yes                    |

---

## Security & Permissions

| Permission                         | Allowed    |
|------------------------------------|------------|
| Read Linear issues via GraphQL API | ✅         |
| Write/modify Linear issues         | ❌         |
| Read GitHub pull requests via REST API | ✅     |
| Merge/close GitHub pull requests   | ❌         |
| Send Telegram messages via native message() tool | ✅ |
| Write to `result_weekly_metrics` table | ✅     |
| Write to `result_digest_reports` table | ✅     |
| DROP, DELETE, TRUNCATE any table   | ❌ (blocked at data_writer level) |
| Access schemas outside own agent schema | ❌    |
