---
name: github-pr-fetcher
version: 1.0.0
description: "Fetches pull requests merged in the past 7 days using the GitHub REST API"
user-invocable: false
metadata:
  openclaw:
    requires:
      bins: [bash, python3, curl, jq, date]
      env: [GITHUB_TOKEN, GITHUB_REPO, PG_CONNECTION_STRING, ORG_ID, AGENT_ID, RUN_ID]
    primaryEnv: GITHUB_TOKEN
---

# Github Pr Fetcher

## I/O Contract

- **Input:** `/tmp/data-writer_${RUN_ID}.json`
- **Output:** `/tmp/github-pr-fetcher_${RUN_ID}.json`

## Execute

```bash
bash {baseDir}/scripts/run.sh
```
