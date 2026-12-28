# PQ-ADA-EX1 focused qualification

These TEST ONLY drivers use the existing GNAT/GPRBuild workflow and OpenSSL 3.6.5/default on Windows x86_64 MINGW64. The runtime profile is Pure ML-DSA-87 with empty context. Nonempty contexts appear only in the independent ACVP primitive harness.

The full workflow uses frozen public witnesses and repository-pinned ACVP data without private keys or network access. Set `HACP_PQ_TEST_PRIVATE_KEY` only when intentionally regenerating a new fixture identity. It must reference a TEST ONLY PKCS#8 PEM outside both TARGET and EVIDENCE. Never print or copy private keys/seeds into logs, fixtures, patches or evidence.

From the repository root, choose a writable output directory outside the repository. For example:

```powershell
$EvidenceRoot = Join-Path $env:TEMP 'hacp-pq-sidecar-ada-ex1-evidence'
alr exec -- gprbuild -P .\test\matrix\t_ada\PQ\pq_tests.gpr
python .\test\matrix\t_ada\PQ\run_primitive_tests.py `
  --driver .\test\matrix\t_ada\PQ\bin\pq_verifier_driver.exe `
  --evidence (Join-Path $EvidenceRoot 'EX1.6\primitive') `
  --repo .
python .\test\matrix\t_ada\PQ\run_capacity_tests.py `
  --driver .\test\matrix\t_ada\PQ\bin\pq_parser_driver.exe `
  --repo . `
  --evidence (Join-Path $EvidenceRoot 'EX1.6\capacity')
python .\test\matrix\t_ada\PQ\run_live_qualification.py `
  --repo . `
  --evidence (Join-Path $EvidenceRoot 'EX1.7')
```

`run_live_qualification.py` starts only owned loopback processes, checks HTTP listener PID ownership, and cleans them up. The upstream/dispatch counter is a test gate driven by actual newly built Sidecar responses; it does not add production forwarding or tool execution to the Sidecar.

To regenerate rather than verify the frozen public corpus, use `generate_pq_corpus.py`, `generate_transport_fixtures.py`, the Authorization V2 generator and `freeze_live_witnesses.py` with the same external TEST ONLY key. Regeneration with another key creates a new fixture identity and requires new frozen manifests.
