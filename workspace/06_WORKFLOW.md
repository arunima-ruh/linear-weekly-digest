# Workflow — End-to-End Process Flow

## Complete Workflow

```
┌──────────────────────────────────────────────────────────────────────────┐
│                                                                          │
│   PHASE 1: TRIGGER                                                       │
│                                                                          │
│   Monday 08:00 UTC — cron fires (0 8 * * 1)        ← [Trigger: T2]      │
│           ↓                                                              │
│   Generate unique run_id (run-<8-char-hex>)         ← [Auto]            │
│           ↓                                                              │
│   Validate required env vars (all 6 must be set)    ← [Auto]            │
│           ↓                                                              │
│   If any required var is missing → abort, notify Telegram with error    │
│   If all vars present → proceed to Phase 2                              │
│                                                                          │
├──────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│   PHASE 2: DATA INGESTION (parallel)                                     │
│                                                                          │
│   ┌─────────────────────────────┐  ┌──────────────────────────────────┐  │
│   │  linear-issue-fetcher       │  │  github-pr-fetcher               │  │
│   │                             │  │                                  │  │
│   │  POST api.linear.app/graphql│  │  GET api.github.com/repos/.../   │  │
│   │  Filter: completedAt >= 7d  │  │  Filter: merged_at >= 7d ago     │  │
│   │  Output: /tmp/linear_*.json │  │  Output: /tmp/github_prs_*.json  │  │
│   └─────────────────────────────┘  └──────────────────────────────────┘  │
│           ↓ [Auto]                          ↓ [Auto]                     │
│   If HTTP != 200 → abort + notify   If HTTP != 200 → abort + notify     │
│   If no errors → continue           If no errors → continue             │
│                                                                          │
├──────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│   PHASE 3: AGGREGATION                                                   │
│                                                                          │
│   metrics-aggregator reads both /tmp output files  ← [Auto]             │
│           ↓                                                              │
│   Compute ISO week_key (e.g. 2026-W17)             ← [Auto]             │
│           ↓                                                              │
│   Build metrics row: { week_key, team_id, issues_closed, prs_merged,   │
│                        period_start, period_end }                        │
│           ↓                                                              │
│   Write to result_weekly_metrics via data_writer.py ← [Auto]            │
│           (upsert on week_key + team_id — idempotent)                   │
│           ↓                                                              │
│   Output: /tmp/metrics_${RUN_ID}.json                                   │
│                                                                          │
├──────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│   PHASE 4: FORMAT & DELIVER                                              │
│                                                                          │
│   digest-formatter reads /tmp/metrics_*.json       ← [Auto]             │
│           ↓                                                              │
│   Generate Telegram message (≤10 lines, Markdown)  ← [Auto]             │
│           ↓                                                              │
│   Write to result_digest_reports via data_writer.py← [Auto]             │
│           (upsert on report_key — idempotent)                            │
│           ↓                                                              │
│   Output: /tmp/digest_${RUN_ID}.txt                                     │
│           ↓                                                              │
│   telegram-delivery sends message()                ← [Auto]             │
│   Target: TELEGRAM_CHAT_ID                                              │
│           ↓                                                              │
│   If delivery fails → log error, retry once        ← [Auto]             │
│   If retry fails → log failure (digest already archived in DB)          │
│                                                                          │
└──────────────────────────────────────────────────────────────────────────┘
```

## Exception Handling

| Exception                        | Agent Action                          | Escalation           |
|----------------------------------|---------------------------------------|----------------------|
| Missing required environment variable | Abort immediately, log which var is missing | Send failure message to TELEGRAM_CHAT_ID if it is set; otherwise log only |
| Linear API HTTP error (non-200) | Log HTTP status + response body, abort run | Send brief failure notice to Telegram |
| Linear GraphQL errors in response body | Log error array, abort run | Send brief failure notice to Telegram |
| GitHub API HTTP error (non-200) | Log HTTP status + response body, abort run | Send brief failure notice to Telegram |
| Empty Linear issues response (zero records) | Treat as valid data — digest reports "0 issues closed" | No escalation needed |
| Empty GitHub PRs response (zero records) | Treat as valid data — digest reports "0 PRs merged" | No escalation needed |
| metrics-aggregator input file missing | Abort, log which file is absent | Send failure notice to Telegram |
| data_writer.py write failure | Log error, abort remaining steps | Send failure notice to Telegram |
| Telegram delivery failure (first attempt) | Retry once after 5-second delay | If retry also fails, log failure — digest is already archived in DB |
