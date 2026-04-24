#!/usr/bin/env bash
# Auto-generated script for github-pr-fetcher
# DO NOT MODIFY — this script is executed verbatim by the OpenClaw agent
set -euo pipefail

SKILL_ID="github-pr-fetcher"
export SKILL_ID
PROJECT_ROOT="${PROJECT_ROOT:-$(cd "$(dirname "$0")/../../.." && pwd)}"
export PROJECT_ROOT

# ── Environment validation ────────────────────────────────────────────────────
: "${RUN_ID:?ERROR: RUN_ID not set}"
: "${PG_CONNECTION_STRING:?ERROR: PG_CONNECTION_STRING not set}"
: "${ORG_ID:?ERROR: ORG_ID not set}"
: "${AGENT_ID:?ERROR: AGENT_ID not set}"
: "${GITHUB_TOKEN:?ERROR: GITHUB_TOKEN not set}"
: "${GITHUB_REPO:?ERROR: GITHUB_REPO not set}"

# ── File paths ────────────────────────────────────────────────────────────────
INPUT_FILE="/tmp/data-writer_${RUN_ID}.json"
OUTPUT_FILE="/tmp/github-pr-fetcher_${RUN_ID}.json"
export INPUT_FILE OUTPUT_FILE

# ── Input validation ──────────────────────────────────────────────────────────
[ -s "${INPUT_FILE}" ] || { echo "ERROR: input missing: ${INPUT_FILE}" >&2; exit 1; }

# ── Main logic ────────────────────────────────────────────────────────────────
# Body pre-authored by the Scripter agent. See .pipeline/skill-logic.json.
# Fetch GitHub PRs merged in the past 7 days for the configured repo
# Auth: Bearer token via GITHUB_TOKEN
GITHUB_TOKEN="${GITHUB_TOKEN:?GITHUB_TOKEN is required}"
GITHUB_REPO="${GITHUB_REPO:?GITHUB_REPO is required}"

# Calculate week start (7 days ago) in ISO 8601 UTC
WEEK_START=$(date -u -d '7 days ago' +%Y-%m-%dT00:00:00Z 2>/dev/null \
  || date -u -v-7d +%Y-%m-%dT00:00:00Z)

# Fetch closed PRs sorted by updated desc, up to 100 per page
HTTP_STATUS=$(curl -sS -o "/tmp/github_pr_fetcher_raw_${RUN_ID}.json" -w "%{http_code}" \
  -X GET "https://api.github.com/repos/${GITHUB_REPO}/pulls?state=closed&sort=updated&direction=desc&per_page=100" \
  -H "Authorization: Bearer ${GITHUB_TOKEN}" \
  -H "Accept: application/vnd.github+json" \
  -H "X-GitHub-Api-Version: 2022-11-28")

if [ "$HTTP_STATUS" != "200" ]; then
  echo "ERROR: GitHub API returned HTTP $HTTP_STATUS"
  cat "/tmp/github_pr_fetcher_raw_${RUN_ID}.json"
  exit 1
fi

# Filter client-side: only PRs with merged_at >= WEEK_START
# Extract: number, title, mergedAt, author login
jq --arg week_start "$WEEK_START" \
  '[.[] | select(.merged_at != null and .merged_at >= $week_start) | {number: .number, title: .title, mergedAt: .merged_at, author: .user.login}]' \
  "/tmp/github_pr_fetcher_raw_${RUN_ID}.json" > "$OUTPUT_FILE"

RECORD_COUNT=$(jq 'length' "$OUTPUT_FILE")
echo "Fetched $RECORD_COUNT merged GitHub PRs since ${WEEK_START}"

# ── Output validation ─────────────────────────────────────────────────────────
[ -s "${OUTPUT_FILE}" ] || { echo "ERROR: output empty: ${OUTPUT_FILE}" >&2; exit 1; }

echo "OK: github-pr-fetcher complete"
