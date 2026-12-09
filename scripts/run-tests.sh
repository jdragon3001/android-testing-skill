#!/usr/bin/env bash
# Run Maestro flows and write a JUnit report + debug artifacts (screenshots, view
# hierarchies) for any failures.
# Usage: run-tests.sh [flows_dir]   (default: flows)
set -euo pipefail

FLOWS_DIR="${1:-flows}"
REPORT_DIR="${REPORT_DIR:-test-results}"
mkdir -p "$REPORT_DIR"

[ -e "$FLOWS_DIR" ] || { echo "No flows found at '$FLOWS_DIR'."; exit 1; }

echo "Running Maestro flows in '$FLOWS_DIR' ..."
# --format junit + --output : machine-readable result for CI / diagnosis
# --debug-output            : per-step screenshots and view hierarchy on failure
maestro test "$FLOWS_DIR" \
  --format junit \
  --output "$REPORT_DIR/report.xml" \
  --debug-output "$REPORT_DIR/debug"

echo "Report: $REPORT_DIR/report.xml"
echo "Failure artifacts (if any): $REPORT_DIR/debug"
