---
name: metrics-aggregator
version: 1.0.0
description: "Combines Linear and GitHub data into weekly counts, writes to result_weekly_metrics via data-writer"
user-invocable: false
metadata:
  openclaw:
    requires:
      bins: [bash, python3, jq]
      env: [PG_CONNECTION_STRING, LINEAR_TEAM_ID, ORG_ID, AGENT_ID, RUN_ID]
    primaryEnv: PG_CONNECTION_STRING
---

# Metrics Aggregator

## I/O Contract

- **Input:** `/tmp/linear-issue-fetcher_${RUN_ID}.json`
- **Output:** `/tmp/metrics-aggregator_${RUN_ID}.json`
- **DB Write:** `result_weekly_metrics` via `scripts/data_writer.py` (conflict: week_key,team_id)

## Execute

```bash
bash {baseDir}/scripts/run.sh
```
