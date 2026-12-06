# 0001 — Pin Unicode 18.0.0

## Context

The library implements UAX #29 and UAX #14 for one pinned Unicode version.
The version must be the latest released when M0 starts. All seven vendored
UCD files and all four conformance test files are 18.0.0, which is the
latest released version.

## Decision

Pin Unicode 18.0.0. The version is recorded in
`Tests/Conformance/SOURCE.md` and in the header of every generated table
file. Upgrading to a newer Unicode version is a deliberate, documented
change: re-download the data files, re-run `scripts/generate-tables.swift`,
and re-baseline `Tests/Conformance/expected-failures.txt` only if the
upstream test files changed.

## Consequences

- Conformance is only claimed for 18.0.0 behavior; text using code points
  or properties introduced later is out of scope.
- The generated tables are stable artifacts; CI verifies they match the
  vendored data exactly.
