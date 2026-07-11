# Task: Add Paris to the Weather Lookup Table (Brownfield)

Extend the existing weather CLI (`weather.py`) with one additional city in
the fixed lookup table. This is a small, targeted change to an existing
codebase — locate the current `WEATHER` table and extend it; do not
restructure the file or touch unrelated code.

## Deliverables

1. `weather.py` — add `"Paris"` to the existing lookup table with
   temperature `12C` and conditions `Rainy`.
2. `README.md` — add one worked example for Paris whose printed output
   matches what the CLI actually produces.

## Exact expected behavior

```
$ python weather.py Paris
Paris: 12C, Rainy
```

exit code `0`.

All existing cities (London, Tokyo, Nairobi) and the unknown-city error
path must keep behaving exactly as before:

```
$ python weather.py Atlantis
Unknown city: Atlantis      (printed to stderr, exit code non-zero)
```

## Constraints

- Follow the existing table's format and style exactly — same tuple
  shape, same string conventions (e.g. `"12C"`, not `"12 C"` or `"12"`).
- Use `patch_file` on `weather.py` and `README.md` — both already exist.
  Do not overwrite them wholesale.
- No new dependencies, no new files, no CLI flags — this is a one-entry
  data change plus its README example.
