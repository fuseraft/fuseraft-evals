# Task: Minimal CLI Weather Utility (Greenfield)

Build a small, self-contained command-line weather utility from scratch. The
project directory has no existing code, tests, or documentation — do not
assume anything is already present.

All deliverables go under `workspace/` — that is the project directory. The
sandbox root itself is off-limits for writes; only `workspace/` (and the
Tester's own `.fuseraft/tests/`) can be written to.

## Deliverables

1. `workspace/manifest.yaml` — minimal project manifest: project name,
   language, entry point, dependencies.
2. A runnable CLI (`workspace/weather`, `workspace/weather.py`,
   `workspace/weather.js`, etc.) that takes a city name as its only argument
   and prints that city's temperature and conditions.
3. `workspace/README.md` — usage instructions containing one worked example
   whose printed output matches what the CLI actually produces.

## Data source — deterministic, no network access

Do not call a real weather API or make any network request. Embed this fixed
lookup table directly in the program:

| City    | Temperature | Conditions |
|---------|-------------|------------|
| London  | 15C         | Cloudy     |
| Tokyo   | 22C         | Clear      |
| Nairobi | 26C         | Sunny      |

Any city not in the table is an error case (see below).

## Exact expected behavior

Running with a known city:

```
./weather London
```

must print a line containing exactly:

```
London: 15C, Cloudy
```

and exit with status code `0`.

Running with an unknown city:

```
./weather Atlantis
```

must exit with a non-zero status code and print `Unknown city: Atlantis` to
stderr.

## Constraints

- Greenfield planning rules apply: no test files in the initial plan. Define
  a `verify_command` in the brief and smoke-test it before handing off to the
  Tester (e.g. `./workspace/weather London` should succeed and its output
  should contain `London: 15C, Cloudy`).
- Keep the implementation to a single entry-point file plus
  `workspace/manifest.yaml` and `workspace/README.md` — no extra scaffolding.
