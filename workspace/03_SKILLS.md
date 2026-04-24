# Step 3 of 5 — Skills

## Plain English Description (Input)

```
Every Monday at 08:00 UTC, fetch all Linear issues closed by the configured team in the past 7 days
and all GitHub PRs merged in the configured repository in the past 7 days. Combine the counts into
a weekly metrics snapshot, format a concise Telegram digest (≤10 lines), and deliver it via DM.
Archive both the metrics and the digest text to PostgreSQL for historical reference.
```

## Added Skills

| #    | Skill ID                  | Skill Name               | Mode   | Risk Level | Description                |
|------|---------------------------|--------------------------|--------|------------|----------------------------|
| S1   | `data-writer`             | Data Writer              | Auto   | Low        | Handles all PostgreSQL upsert operations via scripts/data_writer.py with hardcoded safety guards |
| S2   | `linear-issue-fetcher`    | Linear Issue Fetcher     | Auto   | Low        | Fetches issues closed in the past 7 days for the specified team using the Linear GraphQL API |
| S3   | `github-pr-fetcher`       | GitHub PR Fetcher        | Auto   | Low        | Fetches pull requests merged in the past 7 days using the GitHub REST API |
| S4   | `metrics-aggregator`      | Metrics Aggregator       | Auto   | Medium     | Combines Linear and GitHub data into weekly counts, writes to result_weekly_metrics |
| S5   | `digest-formatter`        | Digest Formatter         | Auto   | Medium     | Formats aggregated metrics into a concise Telegram-ready message, writes to result_digest_reports |
| S6   | `telegram-delivery`       | Telegram Delivery        | Auto   | Low        | Sends the formatted digest as a Telegram DM using the native message() tool |

## Execution Mode Summary

| Mode  | Count          | Skill IDs                  |
|-------|----------------|----------------------------|
| HiTL  | 0              | None                       |
| Auto  | 6              | data-writer, linear-issue-fetcher, github-pr-fetcher, metrics-aggregator, digest-formatter, telegram-delivery |

## HiTL Skills — Approval Details

| Skill ID          | Action Requiring Approval        | Approver              |
|-------------------|----------------------------------|-----------------------|
| None              | This agent is fully automated — no human approval steps required | N/A |

## Skill Dependencies (Execution Order)

```
data-writer
    ↓
linear-issue-fetcher → github-pr-fetcher
    ↓                        ↓
         metrics-aggregator
               ↓
         digest-formatter
               ↓
        telegram-delivery
```

## Skills Not Found in Library — Custom Built

| Skill ID                  | Reason for Custom Build                |
|---------------------------|----------------------------------------|
| `linear-issue-fetcher`    | No ClawHub skill for Linear GraphQL API with team-scoped, date-filtered issue fetching |
| `github-pr-fetcher`       | No ClawHub skill for GitHub REST API merged-PR fetch with client-side date filtering |
| `metrics-aggregator`      | Domain-specific aggregation logic combining Linear + GitHub data with ISO week key generation |
| `digest-formatter`        | Custom Telegram message format with emoji, bold week identifier, and clean layout |

## ClawHub Skills Considered but Not Added

| Skill Name        | Relevance | Reason Not Added                    |
|-------------------|-----------|-------------------------------------|
| None — all suggestions accepted | N/A | No suitable ClawHub skills were found for Linear API, GitHub PR fetching, or this specific digest format |
