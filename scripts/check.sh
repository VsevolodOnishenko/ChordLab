#!/bin/zsh
# Единая проверка для агентов: тесты ChordLabCore и сборка приложения.
# Печатает только проблемы. Код выхода 0 — всё зелёное.
set -u
cd "${0:A:h}/.."

log=$(mktemp)
trap 'rm -f "$log"' EXIT
failed=0

if swift test --package-path ChordLabCore >"$log" 2>&1; then
  echo "tests: ok"
else
  echo "tests: FAILED"
  grep -E '✘|error:|failed' "$log" | head -40
  failed=1
fi

xcodebuild -project ChordLab.xcodeproj -scheme ChordLab \
  -destination 'generic/platform=iOS Simulator' -quiet build >"$log" 2>&1
code=$?
problems=$(grep -E 'error:|warning:' "$log" | grep -v 'IDERunDestination' | sort -u)
if [[ $code -eq 0 && -z "$problems" ]]; then
  echo "build: ok"
else
  echo "build: FAILED (exit $code)"
  if [[ -n "$problems" ]]; then echo "$problems" | head -40; else tail -20 "$log"; fi
  failed=1
fi

exit $failed
