#!/usr/bin/env bash
# Runs the full eval suite, persists a timestamped JSONL + Markdown summary
# under .fuseraft/evals/results/, then clears the ephemeral per-run dirs
# (workspace/, .fuseraft/tests/, .fuseraft/artifacts/) so the next run starts clean.
set -uo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

if ! command -v fuseraft >/dev/null 2>&1; then
    echo "error: 'fuseraft' not found on PATH" >&2
    exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
    echo "error: 'jq' not found on PATH (needed to build the summary report)" >&2
    exit 1
fi

SUITE="${1:-.fuseraft/evals/suite.yaml}"
RESULTS_DIR=".fuseraft/evals/results"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
RESULTS_FILE="${RESULTS_DIR}/${TIMESTAMP}.jsonl"
SUMMARY_FILE="${RESULTS_DIR}/${TIMESTAMP}-summary.md"

mkdir -p "$RESULTS_DIR"

fuseraft eval run "$SUITE" -o "$RESULTS_FILE" --ci
RUN_STATUS=$?

if [[ -s "$RESULTS_FILE" ]]; then
    jq -r -s --arg timestamp "$TIMESTAMP" --arg suite "$SUITE" '
        (length)                              as $total   |
        ([.[] | select(.passed)] | length)    as $passed  |
        ($total - $passed)                    as $failed  |
        ([.[] | .duration_ms]          | add // 0) as $total_ms  |
        ([.[] | .total_input_tokens]   | add // 0) as $total_in  |
        ([.[] | .total_output_tokens]  | add // 0) as $total_out |
        "# Eval Suite Summary\n"
        + "\nRun: \($timestamp)  \nSuite: \($suite)\n"
        + "\n| Case | Result | Turns | Duration | Tokens (in/out) |"
        + "\n|---|---|---|---|---|"
        + "\n" + ([.[] | "| \(.case_id) | \(if .passed then "PASS" else "FAIL" end) | \(.total_turns) | \((.duration_ms/1000*10|round)/10)s | \(.total_input_tokens) / \(.total_output_tokens) |"] | join("\n"))
        + "\n\n**\($passed)/\($total) passed**" + (if $failed > 0 then " — \($failed) failed" else "" end) + "  "
        + "\nTotal duration: \(($total_ms/1000*10|round)/10)s  "
        + "\nTotal tokens: in \($total_in) / out \($total_out)\n"
        + (if $failed > 0 then
            "\n## Failures\n\n" + ([.[] | select(.passed | not) | "- **\(.case_id)** (session \(.session_id)): \((.failure_reasons // ["unknown"]) | join("; "))"] | join("\n")) + "\n"
          else "" end)
    ' "$RESULTS_FILE" > "$SUMMARY_FILE"
else
    echo "# Eval Suite Summary

Run: ${TIMESTAMP}
Suite: ${SUITE}

No results were recorded — the suite likely failed to load. Check the console output above." > "$SUMMARY_FILE"
fi

echo
cat "$SUMMARY_FILE"
echo
echo "Results  → ${RESULTS_FILE}"
echo "Summary  → ${SUMMARY_FILE}"

rm -rf workspace
find .fuseraft/tests -mindepth 1 -delete 2>/dev/null
find .fuseraft/artifacts -mindepth 1 -delete 2>/dev/null

exit "$RUN_STATUS"
