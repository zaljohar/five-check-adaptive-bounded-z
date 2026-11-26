#!/usr/bin/env bash
set -euo pipefail

# Run inside the offline, read-only rootless container from verification/run.sh.
input=/input
solution="$input/FoundationFreeEquivalenceCandidate.export"
export LEAN_ABORT_ON_PANIC=1
mkdir -p /tmp/checks
cd /tmp/checks
cat > nanoda.json <<JSON
{
  "use_stdin": false,
  "export_file_path": "$solution",
  "permitted_axioms": ["propext", "Classical.choice", "Quot.sound"],
  "unpermitted_axiom_hard_error": true,
  "num_threads": 4,
  "nat_extension": true,
  "string_extension": true
}
JSON

status=0
run() {
  local name=$1 code=0
  shift
  printf 'COMMAND %s' "$name"
  printf ' %q' "$@"
  printf '\n'
  "$@" || code=$?
  printf '\nEXIT %s %s\n' "$name" "$code"
  if (( code != 0 )); then status=1; fi
}

# The Docker invocation supplies the process and filesystem isolation here.
run comparator lake comparator --config="$input/comparator.json" --paranoid \
  --challenge-from-export="$input/FiveLockChallenge.export" \
  --solution-from-export="$solution" --inadvisably-no-sandbox
run leanchecker-paranoid leanchecker-paranoid --from-export "$solution"
run con-leche con-leche "$solution"
run con-ron con-ron "$solution"
run nanoda nanoda_bin nanoda.json
run lean4lean lean4lean --import "$solution"
exit "$status"
