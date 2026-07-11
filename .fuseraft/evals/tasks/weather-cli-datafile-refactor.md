# Task: Move Lookup Data to an External File (Brownfield)

Refactor the existing weather CLI (`weather.py`) so the city lookup table
lives in a separate data file instead of being hardcoded in the script.
This is a pure refactor: every existing command must keep producing
**byte-identical output** to what it produces today. Do not add, remove,
or change any command-line behavior, flag, or feature while doing this.

## Deliverables

1. `cities.json` — a new file, in the same directory as `weather.py`,
   containing exactly this structure (one object per known city, keyed
   by city name):

   ```json
   {
     "London": {"temperature_c": 15, "conditions": "Cloudy"},
     "Tokyo": {"temperature_c": 22, "conditions": "Clear"},
     "Nairobi": {"temperature_c": 26, "conditions": "Sunny"},
     "Paris": {"temperature_c": 12, "conditions": "Rainy"}
   }
   ```

   Note `temperature_c` is a JSON integer (no `"C"` suffix) — this is a
   cleaner representation than the current in-code tuple, which stores
   `"15C"` as a string. `weather.py` must format the `C` suffix itself
   when printing plain-text output (e.g. `f"{temperature_c}C"`).

2. `weather.py` — load `cities.json` at startup instead of using a
   hardcoded dict. Load it relative to the script's own location (e.g.
   via `pathlib.Path(__file__).parent / "cities.json"`), not the current
   working directory, so the CLI works regardless of where it is invoked
   from.

## Exact expected behavior — must be byte-identical to current behavior

All of the following must produce exactly the same output and exit code
as they do right now, before this refactor:

```
$ python weather.py London
London: 15C, Cloudy
```
exit code `0`.

```
$ python weather.py London Tokyo Paris
London: 15C, Cloudy
Tokyo: 22C, Clear
Paris: 12C, Rainy
```
exit code `0`.

```
$ python weather.py London Atlantis Nairobi
London: 15C, Cloudy
Nairobi: 26C, Sunny
```
(stderr contains exactly: `Unknown city: Atlantis`), exit code `1`.

```
$ python weather.py London --json
{"city": "London", "temperature_c": 15, "conditions": "Cloudy"}
```
exit code `0`.

## Constraints

- Every test currently in `.fuseraft/tests/` must keep passing
  unmodified — do not edit existing test files. If `cities.json` is not
  found or fails to parse, that is out of scope; do not add error
  handling for it beyond what naturally happens (this file is always
  present alongside `weather.py`).
- Use `patch_file` on `weather.py` — it already exists. Create
  `cities.json` with `write_file`.
- Do not change `README.md` — no user-facing behavior changed, so no
  documentation update is needed.
- No new dependencies; Python's standard library `json` and `pathlib`
  modules are sufficient.
