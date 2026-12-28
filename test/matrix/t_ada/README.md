# Ada/SPARK Verification Surface

This directory contains the Ada/SPARK public reproduction entrypoints.

The implementation is tested using repository-owned canonical HACP assets and
version-pinned external dependencies. Normal reproduction does not require
local checkouts of `hacp-spec`, `hacp-sidecar`, `humanist-core`, or the internal
Ada laboratory workspace.

Public execution is coordinated through `Scripts/`.

Individual evidence-family entrypoints remain independently executable so their
results are not collapsed into a synthetic aggregate.

PQ-ADA-EX1 uses the separate `vectors-pq/` corpus and `-pq.json` transport fixtures. New primitive, capacity and live qualifications are under `PQ/`. The historical HTTP 100+5000 workload is outside the approved EX1.3–EX1.7 execution scope.
