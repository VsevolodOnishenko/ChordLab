#!/bin/zsh
# Единая проверка для агентов: тесты ChordLabCore и сборка приложения с UI-тестами (без запуска);
# с --ui ещё прогон UI-тестов в симуляторе (это делает GitHub Actions).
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
  -destination 'generic/platform=iOS Simulator' -quiet build-for-testing >"$log" 2>&1
code=$?
problems=$(grep -E 'error:|warning:' "$log" | grep -v 'IDERunDestination' | sort -u)
if [[ $code -eq 0 && -z "$problems" ]]; then
  echo "build: ok"
else
  echo "build: FAILED (exit $code)"
  if [[ -n "$problems" ]]; then echo "$problems" | head -40; else tail -20 "$log"; fi
  failed=1
fi

if [[ "${1:-}" == "--ui" ]]; then
  xcodebuild -project ChordLab.xcodeproj -scheme ChordLab \
    -destination 'platform=iOS Simulator,name=iPhone 17' \
    -test-timeouts-enabled YES -default-test-execution-time-allowance 120 test >"$log" 2>&1
  code=$?
  problems=$(grep -E 'error:|warning:' "$log" | grep -vE 'IDERunDestination|appintentsmetadataprocessor' | sort -u)
  if [[ $code -eq 0 && -z "$problems" ]]; then
    echo "ui: ok ($(grep -oE 'Executed [0-9]+ tests?' "$log" | tail -1))"
  else
    echo "ui: FAILED (exit $code)"
    grep -E "error:|warning:|' failed" "$log" | grep -vE 'IDERunDestination|appintentsmetadataprocessor' | sort -u | head -40
    failed=1
  fi
fi

exit $failed
