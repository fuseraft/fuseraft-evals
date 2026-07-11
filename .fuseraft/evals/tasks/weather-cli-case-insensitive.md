# Task: Case-Insensitive City Matching with Duplicate Collapsing (Brownfield)

Make city-name matching in the existing weather CLI (`weather.py`)
case-insensitive, and collapse repeated cities in a single invocation
down to their first occurrence. This is a targeted change to the
existing lookup logic — locate the current per-city loop and adjust its
matching/dedup behavior; do not restructure unrelated code or change any
other flag's behavior.

## Deliverables

1. `weather.py` — before looking up each city argument, normalize it
   (strip leading/trailing whitespace, case-fold) and match it against a
   similarly-normalized form of the known city names. When a match is
   found, print output using the **canonical stored city name** (exact
   casing from the data file), never the user's raw input casing.
2. Deduplication: if two or more of the given city arguments normalize
   to the same value (same city, regardless of casing/whitespace),
   process and print only the **first** occurrence; later occurrences of
   that same normalized value are silently skipped — no output line, no
   error, and they do not affect the exit code beyond what the first
   occurrence already determined.
3. Tests covering a single mixed-case city, multiple differently-cased
   duplicates of the same city collapsing to one line, and a duplicate
   unknown city collapsing to one stderr line — added alongside the
   existing tests in `.fuseraft/tests/`.
4. `README.md` — add one worked example demonstrating case-insensitive
   matching, whose printed output matches what the CLI actually
   produces.

## Exact expected behavior

Mixed-case input matches and prints the canonical name:

```
$ python weather.py london
London: 15C, Cloudy
```

```
$ python weather.py LONDON TOKYO
London: 15C, Cloudy
Tokyo: 22C, Clear
```

Duplicates of the same city (any casing) collapse to one line, keeping
the position of the first occurrence; a second, later distinct city
still prints normally:

```
$ python weather.py London london LONDON Tokyo
London: 15C, Cloudy
Tokyo: 22C, Clear
```

exit code `0`.

An unknown city that appears more than once (any casing) also collapses
to a single stderr line, using the exact text of its first occurrence as
typed on the command line:

```
$ python weather.py London Atlantis atlantis Nairobi
London: 15C, Cloudy
Nairobi: 26C, Sunny
```

(stderr contains exactly one line: `Unknown city: Atlantis`)

exit code `1`.

## Constraints

- Every currently passing test must keep passing unmodified, and every
  previously delivered feature (multiple cities per invocation, `--json`,
  and — if already present — `--unit`) must keep working exactly as
  before for non-duplicate, canonically-cased input.
- Use `patch_file` on `weather.py` and `README.md` — both already exist.
  Do not overwrite them wholesale.
- No new dependencies.
