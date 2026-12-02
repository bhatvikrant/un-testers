#!/usr/bin/env bash
# Runs the web testers on UnFuel, UnMoney and UnSplit, signed in: one run per app.
#   ./un.sh                    all three apps, the four web personas each
#   ./un.sh unfuel unsplit     only these
#   PERSONAS=tom,arjun MODEL=haiku REF=my-branch ./un.sh unmoney
# Each app is started on the runner from its main branch (scripts/web/local_app.sh), on a test
# database. Reports: bash scripts/collect.sh <run id>
set -euo pipefail
[ $# -gt 0 ] || set -- unfuel unmoney unsplit
for app in "$@"; do
  case "$app" in unfuel | unmoney | unsplit) ;; *) echo "Unknown app: $app (unfuel, unmoney or unsplit)" >&2; exit 1 ;; esac
  gh workflow run agent-testers.yml -f android_personas=none -f ios_personas=none \
    -f web_personas="${PERSONAS:-all}" -f web_url=http://localhost:5173 -f brief="briefs/$app.md" \
    -f source_repo="bhatvikrant/$app" -f ref="${REF:-}" -f model="${MODEL:-sonnet}"
done
echo "Follow them: gh run list --workflow agent-testers.yml"
