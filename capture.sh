#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
: "${CAPTURE_URL:?Set CAPTURE_URL}" 
: "${CAPTURE_DIR:?Set CAPTURE_DIR}"
: "${RUNTIME_DIR:?RUNTIME_DIR must point to the runtime directory}"

/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
/usr/bin/time -p bash -n start.sh
/usr/bin/time -p bash -n capture.sh

set +e
/usr/bin/time -p env CAPTURE_URL="$CAPTURE_URL" CAPTURE_DIR="$CAPTURE_DIR" node "$RUNTIME_DIR/scripts/default-capture.mjs"
status=$?
set -e
if [[ $status -ne 0 ]]; then
  if [[ $status -eq 75 ]]; then
    echo "Capture infrastructure/navigation failure (exit 75)" >&2
  else
    echo "Capture script or rendered-page defect (exit $status)" >&2
  fi
  exit "$status"
fi

/usr/bin/time -p test -s "$CAPTURE_DIR/final-desktop.png"
/usr/bin/time -p test -s "$CAPTURE_DIR/final-mobile.png"
echo "Captured desktop and mobile screenshots in $CAPTURE_DIR"
