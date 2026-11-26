#!/usr/bin/env bash
set -euo pipefail
# Run in the staged Lean 4.35 workspace after both Lake targets build.
if [[ $# -ne 1 ]]; then
  echo "Usage: $0 OUTPUT_DIRECTORY" >&2
  exit 2
fi
out=$(realpath "$1")
mapfile -t targets < <(python3 -c '
import json
with open("comparator.json") as config_file:
    config = json.load(config_file)
for name in config["theorem_names"] + config["permitted_axioms"]:
    print(name)
')
# The additional targets are the builtin and primitive targets of Lake 4.35.
targets+=(
  Quot Quot.mk Quot.lift Quot.ind
  Nat.add Nat.sub Nat.mul Nat.pow Nat.gcd Nat.div Nat.mod Nat.beq Nat.ble
  Nat.land Nat.lor Nat.xor Nat.shiftLeft Nat.shiftRight
  String.ofList Char.ofNat List eagerReduce Nat String String.mk Char
  optParam autoParam semiOutParam outParam
)
rc=0
for entry in FiveLockChallenge FoundationFreeEquivalenceCandidate; do
  code=0
  LEAN_ABORT_ON_PANIC=1 lake env leanexport "$entry" -- "${targets[@]}" \
    > "$out/$entry.export" 2> "$out/$entry.stderr" || code=$?
  printf '%s\n' "$code" > "$out/$entry.exit"
  if (( code != 0 )); then rc=$code; fi
done
exit "$rc"
