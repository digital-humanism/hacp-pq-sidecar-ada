# HACP PQ Ada Public Test Matrix

PQ-ADA-EX1 uses the controlled matrix principle of the HACP project with real Pure ML-DSA-87 signatures, FIPS 204 empty context and the independent experimental TARGET:

```text
00 Preflight
01 Prepare Environment / Clean Build
02 Run Verification
03 Public Reproduction Postflight
04 Reconcile Results
05 Generate Markdown and HTML Report
human review
```

Run from a clean committed checkout of `hacp-pq-sidecar-ada`, from the repository root. Run the stages in order and stop on any failure:

```powershell
pwsh -File .\test\matrix\t_ada\Scripts\00-Preflight.ps1
pwsh -File .\test\matrix\t_ada\Scripts\01-Prepare-Environment.ps1
pwsh -File .\test\matrix\t_ada\Scripts\02-Run-Verification.ps1
pwsh -File .\test\matrix\t_ada\Scripts\03-Postflight.ps1
pwsh -File .\test\matrix\t_ada\Scripts\04-Reconcile-Results.ps1
pwsh -File .\test\matrix\t_ada\Scripts\05-Generate-Report.ps1
```

The workflow is self-contained with respect to verification inputs. It uses frozen public PQ fixtures and repository-pinned NIST ACVP datasets. No ML-DSA-87 private key or seed, network download for verification inputs, or external EVIDENCE checkout is required to execute it. `HACP_PQ_TEST_PRIVATE_KEY` is used only when intentionally regenerating a new fixture identity, not for this reproduction.

## Evidence families

The matrix preserves independent evidence accounting:

```text
HACP Core PQ             38/38
HC2 PQ                    55/55
Authorization-v2           3/3
humanist-core parity       targeted documented cases; no synthetic total
Runtime                    5/5 surfaces
HTTP functional            frozen public negative + valid ALLOW
NIST ACVP group 5          15/15
Adapter boundaries         17/17
Parser capacity             5/5; 32768-byte cap
Live HTTP gate              9/9
Live MCP gate              11/11
HTTP workload              100/100 + 5000/5000 separate authorized observation
```

No synthetic total is created across these families. The historical HTTP 100+5000 workload is not repeated by the default workflow; its qualified separate observation is included in the generated report. `HTTP/run-http-reproduction.ps1 -IncludeWorkload` is a separate optional operation requiring its own authorization and TEST ONLY signing setup. A separately authorized execution passed 100/100 warmup and 5000/5000 measured requests; its raw evidence is in the external `WORKLOAD/` evidence directory.

## Material and generated data

Original canonical vectors remain under `vectors/`; the separately signed corpus is under `vectors-pq/`. Frozen Authorization V2 and live witnesses are under `test/matrix/t_ada/fixtures/`. The pinned ACVP `prompt.json` and `expectedResults.json` are under `test/matrix/t_ada/PQ/acvp/` and are hash-checked before use.

Parity witnesses and runtime process/output material are generated from public data at reproduction time. Clean build outputs are fresh. Result records and family logs are written under:

```text
%TEMP%\hacp-pq-sidecar-ada-ex1\
```

After successful reconciliation, `05-Generate-Report.ps1` writes Markdown, HTML and lossless family logs under:

```text
%TEMP%\hacp-pq-sidecar-ada\reports\
```

The script prints the exact absolute paths as `REPORT_PATH=...` and `HTML_REPORT_PATH=...`.

## Failure and acceptance handling

Any failed evidence family fails the verification stage. Prepare Environment records the selected checkout HEAD and tree in the existing local run-context.json before the clean build. Postflight requires the same checkout, HEAD and tree and an unchanged Git index and source worktree. Only the two named generated PQ test executables may appear as untracked exceptions. The historical PQ/candidate-paths.txt remains provenance, not a public changed-path allowlist. Do not run stages 04 or 05 if postflight fails. Report generation refuses missing or failed families and preserves each raw family log with SHA-256 transfer checks.

The scripts do not repair source, modify original canonical vectors, install dependencies or authorize release. A successful reconciliation still requires human review.
