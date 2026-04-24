#!/usr/bin/env bash
# Auto-generated script for digest-formatter
# DO NOT MODIFY — this script is executed verbatim by the OpenClaw agent
set -euo pipefail

SKILL_ID="digest-formatter"
export SKILL_ID
PROJECT_ROOT="${PROJECT_ROOT:-$(cd "$(dirname "$0")/../../.." && pwd)}"
export PROJECT_ROOT

# ── Environment validation ────────────────────────────────────────────────────
: "${RUN_ID:?ERROR: RUN_ID not set}"
: "${PG_CONNECTION_STRING:?ERROR: PG_CONNECTION_STRING not set}"
: "${ORG_ID:?ERROR: ORG_ID not set}"
: "${AGENT_ID:?ERROR: AGENT_ID not set}"

# ── File paths ────────────────────────────────────────────────────────────────
INPUT_FILE="/tmp/metrics-aggregator_${RUN_ID}.json"
OUTPUT_FILE="/tmp/digest-formatter_${RUN_ID}.json"
export INPUT_FILE OUTPUT_FILE

# ── Input validation ──────────────────────────────────────────────────────────
[ -s "${INPUT_FILE}" ] || { echo "ERROR: input missing: ${INPUT_FILE}" >&2; exit 1; }

# ── Main logic ────────────────────────────────────────────────────────────────
# Body pre-authored by the Scripter agent. See .pipeline/skill-logic.json.
# Format aggregated weekly metrics into a Telegram-ready digest message
# Reads: /tmp/metrics-aggregator_${RUN_ID}.json (INPUT_FILE)
# Writes: OUTPUT_FILE (plain text) + DB upsert to result_digest_reports

METRICS_FILE="/tmp/metrics-aggregator_${RUN_ID}.json"
if [ ! -f "$METRICS_FILE" ]; then
  echo "ERROR: Metrics file not found: $METRICS_FILE"
  exit 1
fi

# Step 1: Format the digest text
python3 - <<PY
import json, sys, os, datetime

metrics_path = "/tmp/metrics-aggregator_${RUN_ID}.json"
out_path     = os.environ["OUTPUT_FILE"]

with open(metrics_path) as f:
    records = json.load(f)

if not records:
    print("ERROR: Empty metrics file — cannot format digest", file=sys.stderr)
    sys.exit(1)

m = records[0]
week_key      = m.get('week_key', 'Unknown')
team_name     = m.get('team_name', m.get('team_id', 'Team'))
issues_closed  = m.get('issues_closed', 0)
prs_merged    = m.get('prs_merged', 0)
period_start  = m.get('period_start', '')[:10]  # YYYY-MM-DD
period_end    = m.get('period_end', '')[:10]

# Concise Telegram message (Markdown V1 safe — asterisks for bold, underscores for italic)
lines = [
    f"📊 *Weekly Engineering Digest — {week_key}*",
    f"Team: {team_name}",
    f"Period: {period_start} → {period_end}",
    "",
    f"✅ Linear issues closed: *{issues_closed}*",
    f"🔀 GitHub PRs merged:   *{prs_merged}*",
    "",
    "_Auto-generated every Monday at 08:00 UTC_"
]

digest = '\n'.join(lines)

with open(out_path, 'w') as f:
    f.write(digest)

print(f"Digest formatted: {len(digest)} chars, {len(lines)} lines")
PY

# Step 2: Build DB record JSON into a temp file, then persist via data_writer.py
DB_RECORD_FILE="/tmp/digest_db_record_${RUN_ID}.json"
python3 - <<PY2
import json, os, datetime

metrics_path  = "/tmp/metrics-aggregator_${RUN_ID}.json"
digest_path   = os.environ["OUTPUT_FILE"]
db_record_out = "/tmp/digest_db_record_${RUN_ID}.json"

with open(metrics_path) as f:
    metrics_records = json.load(f)
with open(digest_path) as f:
    content = f.read()

m = metrics_records[0] if metrics_records else {}
week_key     = m.get('week_key', 'unknown')
report_key   = f"{week_key}-weekly"
delivered_at = datetime.datetime.utcnow().strftime('%Y-%m-%dT%H:%M:%SZ')

db_record = [{
    "report_key":   report_key,
    "week_key":     week_key,
    "content":      content,
    "data_json":    json.dumps(m),
    "delivered_at": delivered_at
}]

with open(db_record_out, 'w') as f:
    json.dump(db_record, f)

print(f"DB record written: report_key={report_key}")
PY2

# Pattern 4: Persist to result_digest_reports via data_writer.py
python3 "${PROJECT_ROOT}/scripts/data_writer.py" write \
  --table result_digest_reports \
  --conflict "report_key" \
  --run-id "${RUN_ID}" \
  --records "$(cat "$DB_RECORD_FILE")"

# ── Output validation ─────────────────────────────────────────────────────────
[ -s "${OUTPUT_FILE}" ] || { echo "ERROR: output empty: ${OUTPUT_FILE}" >&2; exit 1; }

echo "OK: digest-formatter complete"
