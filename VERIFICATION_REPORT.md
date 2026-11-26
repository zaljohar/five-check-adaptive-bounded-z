# Foundation-Free Bounded Zermelo verification

26 November 2026

**Verdict.** All five requested locks accepted all four Foundation-free endpoints. Comparator matched the elaborated statements against the frozen challenge, checked the axiom allowlist, and ran the bundled Lean kernel and all five external checker binaries. Each external checker also accepted the same solution export in a standalone run.

## Lock results

| Lock | Command or checker | Exit | Result |
|---|---|---:|---|
| 1 | `lake comparator --paranoid` with Mathlib v4.35.0 and the two Lean exports | 0 | All four statements matched. Axiom allowlist and Lean's default kernel accepted. |
| 2 | `leanchecker-paranoid --from-export` | 0 | Accepted. This is the paranoid executable used by Lean 4.35's Comparator. |
| 3 | `con-leche` | 0 | Reported `accepted 2934 declarations (--verified)`. |
| 4 | `con-ron` | 0 | Reported `accepted 2934 declarations (--verified)`. |
| 5 | `nanoda_bin` and `lean4lean --import` | 0, 0 | Nanoda exited successfully with strict axiom checking. Lean4Lean reported `checked 2931 declarations`. |

The exact commands, output and standalone exit codes are in `verification-results/delivered/checks.log`. Both bundled and standalone con-leche and con-ron emitted a diagnostic about moving `Nat.mul._f` and `Nat.mul` ahead of pinned Nat operations and then accepted the export. The archive contains both raw NDJSON exports and their SHA-256 hashes.

## Theorem and axiom audit

All four targets are in `NineAxiomBZ.NoFoundation`. In the table, `B` is an arbitrary `BackgroundNoFoundation V` over an arbitrary universe, and `H` has type `NineAxioms B.mem`.

| Theorem | Parameters and conclusion | Transitive Lean axioms |
|---|---|---|
| `bounded_separation_from_nine_no_foundation` | Given `B` and `H`, proves `BoundedSeparation B.mem`. | `propext`, `Classical.choice`, `Quot.sound` |
| `nine_axioms_imply_bounded_zermelo_no_foundation` | Given `B` and `H`, proves `BoundedZermeloCore B`. | Same three |
| `bounded_zermelo_iff_nine_no_foundation` | Given `B`, proves `BoundedZermeloCore B ↔ Nonempty (NineAxioms B.mem)`. | Same three |
| `bounded_zermelo_iff_bzminus_plus_nine_no_foundation` | Given `B`, proves `BoundedZermeloCore B ↔ (BZMinusNoFoundation B ∧ Nonempty (NineAxioms B.mem))`. | Same three |

The source audit compared the four endpoint signatures and nine declarations defining their specification across the upload, challenge and staged solution. The signatures and declarations agreed exactly. `BackgroundNoFoundation` contains membership, Extensionality and Power Set. Its fields impose no Foundation, acyclicity or Separation hypothesis. `BoundedSeparation` retains the full parameterized Δ₀ scheme, including bounded existential quantification.

A separate Lean run printed the elaborated statements and collected transitive axioms with `#print axioms`. The independent export scan found exactly the three allowed axioms in the solution export. The original challenge's four statement placeholders account for its `sorryAx`. The challenge is compiled separately and the solution export has no such dependency. The checkers replay the four endpoints and their exported dependencies. The complete Lake builds also compile the other solution modules.

## Compatibility and environment

- **Lean 4.35.0** used release commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc` and Mathlib commit `56a005855ea17e0b0958f73ec801ae140b0a1679`. The full build, including the separately compiled challenge, exited 0. Both exporter subprocesses exited 0.
- The migration patch applies only in the disposable 4.35 workspace. Five proof files explicitly unfold depth or reachability equations, or supply an explicit reduction of a singleton-vector coordinate. The staged Lake configuration selects Mathlib 4.35 and adds a separate challenge library. The original top-level Lean files, root toolchain, dependency manifest, challenge, and 4.20 GitHub Actions workflow are byte-for-byte unchanged.
- Comparator's standard Bubblewrap launch exited 1 while setting up the UID map because the mounted filesystem was read-only. A Bubblewrap probe inside Docker also failed to create its namespace. The successful run passed the locally generated exports to the unmodified release binaries in a rootless Docker container with a read-only root, network disabled, capabilities dropped, and only the toolchain and inputs mounted read-only. The logs retain Comparator's warning about its disabled built-in sandbox. Lake built and exported the inspected checkout outside that Docker container, so this run relies on the provenance of the local build and exports.
- **Legacy Lean 4.20.0** used release commit `77cfc4d1a4f6` and Mathlib commit `c211948581bde9846a99e32d97a03f0d5307c31e`. The legacy cache endpoint returned HTTP 403. Lake built the pinned dependencies from source. The original `lake build`, `lake env lean EquivalenceMain.lean` and `lake env lean FoundationFreeKernelAudit.lean` each exited 0. All four Foundation-free endpoints had the same three axiom dependencies under Lean 4.20 and Lean 4.35.
- A fresh run of the delivered `bash verification/run.sh --docker` exited 0. It rebuilt both staged targets, generated byte-identical exports, reran Comparator, and recorded exit 0 from every standalone checker. The `verification-results/run.*` folder contains that reproduction transcript and its exit codes.

## Evidence in the ZIP

The `verification-results/delivered/` directory contains the checker transcripts and exit statuses, complete 4.20 and 4.35 build logs, compatibility and sandbox failure logs, both theorem audits, the independent source and export audit, raw exports, tool hashes, and the resolved dependency manifest. `verification/README.md` documents the default Bubblewrap command and the tested Docker mode.
