#!/usr/bin/env bash
# Grabit Plugin Test Script
# Development-only driver: it dispatches real IPC events, so it is not shipped
# with the community plugin. The community copy excludes this file.
# Tests the plugin functionality via IPC

set -euo pipefail

PLUGIN="snowballons/grabit"
PASS=0
FAIL=0

log() { echo "[$(date '+%H:%M:%S')] $*"; }
pass() { log "✓ PASS: $*"; (( PASS += 1 )); }
fail() { log "✗ FAIL: $*"; (( FAIL += 1 )); }

# Check if Noctalia is running
if ! pgrep -x noctalia >/dev/null; then
    fail "Noctalia not running"
    exit 1
fi
pass "Noctalia is running"

# Check plugin is enabled
if ! noctalia msg plugins list 2>&1 | grep -q "$PLUGIN.*enabled"; then
    fail "Plugin not enabled"
    exit 1
fi
pass "Plugin is enabled"

# Test service IPC - record then stop (round-trip exercises real state transitions)
# "start" is not a valid IPC event; "record" → "stop" is the real path.
log "Testing service:record..."
if noctalia msg plugin "$PLUGIN:service" all record 2>&1 | grep -q "ok: dispatched"; then
    pass "service:record dispatched"
else
    fail "service:record failed"
fi

sleep 0.6  # allow the pending state to settle before stopping

log "Testing service:stop..."
if noctalia msg plugin "$PLUGIN:service" all stop 2>&1 | grep -q "ok: dispatched"; then
    pass "service:stop dispatched"
else
    fail "service:stop failed"
fi

# Test service IPC - capture
log "Testing service:capture..."
if noctalia msg plugin "$PLUGIN:service" all capture copy 2>&1 | grep -q "ok: dispatched"; then
    pass "service:capture dispatched"
else
    fail "service:capture failed"
fi

# Test service IPC - menu
log "Testing service:menu..."
if noctalia msg plugin "$PLUGIN:service" all menu 2>&1 | grep -q "ok: dispatched"; then
    pass "service:menu dispatched"
else
    fail "service:menu failed"
fi

# Test panel toggle
log "Testing panel-toggle menu..."
if noctalia msg panel-toggle "$PLUGIN:menu" 2>&1 | grep -q "ok"; then
    pass "panel-toggle menu works"
else
    fail "panel-toggle menu failed"
fi

# Test panel toggle settings
log "Testing panel-toggle settings..."
if noctalia msg panel-toggle "$PLUGIN:settings" 2>&1 | grep -q "ok"; then
    pass "panel-toggle settings works"
else
    fail "panel-toggle settings failed"
fi

# Test grabit binary exists and version is parseable
if command -v grabit >/dev/null; then
    pass "grabit binary found at $(which grabit)"
else
    fail "grabit binary not found"
fi

log "Testing grabit version..."
if grabit -V 2>&1 | grep -qE '^grabit [0-9]+\.[0-9]+\.[0-9]+'; then
    pass "grabit version parseable"
else
    fail "grabit version not parseable"
fi

# Test grabit history CLI sanity (read-only)
log "Testing grabit history list..."
if grabit history list >/dev/null 2>&1; then
    pass "grabit history list works"
else
    fail "grabit history list failed"
fi

# Test 0.9.0 IPC dispatches
# Note: settings-native, history, and upload-file open real grabit GUI windows
# that remain open until closed manually.
for ev in settings-native history upload-file; do
    log "Testing service:$ev..."
    if noctalia msg plugin "$PLUGIN:service" all "$ev" 2>&1 | grep -q "ok: dispatched"; then
        pass "service:$ev dispatched"
    else
        fail "service:$ev failed"
    fi
done

log "Testing service:tray..."
if noctalia msg plugin "$PLUGIN:service" all tray 2>&1 | grep -q "ok: dispatched"; then
    pass "service:tray dispatched"
else
    fail "service:tray failed"
fi
noctalia msg plugin "$PLUGIN:service" all tray >/dev/null 2>&1 || true

# Summary
echo ""
log "Results: $PASS passed, $FAIL failed"
if [ $FAIL -gt 0 ]; then
    exit 1
fi
