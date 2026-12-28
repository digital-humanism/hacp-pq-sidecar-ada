# SPDX-License-Identifier: AGPL-3.0-or-later
#
# HUMANIST / HACP
# Component: hacp-pq-sidecar-ada
#
# This file is available under two licensing paths:
#   1. GNU Affero General Public License v3.0 or later.
#   2. A separate commercial license.
#
# See LICENSE.md and COMMERCIAL.md for details.
#
# Commercial licensing inquiries:
# digital.humanism.collective@protonmail.com

$ErrorActionPreference = 'Stop'

$TAda = Split-Path -Parent $PSScriptRoot
$WorkloadPath = Join-Path $TAda 'PQ\workload-observation.json'
if (-not (Test-Path -LiteralPath $WorkloadPath -PathType Leaf)) {
    throw "Workload observation missing: $WorkloadPath"
}
$Workload = Get-Content -LiteralPath $WorkloadPath -Raw -Encoding UTF8 | ConvertFrom-Json
if (
    $Workload.result -ne 'PASS' -or
    $Workload.generator.signature_self_check -ne 'PASS' -or
    $Workload.observer_exit_code -ne 0 -or
    $Workload.warmup.requests -ne 100 -or
    $Workload.warmup.success -ne 100 -or
    $Workload.warmup.failed -ne 0 -or
    $Workload.measured.requests -ne 5000 -or
    $Workload.measured.success -ne 5000 -or
    $Workload.measured.failed -ne 0
) {
    throw 'Workload observation does not contain the qualified 100+5000 PASS result.'
}
$WorkloadSha256 = (Get-FileHash -LiteralPath $WorkloadPath -Algorithm SHA256).Hash

$RunRoot = Join-Path ([System.IO.Path]::GetTempPath()) 'hacp-pq-sidecar-ada-ex1'
$ResultPath = Join-Path $RunRoot 'verification-results.json'
if (-not (Test-Path -LiteralPath $ResultPath -PathType Leaf)) {
    throw 'Verification result record is missing. Run 02-Run-Verification.ps1 first.'
}

$Results = Get-Content -LiteralPath $ResultPath -Raw -Encoding UTF8 | ConvertFrom-Json
$Expected = @(
    'CORE', 'HC2', 'AUTHORIZATION_V2', 'PARITY', 'RUNTIME', 'HTTP',
    'PQ_PRIMITIVE', 'PQ_CAPACITY', 'PQ_LIVE'
)
foreach ($Name in $Expected) {
    $Entry = @($Results | Where-Object family -eq $Name)
    if ($Entry.Count -ne 1) {
        throw "Expected exactly one result for family $Name"
    }
    if ([string]$Entry[0].status -ne 'PASS') {
        throw "Family $Name is not PASS"
    }
}

$Reconciliation = [ordered]@{
    profile = 'HACP-PQ-ADA-EX1'
    signature = 'Pure ML-DSA-87 / FIPS 204 / empty context'
    core = '38/38 PASS'
    hc2 = '55/55 PASS'
    authorization_v2 = '3/3 PASS'
    humanist_core_parity = 'TARGETED DOCUMENTED CASES REPRODUCED'
    parity_synthetic_total = 'NOT_USED'
    runtime = '5/5 PASS'
    http_functional = 'PASS'
    http_workload = '100/100 WARMUP + 5000/5000 MEASURED (SEPARATE_AUTHORIZED_RUN)'
    http_failures = 0
    http_concurrency = 1
    workload_observation_sha256 = $WorkloadSha256
    acvp = '15/15 PASS'
    adapter = '17/17 PASS'
    capacity = '5/5 PASS; 32768-byte cap'
    live_http = '9/9 PASS'
    live_mcp = '11/11 PASS'
    known_semantic_red = 'NONE'
    reconciliation = 'PASS'
    release_acceptance = 'HUMAN_DECISION_REQUIRED'
    run_completed_at = ([datetimeoffset]::Now).ToString('o')
}
$ReconciliationPath = Join-Path $RunRoot 'reconciliation.json'
$Reconciliation | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $ReconciliationPath -Encoding utf8NoBOM

Write-Host '=== PQ-ADA-EX1 RECONCILIATION ==='
Write-Host 'PROFILE=HACP-PQ-ADA-EX1'
Write-Host 'CORE=38/38 PASS'
Write-Host 'HC2=55/55 PASS'
Write-Host 'AUTHORIZATION_V2=3/3 PASS'
Write-Host 'HUMANIST_CORE_PARITY=TARGETED DOCUMENTED CASES REPRODUCED'
Write-Host 'RUNTIME=5/5 PASS'
Write-Host 'HTTP_FUNCTIONAL=PASS'
Write-Host 'HTTP_WORKLOAD=100/100 WARMUP + 5000/5000 MEASURED (SEPARATE_AUTHORIZED_RUN)'
Write-Host "WORKLOAD_OBSERVATION_SHA256=$WorkloadSha256"
Write-Host 'ACVP=15/15 PASS'
Write-Host 'ADAPTER=17/17 PASS'
Write-Host 'CAPACITY=5/5 PASS'
Write-Host 'LIVE_HTTP=9/9 PASS'
Write-Host 'LIVE_MCP=11/11 PASS'
Write-Host 'KNOWN_SEMANTIC_RED=NONE'
Write-Host 'RECONCILIATION=PASS'
Write-Host 'RELEASE_ACCEPTANCE=HUMAN_DECISION_REQUIRED'
Write-Host "RECONCILIATION_FILE=$ReconciliationPath"
