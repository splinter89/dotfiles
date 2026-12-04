#!/usr/bin/env bash
# Breaking-change check for a Lighthouse GraphQL schema
#
# Usage:
#   schema-diff.sh save    Print the current schema and store it as the baseline
#   schema-diff.sh diff    Print the current schema and diff it against the baseline
#
# Exit codes for diff: 0 = unchanged, 1 = changed, 2 = error
#
# Environment:
#   ARTISAN          Command that runs artisan (default: "php artisan")
#                    Docker example: ARTISAN="docker compose exec -T app php artisan"
#   SCHEMA_BASELINE  Baseline file (default: /tmp/<project>-schema-baseline.graphql)
#
# Changes only the baseline file. It never touches git state or the working tree.

set -euo pipefail

ARTISAN="${ARTISAN:-php artisan}"
project="$(basename "$(git rev-parse --show-toplevel 2>/dev/null || pwd)")"
BASELINE="${SCHEMA_BASELINE:-/tmp/${project}-schema-baseline.graphql}"

print_schema() {
  # A stale schema cache would hide the change under test
  $ARTISAN lighthouse:clear-schema-cache >/dev/null
  $ARTISAN lighthouse:print-schema --sort
}

case "${1:-}" in
  save)
    print_schema >"$BASELINE"
    echo "Baseline saved: $BASELINE" >&2
    ;;
  diff)
    if [[ ! -f "$BASELINE" ]]; then
      echo "No baseline at $BASELINE. Run '$0 save' first." >&2
      exit 2
    fi
    current="$(mktemp)"
    trap 'rm -f "$current"' EXIT
    print_schema >"$current"
    if diff -u --label baseline --label current "$BASELINE" "$current"; then
      echo "SCHEMA UNCHANGED" >&2
    else
      echo "SCHEMA CHANGED: review the diff for breaking changes" >&2
      exit 1
    fi
    ;;
  *)
    echo "Usage: $0 save|diff" >&2
    exit 2
    ;;
esac
