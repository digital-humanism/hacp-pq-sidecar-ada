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
$PSNativeCommandUseErrorActionPreference = $false
$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..\..')).Path
$Evidence = $env:HACP_PQ_FAMILY_EVIDENCE
if ([string]::IsNullOrWhiteSpace($Evidence)) {
    $Evidence = Join-Path ([System.IO.Path]::GetTempPath()) ('hacp-pq-capacity-' + [guid]::NewGuid().ToString('N'))
}
New-Item -ItemType Directory -Path $Evidence -Force | Out-Null
python (Join-Path $PSScriptRoot 'run_capacity_tests.py') `
    --driver (Join-Path $PSScriptRoot 'bin\pq_parser_driver.exe') `
    --repo $RepoRoot `
    --evidence $Evidence
if ($LASTEXITCODE -ne 0) {
    throw "PQ capacity qualification failed with exit code $LASTEXITCODE"
}
Write-Host 'PQ_CAPACITY=PASS'
