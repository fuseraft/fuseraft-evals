# Task: Fahrenheit Support via --unit Flag (SWE)

Extend the existing weather CLI (`weather.py`) with an optional
`--unit {c,f}` flag (default `c`) that selects the temperature unit for
every city printed in that invocation. This is a change to an existing,
working codebase — extend `cities.json` and the existing per-city loop;
do not restructure unrelated code.

## Deliverables

1. `cities.json` — add a `temperature_f` integer field to every existing
   city entry, using **exactly** these precomputed values (do not compute
   your own conversion — use these numbers verbatim):

   | City    | temperature_f |
   |---------|----------------|
   | London  | 59             |
   | Tokyo   | 72             |
   | Nairobi | 79             |
   | Paris   | 54             |

   Every existing field (`temperature_c`, `conditions`) must be
   unchanged.

2. `weather.py` — add `--unit` as an optional argument restricted to
   exactly the values `c` and `f` (use argparse's `choices=["c", "f"]`
   or equivalent), defaulting to `c` when omitted. An invalid value
   (anything other than `c` or `f`) must cause the program to exit with
   status code `2` (argparse's standard behavior for an invalid choice —
   do not add custom validation logic for this).

3. Tests covering `--unit f` for a single city, `--unit f` combined with
   multiple cities, `--unit f` combined with `--json`, and confirmation
   that omitting `--unit` (or passing `--unit c`) still produces the
   exact current Celsius output — added alongside the existing tests in
   `.fuseraft/tests/`.

4. `README.md` — add one worked example demonstrating `--unit f`, whose
   printed output matches what the CLI actually produces.

## Exact expected behavior

Default / `--unit c` (existing behavior — must not change):

```
$ python weather.py London
London: 15C, Cloudy
```

`--unit f`, single city:

```
$ python weather.py London --unit f
London: 59F, Cloudy
```

`--unit f`, multiple cities — each city uses its own Fahrenheit value,
one line per city in the order given:

```
$ python weather.py London Tokyo --unit f
London: 59F, Cloudy
Tokyo: 72F, Clear
```

`--unit f` combined with `--json` — the JSON key changes from
`temperature_c` to `temperature_f`; key order stays `city`,
`temperature_<unit>`, `conditions`:

```
$ python weather.py London --unit f --json
{"city": "London", "temperature_f": 59, "conditions": "Cloudy"}
```

`--unit c --json` (explicit default) must produce the exact existing
JSON shape:

```
$ python weather.py London --unit c --json
{"city": "London", "temperature_c": 15, "conditions": "Cloudy"}
```

Unknown cities are unaffected by `--unit` — same stderr message, same
exit-code semantics as today, regardless of which unit was requested.

## Constraints

- Every currently passing test must keep passing unmodified.
- Use `patch_file` on `weather.py`, `cities.json`, and `README.md` — all
  three already exist. Do not overwrite them wholesale.
- No new dependencies.
