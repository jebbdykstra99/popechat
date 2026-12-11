#!/usr/bin/env bash
# Sign-in check (Aegis K1 notes 2/3): factory-signin.js must be the pinned strict-guard copy.
# Fails (exit 1) if the sha256 differs from the pin, if a plain `if (host.setPendingName)`
# guard (no typeof) is present, or if fewer than 2 strict typeof guards are present.
set -euo pipefail

PINNED_SHA256="cb1d9c1ec06f88f41df7e08752bda0c1a1bf7b7d9bde411816faafe2a27a80f9"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FILE="$ROOT/factory-signin.js"
fail=0

if [ ! -f "$FILE" ]; then
  echo "FAIL: factory-signin.js not found at $FILE"
  exit 1
fi

actual="$(sha256sum "$FILE" | cut -d' ' -f1)"
if [ "$actual" != "$PINNED_SHA256" ]; then
  echo "FAIL: factory-signin.js sha256 $actual != pinned $PINNED_SHA256"
  fail=1
else
  echo "OK: factory-signin.js sha256 matches pin"
fi

plain="$(grep -cF 'if (host.setPendingName)' "$FILE" || true)"
if [ "$plain" -ne 0 ]; then
  echo "FAIL: $plain plain 'if (host.setPendingName)' guard(s) without typeof"
  fail=1
else
  echo "OK: no plain 'if (host.setPendingName)' guards"
fi

strict="$(grep -cF "typeof host.setPendingName === 'function'" "$FILE" || true)"
if [ "$strict" -lt 2 ]; then
  echo "FAIL: only $strict strict typeof host.setPendingName guard(s); need 2"
  fail=1
else
  echo "OK: $strict strict typeof host.setPendingName guards"
fi

if [ "$fail" -ne 0 ]; then
  echo "signin_check: FAILED"
  exit 1
fi
echo "signin_check: PASSED"
