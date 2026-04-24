# Review — Final Summary Before Deployment

## Agent Card

| Field              | Value                          |
|--------------------|--------------------------------|
| **Name**           | 📊 Linear Weekly Digest        |
| **ID**             | `linear-weekly-digest`         |
| **Version**        | 1.0.0                          |
| **Scope**          | Weekly digest of Linear issues closed and GitHub PRs merged, delivered via Telegram every Monday at 08:00 UTC |
| **Tone**           | Concise and informative        |
| **Model**          | claude-sonnet-4 (primary), claude-haiku-3 (fallback) |
| **Token Budget**   | 50,000 tokens/month            |

---

## Rules Summary

| Type               | Count                    |
|--------------------|--------------------------|
| Custom Rules       | 10                       |
| Inherited Org Rules| 5                        |
| **Total**          | **15**                   |

---

## Skills Summary

| Skill                     | Mode         |
|---------------------------|--------------|
| Data Writer               | 🟢 Auto      |
| Linear Issue Fetcher      | 🟢 Auto      |
| GitHub PR Fetcher         | 🟢 Auto      |
| Metrics Aggregator        | 🟢 Auto      |
| Digest Formatter          | 🟢 Auto      |
| Telegram Delivery         | 🟢 Auto      |

| Mode     | Count              |
|----------|--------------------|
| 🔴 HiTL | 0                  |
| 🟢 Auto | 6                  |
| **Total**| **6**              |

---

## Triggers Summary

| Trigger                    | Type       | Schedule              |
|----------------------------|------------|-----------------------|
| On User Message            | Conversational | Always on         |
| Weekly Digest              | Scheduled  | Every Monday 08:00 UTC (`0 8 * * 1`) |

---

## Access Summary

| Field                  | Value                          |
|------------------------|--------------------------------|
| **Teams**              | Engineering Team Lead, Agent Factory Admins |
| **Approver (default)** | N/A — no HiTL steps            |
| **Approver (elevated)**| N/A — no HiTL steps            |
| **Approval SLA**       | N/A — fully automated          |

---

## ⚠️ Deployment Warnings

```
┌─────────────────────────────────────────────────────────────┐
│                                                             │
│  ✅  0 skills require Human-in-the-Loop approval           │
│      This agent is fully automated.                         │
│                                                             │
│  ⚠️  6 environment variables must be configured before      │
│      the first run:                                         │
│                                                             │
│     • LINEAR_API_KEY    — Linear personal API key          │
│     • LINEAR_TEAM_ID    — Linear team identifier           │
│     • GITHUB_TOKEN      — GitHub personal access token     │
│     • GITHUB_REPO       — Target repo (owner/repo format)  │
│     • TELEGRAM_CHAT_ID  — Recipient Telegram chat/user ID  │
│     • PG_CONNECTION_STRING — PostgreSQL connection string  │
│                                                             │
│  ⚠️  Database tables must be provisioned on first deploy:   │
│                                                             │
│     python3 scripts/data_writer.py provision               │
│                                                             │
│  ℹ️   Cron is registered automatically by setup.sh          │
│      Schedule: Every Monday at 08:00 UTC (0 8 * * 1)       │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## Deployment Actions

| Action                                  | Status    |
|-----------------------------------------|-----------|
| [← Edit] Go back and modify any step   | Available |
| [🚀 Create Agent] Deploy and activate   | Ready     |

---

## Post-Deployment Checklist

- [ ] Set `LINEAR_API_KEY` in your `.env` file — Personal API key from Linear settings → API → Personal API keys
- [ ] Set `LINEAR_TEAM_ID` in your `.env` file — Found in Linear team settings URL or via API
- [ ] Set `GITHUB_TOKEN` in your `.env` file — Fine-grained PAT with `pull_requests: read` permission on the target repo
- [ ] Set `GITHUB_REPO` in your `.env` file — Format: `owner/repository-name`
- [ ] Set `TELEGRAM_CHAT_ID` in your `.env` file — Your Telegram user ID or group chat ID
- [ ] Set `PG_CONNECTION_STRING` in your `.env` file — PostgreSQL connection string (e.g. `postgresql://user:pass@host:5432/dbname`)
- [ ] Run `python3 scripts/data_writer.py provision` to create database tables
- [ ] Verify cron registration: `openclaw cron list` — should show `linear-weekly-digest` with schedule `0 8 * * 1`
- [ ] Trigger a manual test run: `openclaw cron run --name linear-weekly-digest`
- [ ] Check Telegram for the test digest message
- [ ] Verify rows in `result_weekly_metrics` and `result_digest_reports` via `python3 scripts/data_writer.py query --table result_weekly_metrics --limit 1`
