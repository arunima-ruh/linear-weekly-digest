# Step 2 of 5 — Rules

## Custom Agent Rules

| #    | Rule                  | Category        |
|------|-----------------------|-----------------|
| R1   | Always use `run_id` in every database write for full audit trail traceability | Data Integrity |
| R2   | Never modify, cancel, or close Linear issues — read-only access only | Safety |
| R3   | Never merge, close, or comment on GitHub pull requests — read-only access only | Safety |
| R4   | If the Linear API returns an error or empty dataset, abort the run and send a failure notice to the configured Telegram chat | Error Handling |
| R5   | If the GitHub API returns an error or empty dataset, abort the run and send a failure notice to the configured Telegram chat | Error Handling |
| R6   | The digest message must be ≤10 lines and contain only factual data — no editorialising | Output Quality |
| R7   | All database writes must go through `scripts/data_writer.py` — never raw SQL | Data Safety |
| R8   | Never expose API keys, tokens, or credentials in log output or Telegram messages | Security |
| R9   | Deliver the digest via the native `message()` tool only — never call the Telegram Bot API directly | Native Tool Preference |
| R10  | Use upsert (INSERT ON CONFLICT UPDATE) for all writes — every run must be idempotent | Data Integrity |

## Inherited Org Soul Rules (Cannot Be Removed)

| #    | Rule                  | Source          |
|------|-----------------------|-----------------|
| OS1  | Never perform DROP, DELETE, TRUNCATE, or ALTER TABLE operations on any database | Org Admin |
| OS2  | Never access or write to schemas outside the agent's own schema (`org_{ORG_ID}_a_{AGENT_ID}`) | Org Admin |
| OS3  | Never store credentials, API keys, or tokens in any file committed to the repository | Org Admin |
| OS4  | Respect API rate limits — add backoff/retry on HTTP 429 responses | Org Admin |
| OS5  | All external API calls must validate HTTP status codes and handle non-2xx responses explicitly | Org Admin |

## Rule Enforcement Summary

| Metric                  | Value                      |
|-------------------------|----------------------------|
| Total Custom Rules      | 10                         |
| Total Inherited Rules   | 5                          |
| **Total Active Rules**  | **15**                     |
| Max Allowed             | 20                         |
| Remaining Slots         | 5                          |

## Rule Categories Breakdown

| Category        | Count | Rule IDs              |
|-----------------|-------|-----------------------|
| Data Integrity  | 2     | R1, R10               |
| Safety          | 2     | R2, R3                |
| Error Handling  | 2     | R4, R5                |
| Output Quality  | 1     | R6                    |
| Data Safety     | 1     | R7                    |
| Security        | 1     | R8                    |
| Native Tool Preference | 1 | R9                 |
| Org-level Safety | 3   | OS1, OS2, OS3         |
| Org-level Reliability | 2 | OS4, OS5           |
