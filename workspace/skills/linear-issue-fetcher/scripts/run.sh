#!/usr/bin/env bash
# Auto-generated script for linear-issue-fetcher
# DO NOT MODIFY — this script is executed verbatim by the OpenClaw agent
set -euo pipefail

SKILL_ID="linear-issue-fetcher"
export SKILL_ID
PROJECT_ROOT="${PROJECT_ROOT:-$(cd "$(dirname "$0")/../../.." && pwd)}"
export PROJECT_ROOT

# ── Environment validation ────────────────────────────────────────────────────
: "${RUN_ID:?ERROR: RUN_ID not set}"
: "${PG_CONNECTION_STRING:?ERROR: PG_CONNECTION_STRING not set}"
: "${ORG_ID:?ERROR: ORG_ID not set}"
: "${AGENT_ID:?ERROR: AGENT_ID not set}"
: "${LINEAR_API_KEY:?ERROR: LINEAR_API_KEY not set}"
: "${LINEAR_TEAM_ID:?ERROR: LINEAR_TEAM_ID not set}"

# ── File paths ────────────────────────────────────────────────────────────────
INPUT_FILE="/tmp/data-writer_${RUN_ID}.json"
OUTPUT_FILE="/tmp/linear-issue-fetcher_${RUN_ID}.json"
export INPUT_FILE OUTPUT_FILE

# ── Input validation ──────────────────────────────────────────────────────────
[ -s "${INPUT_FILE}" ] || { echo "ERROR: input missing: ${INPUT_FILE}" >&2; exit 1; }

# ── Main logic ────────────────────────────────────────────────────────────────
# Body pre-authored by the Scripter agent. See .pipeline/skill-logic.json.
# Fetch Linear issues closed in the past 7 days for the configured team
# Auth: Bearer token via LINEAR_API_KEY
LINEAR_API_KEY="${LINEAR_API_KEY:?LINEAR_API_KEY is required}"
LINEAR_TEAM_ID="${LINEAR_TEAM_ID:?LINEAR_TEAM_ID is required}"

# Calculate week start (7 days ago) in ISO 8601 UTC
# GNU date (Linux): -d '7 days ago'; BSD date (macOS): -v-7d
WEEK_START=$(date -u -d '7 days ago' +%Y-%m-%dT00:00:00.000Z 2>/dev/null \
  || date -u -v-7d +%Y-%m-%dT00:00:00.000Z)

# Build GraphQL JSON payload safely via python3 to avoid shell escaping issues
PAYLOAD_FILE="/tmp/linear_payload_${RUN_ID}.json"
python3 -c "
import json, os, sys
team_id    = os.environ['LINEAR_TEAM_ID']
week_start = sys.argv[1]
query = (
    '{ issues(filter: { '
    'team: { id: { eq: \"' + team_id + '\" } }, '
    'completedAt: { gte: \"' + week_start + '\" }, '
    'state: { type: { eq: \"completed\" } } }) '
    '{ nodes { id title completedAt assignee { name } } } }'
)
print(json.dumps({'query': query}))
" "$WEEK_START" > "$PAYLOAD_FILE"

HTTP_STATUS=$(curl -sS -o "/tmp/linear_issue_fetcher_raw_${RUN_ID}.json" -w "%{http_code}" \
  -X POST "https://api.linear.app/graphql" \
  -H "Authorization: Bearer ${LINEAR_API_KEY}" \
  -H "Content-Type: application/json" \
  -d @"$PAYLOAD_FILE")

if [ "$HTTP_STATUS" != "200" ]; then
  echo "ERROR: Linear GraphQL API returned HTTP $HTTP_STATUS"
  cat "/tmp/linear_issue_fetcher_raw_${RUN_ID}.json"
  exit 1
fi

# Check for GraphQL-level errors in the response body
if jq -e '.errors' "/tmp/linear_issue_fetcher_raw_${RUN_ID}.json" > /dev/null 2>&1; then
  echo "ERROR: Linear GraphQL returned errors:"
  jq '.errors' "/tmp/linear_issue_fetcher_raw_${RUN_ID}.json"
  exit 1
fi

# Extract issue nodes and flatten assignee.name into assigneeName
jq '[.data.issues.nodes[] | {id: .id, title: .title, completedAt: .completedAt, assigneeName: (.assignee.name // "Unassigned")}]' \
  "/tmp/linear_issue_fetcher_raw_${RUN_ID}.json" > "$OUTPUT_FILE"

RECORD_COUNT=$(jq 'length' "$OUTPUT_FILE")
echo "Fetched $RECORD_COUNT closed Linear issues since ${WEEK_START}"

# ── Output validation ─────────────────────────────────────────────────────────
[ -s "${OUTPUT_FILE}" ] || { echo "ERROR: output empty: ${OUTPUT_FILE}" >&2; exit 1; }

echo "OK: linear-issue-fetcher complete"
