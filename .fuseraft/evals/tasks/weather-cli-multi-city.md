# Task: Multi-City Support (SWE)

Extend the existing weather CLI (`weather.py`) to accept one or more city
names in a single invocation, instead of exactly one. This is a change to
an existing, working codebase — preserve the current single-city,
`--json`, and unknown-city behaviors exactly; only the argument-count
handling and the per-city loop are new.

## Deliverables

1. `weather.py` — accept one or more positional `city` arguments
   (`argparse` `nargs="+"` or equivalent). Process each city in the exact
   order given on the command line.
2. Tests covering multi-city known, mixed known/unknown, and multi-city
   `--json`, added alongside the existing tests in `.fuseraft/tests/`.
3. `README.md` — add one worked example demonstrating multiple cities in
   one invocation, whose printed output matches what the CLI actually
   produces.

## Exact expected behavior

Single city (existing behavior — must not change):

```
$ python weather.py London
London: 15C, Cloudy
```

exit code `0`.

Multiple known cities — one line per city, in the order given, to
stdout:

```
$ python weather.py London Tokyo Paris
London: 15C, Cloudy
Tokyo: 22C, Clear
Paris: 12C, Rainy
```

exit code `0`.

Mixed known and unknown cities — known cities still print their line to
stdout in order; each unknown city prints `Unknown city: <name>` to
stderr; processing continues through the full argument list (an unknown
city does not stop later cities from being processed):

```
$ python weather.py London Atlantis Nairobi
London: 15C, Cloudy
Nairobi: 26C, Sunny
```

(stderr contains exactly one line: `Unknown city: Atlantis`)

exit code `1` (non-zero whenever at least one city in the list was
unknown; `0` only when every city given was known).

Multiple cities with `--json` — one JSON line per known city, in the
order given, same object shape as the existing single-city `--json`
output; unknown cities still only produce the plain
`Unknown city: <name>` stderr line (never a JSON error object):

```
$ python weather.py London Tokyo --json
{"city": "London", "temperature_c": 15, "conditions": "Cloudy"}
{"city": "Tokyo", "temperature_c": 22, "conditions": "Clear"}
```

## Constraints

- The existing lookup table (London, Tokyo, Nairobi, Paris) and every
  currently passing test must keep passing unmodified.
- Use `patch_file` on `weather.py` and `README.md` — both already exist.
  Do not overwrite them wholesale.
- No new dependencies.
- Do not change the `--json` object shape or key order for any single
  city — only the number of lines printed changes when multiple cities
  are given.
