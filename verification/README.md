# Five-lock verification

The four Foundation-free endpoints listed in `comparator.json` are compared
with `Challenge.lean`. The challenge imports Mathlib and re-states the
specification, independently of the submitted proof modules. Its four
pre-existing `sorry` placeholders are statement markers. Comparator checks
the solution export and allows only `propext`, `Classical.choice` and `Quot.sound`.

The root toolchain, Mathlib manifest and kernel workflow still use Lean 4.20.0.
The five-lock runner creates a disposable Lean 4.35.0 workspace, uses the pinned
4.35 Mathlib manifest and applies `lean-4.35.patch` there. The patch only changes
proof steps and the staged Lake configuration. It leaves mathematical
definitions and theorem statements intact.

## Run

On Linux with elan, Python 3, patch, Git, network access for dependencies and a
working Bubblewrap installation, run:

```sh
bash verification/run.sh
```

This is the command used by the five-lock GitHub Actions workflow. Lean 4.35
bundles `leanexport`, `leanchecker-paranoid`, `con-leche`, `con-ron`,
`nanoda_bin` and `lean4lean`. The standard route uses `lake comparator --paranoid`
with its built-in Bubblewrap isolation.

For a trusted checkout on a Linux host without working Bubblewrap namespaces,
the optional rootless Docker route is:

```sh
bash verification/run.sh --docker
```

That route builds and exports the Lean modules first, then runs Comparator
against the exports inside a read-only, network-disabled container. Only the
toolchain and export inputs are mounted read-only. Comparator's native
Bubblewrap wrapper is disabled inside that container. It emits a warning to
that effect. The route also executes each checker separately and emits an
`EXIT <checker> <code>` line for each one. Use the default route or independently
isolated builds when reproducing checks for an untrusted submission.

The runner writes logs and exit codes under `verification-results/run.*`.
The top-level `verification-results/status.txt` records the overall verdict
and stays non-green if setup, compilation or any required checker fails.
The verification scope is the named Foundation-free endpoints and the
transitive declarations in their export. A complete Lake build separately
covers the repository's other modules. See the accompanying verification report
for the delivered run and its evidence.
