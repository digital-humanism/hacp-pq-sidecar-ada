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

$TAda = Split-Path -Parent $PSScriptRoot
$Matrix = Split-Path -Parent $TAda
$TestRoot = Split-Path -Parent $Matrix
$RepoRoot = Split-Path -Parent $TestRoot

Write-Host '=== PQ-ADA-EX1 PUBLIC REPRODUCTION POSTFLIGHT ==='

$RunRoot = Join-Path ([System.IO.Path]::GetTempPath()) 'hacp-pq-sidecar-ada-ex1'
$ContextPath = Join-Path $RunRoot 'run-context.json'
if (-not (Test-Path -LiteralPath $ContextPath -PathType Leaf)) {
    throw 'Run context missing. Run 01-Prepare-Environment.ps1 first.'
}
$Context = Get-Content -LiteralPath $ContextPath -Raw -Encoding UTF8 | ConvertFrom-Json
if (
    $Context.release -ne 'PQ-ADA-EX1' -or
    [string]::IsNullOrWhiteSpace([string]$Context.run_id) -or
    $Context.repository_root -ne $RepoRoot -or
    [string]::IsNullOrWhiteSpace([string]$Context.repository_head) -or
    [string]::IsNullOrWhiteSpace([string]$Context.repository_tree)
) {
    throw 'Run context does not identify this public reproduction checkout.'
}

$Head = git --no-optional-locks -C $RepoRoot rev-parse HEAD
if ($LASTEXITCODE -ne 0 -or $Head -cne $Context.repository_head) {
    throw "Public reproduction HEAD changed: $Head"
}
$Tree = git --no-optional-locks -C $RepoRoot rev-parse 'HEAD^{tree}'
if ($LASTEXITCODE -ne 0 -or $Tree -cne $Context.repository_tree) {
    throw "Public reproduction tree changed: $Tree"
}

# Public reproduction: only these exact untracked build products are allowed.
function Assert-PublicSourceState {
    $GeneratedStatus = @(
        '?? test/matrix/t_ada/PQ/bin/pq_parser_driver.exe',
        '?? test/matrix/t_ada/PQ/bin/pq_verifier_driver.exe'
    )
    $Status = @(git --no-optional-locks -C $RepoRoot status --porcelain=v1 --untracked-files=all --no-renames)
    if ($LASTEXITCODE -ne 0) {
        throw 'git status failed.'
    }
    $Unexpected = @($Status | Where-Object { $_ -cnotin $GeneratedStatus })
    if ($Unexpected.Count -ne 0) {
        $Unexpected | ForEach-Object { Write-Host $_ }
        throw 'Public reproduction requires unchanged committed sources and index.'
    }
}

Assert-PublicSourceState

git --no-optional-locks -C $RepoRoot -c core.whitespace=cr-at-eol diff --check
if ($LASTEXITCODE -ne 0) {
    throw 'Public reproduction diff check failed.'
}

Write-Host "RUN_ID=$($Context.run_id)"
Write-Host "REPOSITORY_HEAD=$Head"
Write-Host "REPOSITORY_TREE=$Tree"
Write-Host 'HEAD_CONTINUITY=PASS'
Write-Host 'TREE_CONTINUITY=PASS'
Write-Host 'PUBLIC_SOURCE_INTEGRITY=PASS'
Write-Host 'CANDIDATE_PATH_COUNT=0'
Write-Host 'GENERATED_TEST_BINARIES=EXCLUDED_IF_UNTRACKED'
Write-Host 'CANDIDATE_DIFF_CHECK=PASS'
Write-Host 'POSTFLIGHT_PROCESS_OWNERSHIP=VERIFIED_BY_LIVE_DRIVER'
Write-Host 'POSTFLIGHT=PASS'
