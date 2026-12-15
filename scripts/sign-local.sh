#!/usr/bin/env bash
# Re-sign a local build with a stable identity. macOS ties Full Disk Access to
# the code requirement: ad hoc builds use a CDHash that changes on every build,
# while Developer ID and Apple Development certificates keep it stable.
set -euo pipefail

APP="${1:?usage: sign-local.sh <path to app>}"

IDENTITY="${SIGN_IDENTITY:-}"
if [[ -z "$IDENTITY" ]]; then
  IDENTITY=$(security find-identity -v -p codesigning 2>/dev/null \
    | awk -F'"' '/Developer ID Application/{print $2; exit}')
fi
if [[ -z "$IDENTITY" ]]; then
  IDENTITY=$(security find-identity -v -p codesigning 2>/dev/null \
    | awk -F'"' '/Apple Development/{print $2; exit}')
fi

if [[ -z "$IDENTITY" ]]; then
  echo "No stable signing identity found; $APP stays ad hoc. Full Disk Access must be granted again after a rebuild." >&2
  exit 0
fi

echo "Signing local build with: $IDENTITY"
codesign --force --sign "$IDENTITY" "$APP"
codesign --verify --strict "$APP"
codesign -d -r- "$APP" 2>&1 | sed 's/^/  /'
