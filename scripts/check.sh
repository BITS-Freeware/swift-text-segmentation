#!/bin/sh
# Local check: runs exactly what CI runs.
set -eu

cd "$(dirname "$0")/.."

echo "== regenerate tables =="
swift scripts/generate-tables.swift
if ! git diff --quiet -- Sources/TextSegmentation/Generated/; then
    echo "ERROR: generated tables differ from the committed ones." >&2
    echo "Run 'swift scripts/generate-tables.swift' and commit the result." >&2
    git diff --stat -- Sources/TextSegmentation/Generated/ >&2
    exit 1
fi

echo "== swift build =="
swift build

echo "== swift test =="
swift test

echo "== benchmark (quick) =="
swift build --product TextSegmentationBenchmark
swift run TextSegmentationBenchmark --quick

echo "== scaling (1 MB vs 4 MB) =="
swift run TextSegmentationBenchmark --scaling

echo "== check passed =="
