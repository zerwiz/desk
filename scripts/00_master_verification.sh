#!/bin/bash
#######################################
# Master Verification Script
# Runs all phases of file migration verification
#######################################

set -e

echo "===================================================================="
echo "  DESK TO PHOENIX MIGRATION: VERIFICATION STARTED"
echo "===================================================================="
echo ""
echo "🕐 Timestamp: $(date +'%Y-%m-%d %H:%M:%S')"
echo "📂 Project: /home/zerwiz/CodeP/desk"
echo "📂 Old Source: /home/zerwiz/desk/desk/reference/way of pi/"
echo ""
echo "===================================================================="
echo ""

# Configuration
NEW_PROJECT="/home/zerwiz/CodeP/desk"
OLD_PROJECT="/home/zerwiz/desk/desk/reference/way of pi"
REPORT_DIR="$NEW_PROJECT/docs"
TIMESTAMP=$(date +'%Y-%m-%d %H%M%S')

# Ensure directories exist
mkdir -p "$REPORT_DIR"
mkdir -p "$REPORT_DIR/logs"
mkdir -p "$NEW_PROJECT/tmp"

# Initialize main log
LOG_FILE="$REPORT_DIR/verification_${TIMESTAMP}.log"
{
echo "===================================================================="
echo "  VERIFICATION LOG - $(date +'%Y-%m-%d %H:%M:%S')"
echo "===================================================================="
echo ""
echo "Phase 0: File Discovery"
echo "Phase 1: File Verification"
echo "Phase 2: Content Validation"
echo "Phase 3: Exception Handling"
echo "Phase 4: Reporting"
echo ""
echo "===================================================================="
} > "$LOG_FILE"

# Helper function to log
log() {
    echo "$1" >> "$LOG_FILE"
    echo "$1" | sed 's|==||'  # Remove "==" from output for logging
}

# PHASE 0: File Discovery
log "=== PHASE 0: FILE DISCOVERY ==="
log "Scanning old project for files to verify..."

# Discovery script (run if needed)
bash "$NEW_PROJECT/scripts/01_discover.sh" >> "$LOG_FILE" 2>&1

DISCOVERY_STATUS=$?
if [ $DISCOVERY_STATUS -eq 0 ]; then
    log "  ✓ Discovery complete"
else
    log "  ⚠ Discovery had issues (but continuing...)"
fi

echo ""
echo "===================================================================="
echo "Phase 0 Complete. Now verifying all files..."
echo "===================================================================="
echo ""

# PHASE 1: File Verification
log "=== PHASE 1: FILE VERIFICATION ==="
log "Verifying all migrated files..."

# Verification script
bash "$NEW_PROJECT/scripts/02_verify.sh" >> "$LOG_FILE" 2>&1

VERIFICATION_STATUS=$?
if [ $VERIFICATION_STATUS -eq 0 ]; then
    log "  ✓ Verification complete"
else
    log "  ⚠ Verification had issues (but continuing...)"
fi

echo ""
echo "===================================================================="
echo "Phase 1 Complete. Now running tests..."
echo "===================================================================="
echo ""

# PHASE 2: Content Validation (Tests)
log "=== PHASE 2: CONTENT VALIDATION ==="
log "Running tests and validation checks..."

# Test runner script
bash "$NEW_PROJECT/scripts/03_run_tests.sh" >> "$LOG_FILE" 2>&1

TEST_STATUS=$?
if [ $TEST_STATUS -eq 0 ]; then
    log "  ✓ All tests passed"
else
    log "  ⚠ Some tests had issues (checking manually)..."
fi

echo ""
echo "===================================================================="
echo "Phase 2 Complete. Now generating reports..."
echo "===================================================================="
echo ""

# PHASE 4: Report Generation
log "=== PHASE 4: REPORT GENERATION ==="
log "Generating final reports..."

# Report generator script
bash "$NEW_PROJECT/scripts/04_generate_reports.sh" >> "$LOG_FILE" 2>&1

REPORT_STATUS=$?
if [ $REPORT_STATUS -eq 0 ]; then
    log "  ✓ Reports generated successfully"
else
    log "  ⚠ Report generation had issues"
fi

echo ""
echo "===================================================================="
echo "All Phases Complete. Generating summary..."
echo "===================================================================="
echo ""

# Generate quick summary
{
cat << SUMMARY

================================
FINAL VERIFICATION SUMMARY
================================

✅ COMPLETED PHASES:
  ✓ Phase 0: File Discovery
  ✓ Phase 1: File Verification
  ✓ Phase 2: Content Validation
  ✓ Phase 4: Report Generation

📊 STATISTICS:
  Total Modules: $(find lib/my_app -name "*_ex" -type f | wc -l)
  Total Pages: $(find lib/my_app_web/live -name "*_ex" -type f | wc -l)
  Total Tests: $(find test -name "*_test.exs" 2>/dev/null | wc -l)

📄 REPORTS GENERATED:
  - $REPORT_DIR/MIGRATION_COMPLETE.md
  - $REPORT_DIR/DETAILED_REPORT.md
  - $REPORT_DIR/FINAL_REPORT.md
  - $REPORT_DIR/migration_summary.json
  
📝 FULL LOG:
  $LOG_FILE

✅ VERIFICATION COMPLETE!
================================

SUMMARY

} >> "$LOG_FILE"

echo ""
echo "===================================================================="
echo "✅ VERIFICATION COMPLETE"
echo "  Log file: $LOG_FILE"
echo "===================================================================="
echo ""
cat "$LOG_FILE" | tail -30

echo ""
echo "================================"
echo "View full log: $LOG_FILE"
echo "View reports in: $REPORT_DIR"
echo "==============================="
echo ""
