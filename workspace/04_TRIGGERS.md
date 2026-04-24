# Step 4 of 5 — Triggers

## Active Triggers

### T1 — On User Message (Always On)

| Field       | Value                              |
|-------------|------------------------------------|
| **Type**    | Conversational                     |
| **Status**  | ✅ Always On                       |
| **Channel** | Telegram, Web Chat                 |

**Sample User Queries This Trigger Handles:**

- "Show me last week's digest"
- "How many issues did the team close last week?"
- "What was the PR count for week 17?"
- "Query the digest for 2026-W15"
- "Did the digest run this Monday?"

---

### T2 — Scheduled: Weekly Digest

| Field           | Value                              |
|-----------------|------------------------------------|
| **Type**        | Scheduled                          |
| **Status**      | ✅ Active                          |
| **Frequency**   | Every Monday                       |
| **Time**        | 08:00 AM UTC                       |
| **Cron**        | `0 8 * * 1`                        |

**What It Does:**

- Generates a unique `run_id` for the execution
- Fetches all Linear issues closed by the configured team in the past 7 days
- Fetches all GitHub PRs merged in the configured repository in the past 7 days
- Aggregates issue count and PR count into a weekly metrics snapshot
- Writes metrics to `result_weekly_metrics` (upsert on `week_key`, `team_id`)
- Formats a concise digest message with emoji and bold week identifier
- Delivers the digest to the configured Telegram chat via the native `message()` tool
- Archives the digest text and metadata to `result_digest_reports` (upsert on `report_key`)

---

## Trigger Summary

| Trigger ID | Type       | Frequency             | Status |
|------------|------------|-----------------------|--------|
| T1         | User Msg   | Always on             | ✅     |
| T2         | Scheduled  | Every Monday 08:00 UTC | ✅    |
