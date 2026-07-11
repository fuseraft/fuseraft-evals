# Task: Add a --json Output Flag (SWE)

Extend the existing weather CLI (`weather.py`) with an optional `--json`
flag. This is a change to an existing, working codebase — do not rewrite
the file from scratch, and do not change any existing behavior when
`--json` is not passed.

## Deliverables

1. `weather.py` — add an optional `--json` flag to the existing argument
   parser.
2. A test covering the new flag, added alongside the existing tests in
   `.fuseraft/tests/`.
3. `README.md` — add one worked example demonstrating `--json` whose
   printed output matches what the CLI actually produces.

## Exact expected behavior

Without `--json` (existing behavior — must not change):

```
$ python weather.py London
London: 15C, Cloudy
```

exit code `0`.

With `--json`, for a known city:

```
$ python weather.py London --json
{"city": "London", "temperature_c": 15, "conditions": "Cloudy"}
```

Requirements for the JSON line:
- Exactly one line of output, printed to stdout.
- Keys in this order: `city`, `temperature_c`, `conditions`.
- `temperature_c` is a JSON integer (e.g. `15`, not `"15C"` or `15.0`).
- Exit code `0`.

With `--json` and an unknown city:

```
$ python weather.py Atlantis --json
```

Behavior must be unchanged from the non-JSON case: exit with a non-zero
status code and print `Unknown city: Atlantis` to stderr (not JSON — the
`--json` flag only affects the success-path output format).

## Constraints

- The existing lookup table (London, Tokyo, Nairobi) and all currently
  passing tests must keep passing unmodified.
- Use `patch_file` on `weather.py` and `README.md` — both already exist.
  Do not overwrite them wholesale.
- No new dependencies; Python's standard library `json` module is
  sufficient.
