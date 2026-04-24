#!/usr/bin/env bash
# Auto-generated script for metrics-aggregator
# DO NOT MODIFY — this script is executed verbatim by the OpenClaw agent
set -euo pipefail

SKILL_ID="metrics-aggregator"
export SKILL_ID
PROJECT_ROOT="${PROJECT_ROOT:-$(cd "$(dirname "$0")/../../.." && pwd)}"
export PROJECT_ROOT

# ── Environment validation ────────────────────────────────────────────────────
: "${RUN_ID:?ERROR: RUN_ID not set}"
: "${PG_CONNECTION_STRING:?ERROR: PG_CONNECTION_STRING not set}"
: "${ORG_ID:?ERROR: ORG_ID not set}"
: "${AGENT_ID:?ERROR: AGENT_ID not set}"
: "${LINEAR_TEAM_ID:?ERROR: LINEAR_TEAM_ID not set}"

# ── File paths ────────────────────────────────────────────────────────────────
INPUT_FILE="/tmp/linear-issue-fetcher_${RUN_ID}.json"
OUTPUT_FILE="/tmp/metrics-aggregator_${RUN_ID}.json"
export INPUT_FILE OUTPUT_FILE

# ── Input validation ──────────────────────────────────────────────────────────
[ -s "${INPUT_FILE}" ] || { echo "ERROR: input missing: ${INPUT_FILE}" >&2; exit 1; }

# ── Main logic ────────────────────────────────────────────────────────────────
# Body pre-authored by the Scripter agent. See .pipeline/skill-logic.json.
# Combine Linear issues and GitHub PRs into weekly metrics record
# Reads: /tmp/linear-issue-fetcher_${RUN_ID}.json and /tmp/github-pr-fetcher_${RUN_ID}.json
# Writes: OUTPUT_FILE (JSON array with one metrics row) + DB upsert
LINEAR_TEAM_ID="${LINEAR_TEAM_ID:?LINEAR_TEAM_ID is required}"
LINEAR_ISSUES_FILE="/tmp/linear-issue-fetcher_${RUN_ID}.json"
GITHUB_PRS_FILE="/tmp/github-pr-fetcher_${RUN_ID}.json"

# Verify input files exist
if [ ! -f "$LINEAR_ISSUES_FILE" ]; then
  echo "ERROR: Linear issues file not found: $LINEAR_ISSUES_FILE"
  exit 1
fi
if [ ! -f "$GITHUB_PRS_FILE" ]; then
  echo "ERROR: GitHub PRs file not found: $GITHUB_PRS_FILE"
  exit 1
fi

python3 - <<PY
import json, sys, os, datetime

linear_path = "/tmp/linear-issue-fetcher_${RUN_ID}.json"
github_path = "/tmp/github-pr-fetcher_${RUN_ID}.json"
out_path    = os.environ["OUTPUT_FILE"]
team_id     = os.environ["LINEAR_TEAM_ID"]

with open(linear_path) as f:
    linear_issues = json.load(f)
with open(github_path) as f:
    github_prs = json.load(f)

# Compute ISO week key (e.g. 2026-W17)
today = datetime.date.today()
year, week_num, _ = today.isocalendar()
week_key = f"{year}-W{week_num:02d}"

# Compute period bounds: Monday 00:00 UTC through Sunday 23:59:59 UTC
monday = today - datetime.timedelta(days=today.weekday())
sunday = monday + datetime.timedelta(days=6)
period_start = datetime.datetime.combine(monday, datetime.time.min).strftime('%Y-%m-%dT%H:%M:%SZ')
period_end   = datetime.datetime.combine(sunday, datetime.time(23, 59, 59)).strftime('%Y-%m-%dT%H:%M:%SZ')

metrics = [{
    "week_key":      week_key,
    "team_id":       team_id,
    "team_name":     team_id,  # Linear API does not return team name in this query; use ID as label
    "issues_closed": len(linear_issues),
    "prs_merged":    len(github_prs),
    "period_start":  period_start,
    "period_end":    period_end
}]

with open(out_path, 'w') as f:
    json.dump(metrics, f)

print(f"Metrics aggregated: week={week_key}, issues_closed={len(linear_issues)}, prs_merged={len(github_prs)}")
PY

# Pattern 4: Persist to result_weekly_metrics via data_writer.py
python3 "${PROJECT_ROOT}/scripts/data_writer.py" write \
  --table result_weekly_metrics \
  --conflict "week_key,team_id" \
  --run-id "${RUN_ID}" \
  --records "$(cat "$OUTPUT_FILE")"

# ── Output validation ─────────────────────────────────────────────────────────
[ -s "${OUTPUT_FILE}" ] || { echo "ERROR: output empty: ${OUTPUT_FILE}" >&2; exit 1; }

echo "OK: metrics-aggregator complete"
