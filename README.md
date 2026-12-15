# fuseraft-evals

End-to-end evals for [fuseraft](https://github.com/fuseraft/fuseraft-cli)'s multi-agent teams. Three teams (greenfield, SWE and brownfield) build and then extend a small "weather CLI" from a set of task briefs, and [`fuseraft eval`](https://fuseraft.ai/fuseraft-cli/evals/) scores each run. We run the suite against fuseraft-cli changes to catch orchestration regressions: routing, gates, failure handling and context management.

## Prerequisites

- The `fuseraft` CLI on `PATH` (build it from [fuseraft-cli](https://github.com/fuseraft/fuseraft-cli) with `./build.sh`).
- `jq`, for `run-evals.sh`'s summary generation.
- fuseraft-cli 1.47.0 or later: the team files declare `version: 1`.
- An x.ai API key, in `XAI_API_KEY` or saved in fuseraft's keychain. The teams use `grok-4.3`, set once in each team file's `models:` block. That's just what the suite was tuned on; fuseraft works with any provider, so change the `grok` alias to eval another (see [Model selection](#model-selection)).

## Layout

```
.fuseraft/
├── config/                 # One team file per pipeline: agents, prompts, flow, gates (fixed)
│   ├── greenfield/         # team.yaml — Greenfield: Preflight -> Planner -> Developer -> Tester -> Reviewer
│   ├── swe/                # team.yaml — SWE: Planner -> PlannerCritic -> Developer -> Tester -> Reviewer (+ Verifier)
│   └── brownfield/         # team.yaml — Brownfield: Archaeologist -> Planner -> Developer -> Reviewer
├── evals/
│   ├── suite.yaml          # Eval cases: which orchestration + task brief + pass criteria (fixed)
│   ├── tasks/              # Task briefs (markdown) given to the agent team (fixed)
│   └── results/            # Per-case run results (jsonl) — generated, gitignored, kept across runs
├── tests/                  # Tester agent's test scripts + fixtures — generated, cleared between runs
├── knowledge/              # Agent-accumulated decisions/objectives/repository notes — generated
├── docs/                   # Agent-authored reference docs (e.g. worked examples) — generated
└── artifacts/              # Generated reports (e.g. test-report.json) — generated, cleared between runs
```

`config/` and `evals/` (suite + task briefs) are the sandbox's fixed design — hand-authored and not touched by runs. Every agent in `config/*/team.yaml` explicitly declares `sees: conversation`, so it sees the full shared session transcript rather than fuseraft-cli's `sees: handoff` default (the task or handoff note, the artifacts it `reads`, and its own recent turns) — these configs were authored and tuned against full-transcript visibility, so the declaration is required to keep results comparable across fuseraft-cli versions.

Everything else is per-run agent output, written under the write scopes granted by `security.fileSystemPermissions` in each `team.yaml`: agents may write to `workspace/` (the actual CLI code, created by the run), `.fuseraft/tests/` (the Tester agent's test scripts and fixtures), and `.fuseraft/artifacts/` (reports like `test-report.json`). `.fuseraft/docs/` accumulates reference docs across runs.

`run-evals.sh` (see below) clears `.fuseraft/tests/`, `.fuseraft/artifacts/`, and `workspace/` automatically after every run, via `cleanup.sh`. `.fuseraft/evals/results/` is left alone on purpose — each run's JSONL + summary accumulate there as history; run `./cleanup.sh --all` if you want to discard that history too.

## Eval cases

| Case | Orchestration | Task | Tags | What it exercises |
|------|---------------|------|------|--------------------|
| `weather-cli-greenfield` | Greenfield | `weather-cli.md` | `greenfield`, `smoke` | Build the CLI from scratch |
| `weather-cli-swe` | SWE | `weather-cli-json-flag.md` | `swe`, `smoke` | Extend an existing CLI with full safeguards |
| `weather-cli-brownfield` | Brownfield | `weather-cli-add-city.md` | `brownfield`, `smoke` | Targeted one-entry change to existing code |
| `weather-cli-multi-city` | SWE | `weather-cli-multi-city.md` | `swe`, `complex` | Multi-value args, per-item loop, partial failure, aggregate exit code |
| `weather-cli-datafile-refactor` | Brownfield | `weather-cli-datafile-refactor.md` | `brownfield`, `complex` | Pure refactor (hardcoded dict -> external JSON) with byte-identical behavior |
| `weather-cli-unit-flag` | SWE | `weather-cli-unit-flag.md` | `swe`, `complex` | Data-schema extension, argparse choices validation, flag-conditional JSON keys |
| `weather-cli-case-insensitive` | Brownfield | `weather-cli-case-insensitive.md` | `brownfield`, `complex` | Case-insensitive normalization + first-occurrence dedup |

The `smoke` cases are the fast baseline (`fuseraft eval run .fuseraft/evals/suite.yaml --filter smoke`) — run these first when checking a fuseraft-cli change didn't regress anything before spending the time on the `complex` cases.

## Model selection

Each team file defines one model alias, `grok` (`grok-4.3` on x.ai), and all 16 agents use it with `model: grok`. To eval another model, change the alias. To run a mixed team, with a cheap, fast model on mechanical roles and a stronger one on judgment-heavy ones, add a second alias under `models:` and point those agents at it.

What to weigh per role:

- **Mechanical/leaf roles** (`Preflight`, `Archaeologist`'s one-time recon) — a fixed, low-ambiguity job (check the environment, list files) with light reasoning. Good candidates for your cheapest/fastest model.
- **Planning roles** (`Planner`, `PlannerCritic`) — need to hold the whole task in mind and produce or critique a complete, unambiguous brief. Underpowered here shows up as an incomplete `files_to_change`/`execution_checklist` the Developer can't satisfy, or a Critic that rubber-stamps a bad brief. Worth your strongest reasoning model.
- **Developer** — the highest tool-call volume role (read/patch/write/shell_run in a loop) and the most exposed to instruction drift: in these evals we've directly observed a model skip its own explicit "always re-run verify_command" instruction and hand off on a fabricated "complete" self-report. Prioritize reliable function-calling and instruction adherence over raw code quality — a merely competent coder that actually runs its own verification beats a strong one that assumes success.
- **Gate roles** (`Reviewer`, `Verifier`, `Tester`) — these exist to catch the other roles' mistakes, so a model that's too agreeable defeats the point. In the latest results the Tester wrote its test report before running any tests. Look for models that resist premature approval and reliably produce the exact structured output the validators expect (`Reviewer` here must emit a fenced `json` review block before `APPROVED`; a model that drops formatting under pressure burns retries or aborts — see the `failureHandling` comment in `brownfield/team.yaml`).

Two things to budget for regardless of model:

- **Re-tune the model-specific knobs, not just `modelId`.** `maxRevisits`, `maxInTurnContextTokens`, and the `failureHandling` thresholds were tuned against grok-4.3's specific failure modes (e.g. `brownfield/team.yaml`'s comment on why its gate thresholds absorb grok-4.3's occasional malformed review turns). Swapping the model without revisiting these compares apples to a differently-tuned harness, not the models.
- **Run each case more than once before comparing models.** Same model, same config, same task: `weather-cli-datafile-refactor` took 10 turns in one of the latest runs and 5 in the other, and `weather-cli-swe` passed once and failed once. A single pass/fail per case isn't enough signal to say one model outperforms another — average over a handful of runs per case.

## Latest results

Two full-suite runs on 2026-12-14 (`20261214-202642` and `20261214-203817`), fuseraft-cli 1.47.0 @ `3feb934`, `grok-4.3`:

| Case | Run 1 | Run 2 | Turns | Duration | Tokens in (run 1 / run 2) |
|---|---|---|---|---|---|
| weather-cli-greenfield | PASS | PASS | 5 / 5 | 98s / 62s | 351K / 306K |
| weather-cli-swe | PASS | FAIL | 6 / 8 | 78s / 162s | 496K / 660K |
| weather-cli-brownfield | PASS | PASS | 5 / 8 | 65s / 100s | 304K / 453K |
| weather-cli-multi-city | PASS | PASS | 7 / 11 | 108s / 187s | 442K / 707K |
| weather-cli-datafile-refactor | PASS | PASS | 10 / 5 | 117s / 80s | 614K / 345K |
| weather-cli-unit-flag | PASS | PASS | 10 / 6 | 177s / 113s | 703K / 482K |
| weather-cli-case-insensitive | FAIL | PASS | 2 / 4 | 51s / 98s | 126K / 431K |

**12/14 passed** (6/7 each run). Each run took about 12–13 minutes and about 3.0–3.4M input tokens.

The two failures:

- **weather-cli-swe, run 2: the gate worked.** The Tester wrote `test-report.json` before running any tests. The `testReport` gate rejected it because its results cited commands that never ran. On the retry the Tester ran the tests but cited a combined command it hadn't run exactly, and the second rejection ended the run, since possible fabrication is a conflicting-evidence failure, which stops after 2 tries.
- **weather-cli-case-insensitive, run 1: looks like a fuseraft-cli bug.** The Archaeologist wrote both of its artifacts with `write_file_conventions` and `write_file_discovery_brief` and then handed off, but the `anyFileWritten` gate found no writes in that turn and blocked the handoff. Seven other runs of the same agent made the same calls and passed. This is being investigated in fuseraft-cli.

Results vary from run to run, so compare builds or models over at least two runs. Full run history (JSONL plus a summary per run) is kept in `.fuseraft/evals/results/`, which git ignores.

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
