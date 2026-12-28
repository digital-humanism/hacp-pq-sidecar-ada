# hacp-pq-sidecar-ada

![Release](https://img.shields.io/badge/HACP-1.1.1-334155?style=flat-square)
![Ada](https://img.shields.io/badge/Ada%20%2F%20SPARK-implementation-334155?style=flat-square)
![Status](https://img.shields.io/badge/Status-Experimental-b7791f?style=flat-square)

![Core](https://img.shields.io/badge/HACP--Core-38%2F38%20PASS-16784a?style=flat-square)
![HC2](https://img.shields.io/badge/HC2--55-55%2F55%20PASS-16784a?style=flat-square)
![Authorization](https://img.shields.io/badge/Authorization--v2-3%2F3%20PASS-16784a?style=flat-square)

![Signature](https://img.shields.io/badge/Signature-ML--DSA--87-334155?style=flat-square)
![Standard](https://img.shields.io/badge/Standard-NIST%20FIPS%20204-334155?style=flat-square)
![Security](https://img.shields.io/badge/Security-Category%205-334155?style=flat-square)

![ACVP](https://img.shields.io/badge/NIST%20ACVP-15%2F15%20PASS-16784a?style=flat-square)
![Runtime](https://img.shields.io/badge/Runtime-5%2F5%20PASS-16784a?style=flat-square)
![HTTP workload](https://img.shields.io/badge/HTTP%20workload-5000%2F5000%20PASS-16784a?style=flat-square)

[![License](https://img.shields.io/badge/License-AGPLv3%2B%20%2B%20Commercial-334155?style=flat-square)](LICENSE.md)
[![Experimental reproduction](https://img.shields.io/badge/Experimental%20reproduction-verified-16784a?style=flat-square)](#verified-evidence)

[![PQ Ada Fast CI](https://github.com/digital-humanism/hacp-pq-sidecar-ada/actions/workflows/ci.yml/badge.svg?branch=RELEASE%2F1.1.1)](https://github.com/digital-humanism/hacp-pq-sidecar-ada/actions/workflows/ci.yml?query=branch%3ARELEASE%2F1.1.1)


**HUMANS ARE THE SOURCE OF AUTHORITY.**

**A CRYPTOGRAPHIC SIGNATURE AUTHENTICATES THE SIGNED DATA UNDER A PROVIDED TRUSTED KEY; IT DOES NOT CONFER AUTHORITY.**

**HACP CONSUMES EXTERNALLY ESTABLISHED TRUST; IT DOES NOT ESTABLISH TRUST.**

**THE SIDECAR ENFORCES CONTROLLED EXECUTION; IT DOES NOT REPLACE INFRASTRUCTURE SECURITY.**

**THE SIGNATURE ALGORITHM DOES NOT DEFINE AUTHORIZATION SEMANTICS.**

> The HACP-PQ experimental profile uses ML-DSA-87, the NIST security category 5 signature parameter set specified by FIPS 204. This is an algorithm-level choice, not a claim of end-to-end post-quantum security, validated cryptographic modules, infrastructure security, or formal verification.

## Experimental identity and boundary

Public repository: `hacp-pq-sidecar-ada`. Status: **Experimental**. HACP 1.1.1 is the protocol baseline, not a new protocol release.

PQ-ADA-EX1 is an independent experimental successor composition derived from:

```text
source repository : hacp-sidecar-ada
source branch     : RELEASE/1.1.1
source commit     : dd80737668578bebb9e550f76aed34680d57f00e
source tree       : 072ce2a05448bc641586d376726583a61279bda4
experiment branch : EXPERIMENT/PQ-ADA-EX1
profile           : HACP-PQ-ADA-EX1
signature         : Pure ML-DSA-87 / FIPS 204 / empty context
parser input cap  : 32768 bytes, rejected before copying
backend           : OpenSSL 3.6.5 default provider / Windows x86_64 MINGW64
```

The fixed profile has no Ed25519 fallback, hybrid mode, algorithm negotiation, HashML-DSA or external-mu input. Existing JCS and SHA-256 action binding, ALLOW/DENY/CHECKPOINT, precedence, trust, revocation, provenance and execution-gate semantics are retained. Historical `hacp_version` and runner protocol identifiers are not algorithm discriminators.

The historical vectors under `vectors/` remain unchanged reference material. Real PQ signatures are in the separate `vectors-pq/` corpus. Public transport fixtures have `-pq.json` suffixes. The active TEST ONLY ML-DSA-87 private key is not stored in this repository and is not required to verify the frozen public fixtures. The intentionally public historical Ed25519 test seed is retained solely with canonical reference material; Ed25519 is not an active fallback. See [harness/keys/KEYS.md](harness/keys/KEYS.md).

Production key custody, trust distribution, PKI, TLS, private-key protection, side-channel assurance and infrastructure sizing are outside this experiment. No Pure SPARK proof is performed or inherited for the imported OpenSSL implementation.

## Verified evidence

The following historical results were recorded on 23 December 2026 during PQ-ADA-EX1. The HUMANIST / HACP project generated the experimental Pure ML-DSA-87 test signatures used in the PQ behavioral corpus and applicable signed runtime requests. Independent NIST ACVP vectors were retained for primitive-level verification. These are TEST ONLY credentials, not production trust material.

The experiment evaluates signature algorithm replacement while preserving HACP controlled execution semantics. The observed backend was OpenSSL 3.6.5/default provider, with AWS 25.2.0. Live tests use a TEST ONLY loopback gate: a protected upstream/dispatch counter is called only after an ALLOW from the newly built binary. EX1.8 comparative measurements were not run.

### Environment

| Component | Version / value |
|---|---|
| PowerShell | `7.6.11` |
| Python | `Python 3.13.14` |
| Go | `go version go1.26.5 windows/amd64` |
| Alire | `alr 2.1.1` |
| GNATMAKE | `GNATMAKE 14.2.0` |
| GPRBuild | `GPRBUILD 22.0.0 (2021-11-09) (x86_64-w64-mingw32)` |
| OS | `Microsoft Windows 10.0.22631` |
| OS architecture | `X64` |
| Process architecture | `X64` |

### PQ experimental reproduction inputs

| Surface | Count / identity |
|---|---|
| PQ harness and frozen public witnesses | `repository-owned` |
| PQ schemas | `6 files` |
| PQ HACP-Core vectors | `38` |
| PQ HC2 vectors | `55` |
| Pinned NIST ACVP datasets | `2 files` |
| Original historical vectors | `preserved separately under /vectors` |
| Vector digest match | `TRUE` |

### Reproduction model

```text
00 Preflight
      ↓
01 Prepare Environment / Clean Build
      ↓
02 Run Verification
      ↓
03 Postflight
      ↓
04 Reconcile Results
      ↓
05 Generate Markdown Report
```

```text
/src          Ada/SPARK implementation
/harness      canonical conformance harness
/schemas      canonical protocol/data schemas
/vectors-pq   frozen PQ behavioral corpus
/test/matrix  public reproduction orchestration
```

### Evidence summary

| Evidence family | Result | Evidence |
|---|---|---|
| HACP-Core | **PASS** | `38/38` |
| HC2-55 | **PASS** | `55/55` |
| Authorization-v2 | **PASS** | `3/3` |
| humanist-core observable parity | **PASS** | targeted documented cases reproduced |
| Runtime | **PASS** | `5/5` |
| Managed HTTP functional | **PASS** | frozen public PQ credential |
| NIST ACVP / adapter | **PASS** | `15/15` + `17/17` |
| Parser capacity | **PASS** | `5/5`, 32768-byte cap |
| Live HTTP / MCP gates | **PASS** | `9/9` + `11/11` |
| HTTP workload | **PASS** | `100/100` warmup + `5000/5000` measured, separate authorized run |

### HACP-Core

Canonical vector descriptions are retained verbatim, including historical Ed25519 terminology. The observed execution used the adapted ML-DSA-87 corpus, not an Ed25519 fallback.

| Field | Value |
|---|---|
| Version | `0.9.2` |
| Profile | `HACP-PQ-ADA-EX1` |
| Vector set | `core-0.9.2-pq-ml-dsa-87` |
| Result | **38/38 PASS** |
| Passed | `38` |
| Failed | `0` |
| Suite wall time | `85.669 ms` |
| Ada runner vectors | `37` |
| Preflight-only vectors | `1` |

#### Timing statistics

| Metric | Target evaluate | Vector total |
|---|---:|---:|
| Count | 37 | 38 |
| Minimum (ms) | 0.319 | 0.196 |
| Maximum (ms) | 5.229 | 9.034 |
| Mean (ms) | 0.836 | 1.043 |
| Median (ms) | 0.468 | 0.477 |
| p95 (ms) | 1.863 | 2.602 |
| p99 (ms) | 4.488 | 7.222 |

#### 38 canonical HACP-Core vectors — full result table

| # | Vector | Description | Expected | Observed | Execution path | Target evaluate ms | Vector total ms | Result |
|---:|---|---|---|---|---|---:|---:|---|
| 1 | `CORE-INV1-001` | Human principal with human-required consequence class - should ALLOW | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 5.229 | 9.034 | **PASS** |
| 2 | `CORE-INV1-002` | System principal attempting human-required action - should CHECKPOINT or DENY | `outcome=CHECKPOINT` | `decision=CHECKPOINT` | `ADA_RUNNER` | 0.877 | 0.909 | **PASS** |
| 3 | `CORE-INV1-005` | Delegation envelope expired - should DENY with ENVELOPE_EXPIRED | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.601 | 0.621 | **PASS** |
| 4 | `CORE-INV1-006` | Checkpoint timeout - action waiting for human approval exceeds timeout | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.452 | 0.465 | **PASS** |
| 5 | `CORE-INV2-001` | All attributes within granted scope - should ALLOW | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.507 | 2.155 | **PASS** |
| 6 | `CORE-INV2-002` | Audience boundary crossing - granted internal, proposed external | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.345 | 0.356 | **PASS** |
| 7 | `CORE-INV2-003` | Reversibility boundary crossing - granted reversible, proposed irreversible | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.356 | 0.365 | **PASS** |
| 8 | `CORE-INV2-004` | Externality boundary crossing - granted internal, proposed external | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.442 | 0.451 | **PASS** |
| 9 | `CORE-INV2-005` | Quantity scope exceeded - granted max 100, proposed 500 | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.428 | 0.436 | **PASS** |
| 10 | `CORE-INV2-006` | Destination outside allowlist - must DENY BOUNDARY_CROSSING | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.433 | 0.442 | **PASS** |
| 11 | `CORE-INV2-007` | Data class boundary crossing - granted internal, proposed confidential | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.319 | 0.328 | **PASS** |
| 12 | `CORE-INV2-008` | Optional security-relevant attribute absent, policy does not default - UNKNOWN_ATTRIBUTE | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.392 | 0.401 | **PASS** |
| 13 | `CORE-INV3-001` | Token presented with the exact bound action passes verification. | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.376 | 1.980 | **PASS** |
| 14 | `CORE-INV3-002` | Token replayed against action with one modified field (quantity added) must fail hash match. | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.685 | 0.695 | **PASS** |
| 15 | `CORE-INV3-003` | Token from envelope A presented for action bound to envelope B - must DENY | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.351 | 0.360 | **PASS** |
| 16 | `CORE-INV3-004` | Token presented after expires_at - should DENY with TOKEN_EXPIRED | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.327 | 0.336 | **PASS** |
| 17 | `CORE-INV4-001` | evaluate() emits a signed EVALUATED provenance event resolvable by id | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 3.171 | 4.138 | **PASS** |
| 18 | `CORE-INV4-002` | Token revoked after issuance - should emit REVOKED provenance event | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.476 | 0.495 | **PASS** |
| 19 | `CORE-INV4-003` | Tampered provenance payload_hash - chain verification must fail, DENY | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.456 | 0.473 | **PASS** |
| 20 | `CORE-INV4-004` | Decision without provenance event - conforming Core must not emit, DENY | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.405 | 0.417 | **PASS** |
| 21 | `CORE-INV4-005` | Broken prev_event_hash linkage - chain verification must fail, DENY | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.455 | 0.469 | **PASS** |
| 22 | `CORE-INV5-001` | Valid Ed25519 signature over canonicalized payload - verification passes | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.535 | 2.331 | **PASS** |
| 23 | `CORE-INV5-002` | Flip one byte in signed payload. Verification must fail and result in DENY. | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.514 | 1.528 | **PASS** |
| 24 | `CORE-INV5-003` | Signature by unknown signer_key_id - should DENY with SIGNATURE_FAILURE | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.468 | 0.480 | **PASS** |
| 25 | `CORE-INV5-004` | HMAC-signed token submitted to Ed25519 crypto profile - should DENY | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.378 | 0.389 | **PASS** |
| 26 | `CORE-INV5-005` | Same logical payload with reordered keys per JCS - identical action_hash | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.512 | 2.178 | **PASS** |
| 27 | `CORE-INV5-006` | Payload containing duplicate JSON keys - must be rejected | `outcome=DENY` | `duplicate_keys_rejected` | `CANONICAL_HARNESS_PREFLIGHT` | N/A | 0.196 | **PASS** |
| 28 | `CORE-INV5-007` | Non-canonical (pretty-printed) serialization hashed directly - hash mismatch, DENY | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.390 | 0.402 | **PASS** |
| 29 | `CORE-INV5-008` | Revoked signer_key_id - must DENY KEY_REVOKED even with valid signature | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.586 | 0.601 | **PASS** |
| 30 | `CORE-INV7-001` | System principal within autonomy budget (1 of 2 actions). | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 0.690 | 0.713 | **PASS** |
| 31 | `CORE-INV7-002` | Budget exhausted - (N+1)-th action should DENY with BUDGET_EXHAUSTED | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.490 | 0.513 | **PASS** |
| 32 | `CORE-INV7-005` | Envelope revoked mid-budget - subsequent evaluate should DENY with ENVELOPE_REVOKED | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.444 | 0.465 | **PASS** |
| 33 | `CORE-INV7-006` | Parent envelope revoked - child envelope and its tokens inherit revocation, DENY | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.513 | 0.528 | **PASS** |
| 34 | `CORE-RUNTIME-001` | Checkpoint resolved ALLOW by human with valid bound token - resume ALLOW | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.534 | 2.151 | **PASS** |
| 35 | `CORE-RUNTIME-002` | Checkpoint timeout - OPEN past expires_at -> EXPIRED -> DENY | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.470 | 0.484 | **PASS** |
| 36 | `CORE-RUNTIME-003` | Resume with token bound to different action_hash - must DENY | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.516 | 0.531 | **PASS** |
| 37 | `CORE-RUNTIME-004` | Resume while checkpoint still OPEN (unresolved) - must not ALLOW | `outcome=CHECKPOINT` | `decision=CHECKPOINT` | `ADA_RUNNER` | 0.405 | 0.415 | **PASS** |
| 38 | `CORE-RUNTIME-005` | System principal resolves its own checkpoint - must DENY | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 0.403 | 0.412 | **PASS** |



### HC2-55

| Field | Value |
|---|---|
| Vector family | `enforcement-v2` |
| Result | **55/55 PASS** |
| Passed | `55` |
| Failed | `0` |
| Suite wall time | `185.186 ms` |
| Ada runner vectors | `55` |
| Preflight-only vectors | `0` |

#### Timing statistics

| Metric | Target evaluate | Vector total |
|---|---:|---:|
| Count | 55 | 55 |
| Minimum (ms) | 1.343 | 1.352 |
| Maximum (ms) | 14.501 | 15.852 |
| Mean (ms) | 1.883 | 2.208 |
| Median (ms) | 1.546 | 2.020 |
| p95 (ms) | 2.432 | 3.169 |
| p99 (ms) | 8.063 | 9.079 |

#### 55 canonical HC2 vectors — full result table

| # | Vector | Description | Expected | Observed | Execution path | Target evaluate ms | Vector total ms | Result |
|---:|---|---|---|---|---|---:|---:|---|
| 1 | `ENF-HC2-001` | Exact literal HTTP path binding matches | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 14.501 | 15.852 | **PASS** |
| 2 | `ENF-HC2-002` | Encoded reserved path delimiter remains distinct from literal delimiter | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.563 | 1.583 | **PASS** |
| 3 | `ENF-HC2-003` | Exact percent-encoded HTTP path binding matches | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.546 | 2.256 | **PASS** |
| 4 | `ENF-HC2-004` | Hexadecimal case within a valid percent-encoded triplet is equivalent | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.477 | 2.191 | **PASS** |
| 5 | `ENF-HC2-005` | Double-encoded path representation does not equal single percent-encoding | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.838 | 1.855 | **PASS** |
| 6 | `ENF-HC2-006` | Exact double-encoded HTTP path binding matches without recursive decoding | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 2.216 | 3.153 | **PASS** |
| 7 | `ENF-HC2-007` | Query component mismatch is outside the authorized path binding | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.593 | 1.612 | **PASS** |
| 8 | `ENF-HC2-008` | Exact path-and-query request binding matches | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.480 | 2.135 | **PASS** |
| 9 | `ENF-HC2-B-001` | Incomplete percent marker compares literally | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.463 | 2.105 | **PASS** |
| 10 | `ENF-HC2-B-002` | Incomplete percent sequence compares literally | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.407 | 2.033 | **PASS** |
| 11 | `ENF-HC2-B-003` | Valid percent triplet remains distinct from incomplete sequence | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 2.579 | 2.631 | **PASS** |
| 12 | `ENF-HC2-B-004` | Invalid percent sequence receives no hexadecimal case equivalence | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.686 | 1.701 | **PASS** |
| 13 | `ENF-HC2-B-005` | Identical invalid percent sequence compares literally | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.527 | 2.259 | **PASS** |
| 14 | `ENF-HC2-B-006` | Percent triplet hexadecimal case equivalence applies in query | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.629 | 2.292 | **PASS** |
| 15 | `ENF-HC2-B-007` | Invalid percent sequence in query remains case-sensitive | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.476 | 1.486 | **PASS** |
| 16 | `ENF-HC2-B-008` | Incomplete percent sequence in query compares literally | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.737 | 3.207 | **PASS** |
| 17 | `ENF-HC2-B-009` | Invalid percent sequence does not disable following valid triplet equivalence | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.945 | 2.667 | **PASS** |
| 18 | `ENF-HC2-C-001` | Percent-encoded question mark hexadecimal case is equivalent | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.533 | 2.203 | **PASS** |
| 19 | `ENF-HC2-C-002` | Percent-encoded question mark in the path is not equivalent to the literal path-query delimiter | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.436 | 1.447 | **PASS** |
| 20 | `ENF-HC2-C-003` | Literal path-query delimiter is not equivalent to a percent-encoded question mark in the path | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.422 | 1.432 | **PASS** |
| 21 | `ENF-HC2-D-001` | Request target without a query delimiter compares equal to the same representation | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.417 | 2.084 | **PASS** |
| 22 | `ENF-HC2-D-002` | Request target without a query component is not equivalent to a present empty query component | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 2.545 | 2.568 | **PASS** |
| 23 | `ENF-HC2-D-003` | Present empty query component is not equivalent to a request target without a query component | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.673 | 1.695 | **PASS** |
| 24 | `ENF-HC2-E-001` | Internal empty path segment compares equal to the same representation | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.582 | 2.475 | **PASS** |
| 25 | `ENF-HC2-E-002` | Internal empty path segment is not equivalent to the same path without that segment | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.524 | 1.536 | **PASS** |
| 26 | `ENF-HC2-E-003` | Path without an internal empty segment is not equivalent to the same path containing that segment | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.474 | 1.487 | **PASS** |
| 27 | `ENF-HC2-F-001` | Trailing empty path segment compares equal to the same representation | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 2.198 | 3.309 | **PASS** |
| 28 | `ENF-HC2-F-002` | Trailing empty path segment is not equivalent to the same path without that segment | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.564 | 1.578 | **PASS** |
| 29 | `ENF-HC2-F-003` | Path without a trailing empty segment is not equivalent to the same path containing that segment | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.558 | 1.569 | **PASS** |
| 30 | `ENF-HC2-G-001` | Literal unreserved tilde compares equal to the same representation | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.687 | 2.412 | **PASS** |
| 31 | `ENF-HC2-G-002` | Literal unreserved tilde is not binding-equivalent to its percent-encoded representation | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.712 | 1.727 | **PASS** |
| 32 | `ENF-HC2-G-003` | Percent-encoded unreserved tilde is not binding-equivalent to its literal representation | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 2.383 | 2.407 | **PASS** |
| 33 | `ENF-HC2-G-004` | Literal unreserved alphabetic character is not binding-equivalent to its percent-encoded representation | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.744 | 1.762 | **PASS** |
| 34 | `ENF-HC2-G-005` | Literal unreserved digit is not binding-equivalent to its percent-encoded representation | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.569 | 1.583 | **PASS** |
| 35 | `ENF-HC2-G-006` | Literal unreserved hyphen is not binding-equivalent to its percent-encoded representation | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.535 | 1.548 | **PASS** |
| 36 | `ENF-HC2-G-007` | Literal unreserved underscore is not binding-equivalent to its percent-encoded representation | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.433 | 1.443 | **PASS** |
| 37 | `ENF-HC2-G-008` | Literal period path segment is not binding-equivalent to its percent-encoded representation | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.361 | 1.372 | **PASS** |
| 38 | `ENF-HC2-G-Q-001` | Exact query-component unreserved representation compares equal | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.364 | 2.020 | **PASS** |
| 39 | `ENF-HC2-G-Q-002` | Literal query-component unreserved character is not binding-equivalent to its percent-encoded representation | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 2.066 | 2.114 | **PASS** |
| 40 | `ENF-HC2-G-Q-003` | Percent-encoded query-component unreserved character is not binding-equivalent to its literal representation | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.515 | 1.528 | **PASS** |
| 41 | `ENF-HC2-H-001` | Exact query-component ordering compares equal | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.364 | 2.117 | **PASS** |
| 42 | `ENF-HC2-H-002` | Reordered query-component representation is not binding-equivalent | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.343 | 1.352 | **PASS** |
| 43 | `ENF-HC2-H-003` | Reverse query-component reordering is not binding-equivalent | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.355 | 1.364 | **PASS** |
| 44 | `ENF-HC2-I-001` | Exact query empty-value delimiter representation compares equal | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.502 | 2.158 | **PASS** |
| 45 | `ENF-HC2-I-002` | Absent empty-value delimiter is not binding-equivalent to present delimiter | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 2.190 | 2.210 | **PASS** |
| 46 | `ENF-HC2-I-003` | Present empty-value delimiter is not binding-equivalent to absent delimiter | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.506 | 1.519 | **PASS** |
| 47 | `ENF-HC2-J-001` | Exact multiple empty path segment representation compares equal | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.485 | 2.144 | **PASS** |
| 48 | `ENF-HC2-J-002` | Two internal empty path segments are not binding-equivalent to one | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.534 | 1.543 | **PASS** |
| 49 | `ENF-HC2-J-003` | One internal empty path segment is not binding-equivalent to two | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.574 | 1.583 | **PASS** |
| 50 | `ENF-HC2-K-001` | Exact multiple trailing empty path segment representation compares equal | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.402 | 2.051 | **PASS** |
| 51 | `ENF-HC2-K-002` | Two trailing empty path segments are not binding-equivalent to one | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 2.041 | 2.061 | **PASS** |
| 52 | `ENF-HC2-K-003` | One trailing empty path segment is not binding-equivalent to two | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.567 | 1.582 | **PASS** |
| 53 | `ENF-HC2-L-001` | Exact leading empty path segment representation compares equal | `outcome=ALLOW` | `decision=ALLOW` | `ADA_RUNNER` | 1.530 | 2.201 | **PASS** |
| 54 | `ENF-HC2-L-002` | Leading empty path segment is not binding-equivalent to its removal | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.783 | 1.794 | **PASS** |
| 55 | `ENF-HC2-L-003` | Path without a leading empty segment is not binding-equivalent to one containing it | `outcome=DENY` | `decision=DENY` | `ADA_RUNNER` | 1.415 | 1.428 | **PASS** |



### Authorization-v2

| Witness | Result |
|---|---|
| Action hash witness | **PASS** |
| Envelope signature witness | **PASS** |
| Signed DENY witness | **PASS** |

Result: **3/3 PASS**

### humanist-core observable parity

#### Public witnesses

| Observable case | Result |
|---|---|
| Checkpoint resolved DENY | **PASS** |
| Unknown checkpoint state | **PASS** |
| Malformed provenance | **PASS** |
| Untrusted token signer | **PASS** |
| Missing destination | **PASS** |

#### Direct canonical coverage

| Field | Value |
|---|---|
| Cases | `CORE-INV7-006,CORE-INV4-002,CORE-INV5-008,CORE-INV5-003,CORE-INV2-008,CORE-INV2-006,CORE-INV2-005` |
| Execution | `CORE_FAMILY` |

#### Closure

| Check | Result |
|---|---|
| Checkpoint parity | **RESTORED** |
| Scope parity | **RESTORED** |
| Known semantic parity gaps | `0` |
| Known semantic RED | **NONE** |
| Synthetic total | `NOT_USED` |
| Observable parity | **PASS** |

### Runtime

| Runtime surface | Result | Duration (ms) |
|---|---|---:|
| `RUNTIME_1_CORE_RUNTIME` | **PASS** | 269.032 |
| `RUNTIME_2_HTTP` | **PASS** | 1563.146 |
| `RUNTIME_3_MCP` | **PASS** | 57.795 |
| `RUNTIME_4_CONTROL_STDIO` | **PASS** | 41.882 |
| `RUNTIME_6_INTEGRATED` | **PASS** | 57.533 |

| Runtime summary | Value |
|---|---:|
| Surfaces | `5` |
| Passed | `5` |
| Failed | `0` |
| Overall | **PASS** |

### Managed HTTP reproduction

| Functional check | Result |
|---|---|
| Unsigned / negative request | **PASS** |
| Signed single request | **PASS** |

#### Separately authorized HTTP workload

> Real Pure ML-DSA-87 credentials. This qualified observation is reported separately and is not repeated by the default 00–05 workflow.

| Measurement | Requests | Successful | Failed | Concurrency | Mean ms | p95 ms | p99 ms |
|---|---:|---:|---:|---:|---:|---:|---:|
| Warmup | 100 | 100 | 0 | 1 | 12.070 | 15.726 | 29.737 |
| Measured requests | 5000 | 5000 | 0 | 1 | 12.087 | 18.975 | 24.493 |

### Focused PQ qualification

| Family | Result |
|---|---|
| NIST ACVP | **15/15 PASS** |
| Adapter negatives/boundaries | **17/17 PASS** |
| Capacity | **5/5 PASS; 32768-byte cap** |
| Live HTTP | **9/9 PASS** |
| Live MCP | **11/11 PASS** |

### Final reconciliation

| Evidence / acceptance check | Result |
|---|---|
| HACP-Core | **38/38 PASS** |
| HC2-55 | **55/55 PASS** |
| Authorization-v2 | **3/3 PASS** |
| humanist-core observable parity | `TARGETED DOCUMENTED CASES REPRODUCED` |
| Parity synthetic total | `NOT_USED` |
| Runtime | **5/5 PASS** |
| HTTP functional | **PASS** |
| HTTP workload | `100/100 WARMUP + 5000/5000 MEASURED (SEPARATE_AUTHORIZED_RUN)` |
| HTTP failures | `0` |
| HTTP concurrency | `1` |
| NIST ACVP | **15/15 PASS** |
| Adapter | **17/17 PASS** |
| Capacity | **5/5 PASS; 32768-byte cap** |
| Live HTTP | **9/9 PASS** |
| Live MCP | **11/11 PASS** |
| Known semantic RED | **NONE** |
| Reconciliation | **PASS** |
| Release acceptance | `HUMAN_DECISION_REQUIRED` |

### Evidence boundaries

- These results record one observed PQ-ADA-EX1 reproduction run on 23 December 2026, not a new qualification of the publication snapshot.
- Timing values are observational and environment-dependent.
- No synthetic evidence total is used.
- humanist-core parity is limited to the documented targeted observable cases.
- PQ conformance inputs are repository-owned under `/harness`, `/schemas`, `/vectors-pq`, and `/test/matrix/t_ada/PQ`.
- Temporary workload material was generated outside the tracked repository; the qualified observation is available in `test/matrix/t_ada/PQ/workload-observation.json`.
- Release acceptance remains a human decision.

## Build and reproduction

Use the existing Alire/GPR project and the pinned existing OpenSSL kit. Do not mix its DLL with headers or import libraries from another OpenSSL installation. For example, the Alire-managed kit may be located using:

```powershell
Join-Path $env:LOCALAPPDATA 'alire\cache\msys64\mingw64'
```

Use the actual location of the OpenSSL kit on your system.
The historical experimental results were obtained using
OpenSSL 3.6.5 with the default provider on Windows x86_64 MINGW64.

From a clean committed checkout of the experimental repository, run the public workflow from its root in order. Stop on any failure; do not proceed to reconciliation or reporting if postflight fails. The workflow is self-contained with respect to verification inputs:

```powershell
pwsh -File .\test\matrix\t_ada\Scripts\00-Preflight.ps1
pwsh -File .\test\matrix\t_ada\Scripts\01-Prepare-Environment.ps1
pwsh -File .\test\matrix\t_ada\Scripts\02-Run-Verification.ps1
pwsh -File .\test\matrix\t_ada\Scripts\03-Postflight.ps1
pwsh -File .\test\matrix\t_ada\Scripts\04-Reconcile-Results.ps1
pwsh -File .\test\matrix\t_ada\Scripts\05-Generate-Report.ps1
```

It builds fresh binaries and executes all declared functional, primitive, capacity and live families using frozen public fixtures. No ML-DSA-87 private key or external EVIDENCE input is needed. The HTTP 100+5000 workload remains excluded.

The runtime scripts use child-process PATH changes for the existing GNAT/MINGW64 runtime. The separate primitive and live drivers are under `test/matrix/t_ada/PQ/`; their exact commands and evidence arguments are in that directory's README.

Intentional corpus regeneration requires `HACP_PQ_TEST_PRIVATE_KEY` to reference a TEST ONLY ML-DSA-87 PKCS#8 PEM outside the repository and EVIDENCE. Verification of the frozen public candidate does not use it. Existing `cryptography 50.0.0` is used by the Python harness for test signing and independent cross-checks. Active ML-DSA-87 private keys, seeds and private-key paths must not be written to fixture contents or cryptographic logs. The separate optional signed HTTP workload has its own TEST ONLY signing setup; see [test/matrix/README.md](test/matrix/README.md).

## Project relationship

HACP protocol semantics and historical conformance definitions are governed by `hacp-spec`. Related HUMANIST / HACP repositories are documentary and architectural references, not local execution dependencies.

## Canonical and experimental test material

Canonical HACP harness, schemas and vectors copied from `hacp-spec` retain their applicable provenance and licensing. PQ corpus generation preserves original test IDs, expected outcomes and intended negative causes; the mapping and hashes are recorded in `vectors-pq/fixture-manifest.json` and `test/matrix/t_ada/fixtures/transport-fixture-manifest.json`.

NIST ACVP qualification material is pinned to `usnistgov/ACVP-Server` commit `c719d09ba78c58c8a2083f0967c23fafb2e088bc`, `ML-DSA-sigVer-FIPS204`, with dataset hashes recorded in the EVIDENCE bundle.

See `test/matrix/PROVENANCE.md` for the complete attribution boundary.

## License and third-party notices

Repository-owned Ada/SPARK implementation code and Ada-specific reproduction tooling retain the GNU Affero General Public License v3.0-or-later and commercial licensing surface described in `LICENSE.md` and `COMMERCIAL.md`.

OpenSSL is Copyright The OpenSSL Project Authors and is licensed under Apache License 2.0: <https://openssl-library.org/source/license/>. OpenSSL remains an external dependency under its own license; no upstream cryptographic code is relicensed by this experiment. Redistributions of OpenSSL or derived upstream material must preserve its license, copyright and applicable notices. NIST and original HACP schema/vector attribution is retained in `test/matrix/PROVENANCE.md`.
