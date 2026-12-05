#!/bin/bash

set -euo pipefail

BASE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

cd "$BASE_DIR"

echo "Removing previous benchmark results..."
rm -rf scalability_benchmark

echo "Creating benchmark directory..."
mkdir -p scalability_benchmark

echo "Starting LIrAs scalability benchmark..."
echo "Output will also be saved to scalability_benchmark/run.log"
echo

# caffeinate is optional and available on macOS.
if command -v caffeinate >/dev/null 2>&1; then
  caffeinate -dimsu "${PYTHON:-python3}" "$BASE_DIR/run_liras.py" \
    2>&1 | tee scalability_benchmark/run.log
else
  "${PYTHON:-python3}" "$BASE_DIR/run_liras.py" \
    2>&1 | tee scalability_benchmark/run.log
fi
