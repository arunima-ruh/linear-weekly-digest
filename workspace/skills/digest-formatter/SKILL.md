---
name: digest-formatter
version: 1.0.0
description: "Formats aggregated metrics into a concise 5-10 line Telegram-ready message, writes to result_digest_reports"
user-invocable: false
metadata:
  openclaw:
    requires:
      bins: [bash, python3]
      env: [PG_CONNECTION_STRING, ORG_ID, AGENT_ID, RUN_ID]
    primaryEnv: PG_CONNECTION_STRING
---

# Digest Formatter

## I/O Contract

- **Input:** `/tmp/metrics-aggregator_${RUN_ID}.json`
- **Output:** `/tmp/digest-formatter_${RUN_ID}.json`
- **DB Write:** `result_digest_reports` via `scripts/data_writer.py` (conflict: report_key)

## Execute

```bash
bash {baseDir}/scripts/run.sh
```
