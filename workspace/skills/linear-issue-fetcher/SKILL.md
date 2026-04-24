---
name: linear-issue-fetcher
version: 1.0.0
description: "Fetches issues closed in the past 7 days for the specified team using the Linear GraphQL API with a personal API key"
user-invocable: false
metadata:
  openclaw:
    requires:
      bins: [bash, python3, curl, jq, date]
      env: [LINEAR_API_KEY, LINEAR_TEAM_ID, PG_CONNECTION_STRING, ORG_ID, AGENT_ID, RUN_ID]
    primaryEnv: LINEAR_API_KEY
---

# Linear Issue Fetcher

## I/O Contract

- **Input:** `/tmp/data-writer_${RUN_ID}.json`
- **Output:** `/tmp/linear-issue-fetcher_${RUN_ID}.json`

## Execute

```bash
bash {baseDir}/scripts/run.sh
```
