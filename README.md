# fuseraft sandbox

An eval sandbox for [fuseraft](https://github.com/fuseraft)'s multi-agent orchestration pipelines. The test subject is a small "weather CLI" project that different orchestration teams build and extend from a set of task briefs, so pipeline behavior can be exercised and scored end to end.

## Layout

```
.fuseraft/
├── config/                 # Orchestration + per-agent prompts/settings (fixed)
│   ├── greenfield/         # Greenfield: Preflight -> Planner -> Developer -> Tester -> Reviewer
│   ├── swe/                # SWE: Planner -> PlannerCritic -> Developer -> Tester -> Reviewer (+ Verifier)
│   └── brownfield/         # Brownfield: Archaeologist -> Planner -> Developer -> Reviewer (graph)
├── evals/
│   ├── suite.yaml          # Eval cases: which orchestration + task brief + pass criteria (fixed)
│   ├── tasks/              # Task briefs (markdown) given to the agent team (fixed)
│   └── results/            # Per-case run results (jsonl) — generated, cleared between runs
├── tests/                  # Tester agent's test scripts + fixtures — generated, cleared between runs
├── knowledge/              # Agent-accumulated decisions/objectives/repository notes — generated
└── artifacts/              # Generated reports (e.g. test-report.json) — generated, cleared between runs
```

`config/` and `evals/` (suite + task briefs) are the sandbox's fixed design — hand-authored and not touched by runs. 

Everything else is per-run agent output, written under the write scopes granted by `FileSystemPermissions` in each `orchestration.yaml`: agents may write to `workspace/` (the actual CLI code, created by the run), `.fuseraft/tests/` (the Tester agent's test scripts and fixtures), and `.fuseraft/artifacts/` (reports like `test-report.json`). `.fuseraft/knowledge/` accumulates agent decisions/objectives/repository notes across runs. 

`run-evals.sh` (see below) clears `.fuseraft/tests/`, `.fuseraft/artifacts/`, and `workspace/` automatically after every run, via `cleanup.sh`. `.fuseraft/evals/results/` is left alone on purpose — each run's JSONL + summary accumulate there as history; run `./cleanup.sh --all` if you want to discard that history too.

## Eval cases

| Case | Orchestration | Task | What it exercises |
|------|---------------|------|--------------------|
| `weather-cli-greenfield` | Greenfield | `weather-cli.md` | Build the CLI from scratch |
| `weather-cli-swe` | SWE | `weather-cli-json-flag.md` | Extend an existing CLI with full safeguards |
| `weather-cli-brownfield` | Brownfield | `weather-cli-add-city.md` | Targeted one-entry change to existing code |

Additional task briefs (`weather-cli-multi-city.md`, `weather-cli-unit-flag.md`, `weather-cli-case-insensitive.md`, `weather-cli-datafile-refactor.md`) exercise further extension and refactor scenarios.

## Running

Run the full suite with:

```
./run-evals.sh
```

This runs every case in `.fuseraft/evals/suite.yaml`, writes a timestamped `<run>.jsonl` and `<run>-summary.md` to `.fuseraft/evals/results/`, prints the summary, then clears `.fuseraft/tests/`, `.fuseraft/artifacts/`, and `workspace/`. It exits non-zero if any case failed. Pass an alternate suite file as the first argument: `./run-evals.sh path/to/other-suite.yaml`.

For finer control (filtering to one case/tag, a per-case timeout, etc.), call the `fuseraft` CLI directly:

```
fuseraft eval run .fuseraft/evals/suite.yaml --filter smoke
```

The generated CLI's own test report (from the Tester agent, not the eval harness) lands in `.fuseraft/artifacts/test-report.json` during the run — `run-evals.sh` clears it afterward along with the rest of the ephemeral output dirs.

To clear the ephemeral output dirs without running the suite (e.g. to reset the sandbox between manual experiments), run:

```
./cleanup.sh
```

Add `--all` to also wipe `.fuseraft/evals/results/` and discard prior run history.
