#!/bin/bash
# gotify.sh - Send notifications via Gotify
# Usage: gotify.sh "title" "message" [priority] OR echo "message" | gotify.sh "title" -
# Priority: 1-3 = low (chat), 5-7 = medium (cron/research), 8-10 = high (urgent)

set -euo pipefail

TITLE="${1:-Baud}"

# Handle stdin input
if [ "${2:-}" = "-" ]; then
    MESSAGE="$(cat)"
else
    MESSAGE="${2:-No message}"
fi

PRIORITY="${3:-3}"

# Format as JSON using Python
JSON_DATA="$(python3 -c "
import json, sys
try:
    title = sys.argv[1]
    message = sys.argv[2]
    priority = int(sys.argv[3])
    print(json.dumps({
        'title': title,
        'message': message,
        'priority': priority
    }))
except Exception as e:
    print(json.dumps({
        'title': 'Error',
        'message': f'JSON formatting failed: {e}',
        'priority': 10
    }))
    sys.exit(1)
" "$TITLE" "$MESSAGE" "$PRIORITY")"

# Remove trailing slash from URL if present
CLEAN_URL="${GOTIFY_URL%/}"
FULL_URL="${CLEAN_URL}/message"

curl -s -X POST "$FULL_URL" \
  -H "X-Gotify-Key: $GOTIFY_APP_TOKEN" \
  -H "Content-Type: application/json" \
  -d "$JSON_DATA" > /dev/null 2>&1

echo "OK"
