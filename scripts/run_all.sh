#!/bin/bash
# Run all phases of verification

SCRIPTS_DIR="/home/zerwiz/CodeP/desk/scripts"

echo "=== Running all verification phases ==="
echo ""

# Phase 0: Discovery
echo "Phase 0: File Discovery"
bash "$SCRIPTS_DIR/01_discover.sh"
echo ""

# Phase 1: Verification
echo "Phase 1: Verification"
bash "$SCRIPTS_DIR/02_verify.sh"
echo ""

# Phase 2: Tests
echo "Phase 2: Testing"
bash "$SCRIPTS_DIR/03_run_tests.sh"
echo ""

# Phase 4: Reports
echo "Phase 4: Report Generation"
bash "$SCRIPTS_DIR/04_generate_reports.sh"
echo ""

echo "=== All phases complete ==="
echo ""
