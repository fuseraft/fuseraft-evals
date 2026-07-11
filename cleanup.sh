#!/usr/bin/env bash
# Clears the sandbox's ephemeral per-run output dirs: workspace/, .fuseraft/tests/,
# and .fuseraft/artifacts/. Pass --all to also clear .fuseraft/evals/results/ (run
# history), which is otherwise kept — see README.md's Layout section for why.
set -uo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

CLEAR_RESULTS=false
for arg in "$@"; do
    case "$arg" in
        --all) CLEAR_RESULTS=true ;;
        -h|--help)
            echo "Usage: $(basename "$0") [--all]"
            echo "  (default)  clear workspace/, .fuseraft/tests/, .fuseraft/artifacts/"
            echo "  --all      also clear .fuseraft/evals/results/ (run history)"
            exit 0
            ;;
        *)
            echo "error: unknown argument '$arg' (see --help)" >&2
            exit 1
            ;;
    esac
done

rm -rf workspace
find .fuseraft/tests -mindepth 1 -delete 2>/dev/null
find .fuseraft/artifacts -mindepth 1 -delete 2>/dev/null
echo "Cleared workspace/, .fuseraft/tests/, .fuseraft/artifacts/"

if [[ "$CLEAR_RESULTS" == true ]]; then
    find .fuseraft/evals/results -mindepth 1 -delete 2>/dev/null
    echo "Cleared .fuseraft/evals/results/ (run history)"
fi
