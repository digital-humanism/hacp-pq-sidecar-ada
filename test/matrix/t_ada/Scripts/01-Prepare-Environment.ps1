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

$TAda =
    Split-Path -Parent $PSScriptRoot

$Matrix =
    Split-Path -Parent $TAda

$TestRoot =
    Split-Path -Parent $Matrix

$RepoRoot =
    Split-Path -Parent $TestRoot

$Preflight =
    Join-Path $PSScriptRoot '00-Preflight.ps1'

& $Preflight

if ($LASTEXITCODE -notin @(0, $null)) {
    throw "Preflight failed with exit code $LASTEXITCODE"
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

# Capture the selected checkout before removing local build outputs.
$PublicHead = git --no-optional-locks -C $RepoRoot rev-parse HEAD
if ($LASTEXITCODE -ne 0 -or -not $PublicHead) {
    throw 'Cannot resolve public reproduction HEAD.'
}
$PublicTree = git --no-optional-locks -C $RepoRoot rev-parse 'HEAD^{tree}'
if ($LASTEXITCODE -ne 0 -or -not $PublicTree) {
    throw 'Cannot resolve public reproduction tree.'
}
Assert-PublicSourceState

Set-Location -LiteralPath $RepoRoot

$RunRoot =
    Join-Path `
        ([System.IO.Path]::GetTempPath()) `
        'hacp-pq-sidecar-ada-ex1'

if (Test-Path -LiteralPath $RunRoot) {
    Remove-Item `
        -LiteralPath $RunRoot `
        -Recurse `
        -Force
}

$EvidenceRoot =
    Join-Path $RunRoot 'evidence'

New-Item `
    -ItemType Directory `
    -Path $EvidenceRoot `
    -Force |
    Out-Null

$RunContext =
    [ordered]@{
        run_id =
            [guid]::NewGuid().ToString()

        release =
            'PQ-ADA-EX1'

        baseline_release =
            '1.1.1'

        profile =
            'Pure ML-DSA-87 / FIPS 204 / empty context'

        implementation =
            'Ada/SPARK'

        started_at =
            (Get-Date).ToString('o')

        repository_root =
            $RepoRoot

        repository_head =
            $PublicHead

        repository_tree =
            $PublicTree
    }

$RunContext |
    ConvertTo-Json -Depth 10 |
    Set-Content `
        -LiteralPath (Join-Path $RunRoot 'run-context.json') `
        -Encoding utf8NoBOM

Write-Host "RUN_ID=$($RunContext.run_id)"
Write-Host "RUN_STARTED_AT=$($RunContext.started_at)"
Write-Host "RUN_ROOT=$RunRoot"

$Bin =
    Join-Path $RepoRoot 'bin'

$Obj =
    Join-Path $RepoRoot 'obj'

$PQBin =
    Join-Path $RepoRoot 'test\matrix\t_ada\PQ\bin'

$PQObj =
    Join-Path $RepoRoot 'test\matrix\t_ada\PQ\obj'

foreach ($Dir in @(
    $Bin,
    $Obj,
    $PQBin,
    $PQObj
)) {
    if (Test-Path -LiteralPath $Dir) {
        Remove-Item `
            -LiteralPath $Dir `
            -Recurse `
            -Force
    }

    New-Item `
        -ItemType Directory `
        -Path $Dir |
        Out-Null
}

Write-Host '=== PUBLIC ADA CLEAN BUILD ==='

& alr exec -- gprbuild `
    -P (Join-Path $RepoRoot 'hacp_ada.gpr')

$BuildExit = $LASTEXITCODE

Write-Host "BUILD_EXIT_CODE=$BuildExit"

if ($BuildExit -ne 0) {
    throw "Ada build failed with exit code $BuildExit"
}

& alr exec -- gprbuild `
    -P (Join-Path $RepoRoot 'test\matrix\t_ada\PQ\pq_tests.gpr')

$PQBuildExit = $LASTEXITCODE
Write-Host "PQ_TEST_BUILD_EXIT_CODE=$PQBuildExit"
if ($PQBuildExit -ne 0) {
    throw "PQ test build failed with exit code $PQBuildExit"
}

$Executables =
    @(
        Get-ChildItem `
            -LiteralPath $Bin `
            -File `
            -Filter '*.exe'
    )

$ExpectedExecutables = @(
    'hacp_ada_auth_v2_runner.exe',
    'hacp_ada_controlplane.exe',
    'hacp_ada_integrated.exe',
    'hacp_ada_mcp.exe',
    'hacp_ada_proxy.exe',
    'hacp_ada_runner.exe'
)

$ActualExecutableNames =
    @(
        $Executables |
            Sort-Object Name |
            ForEach-Object Name
    )

$ExecutableDiff =
    @(
        Compare-Object `
            $ExpectedExecutables `
            $ActualExecutableNames
    )

if ($ExecutableDiff.Count -ne 0) {
    Write-Host '=== EXECUTABLE SET DIFF ==='
    $ExecutableDiff | Format-Table -AutoSize

    throw 'Unexpected executable set.'
}

Write-Host "EXE_COUNT=$($Executables.Count)"

foreach ($Exe in ($Executables | Sort-Object Name)) {
    Write-Host "EXE=$($Exe.Name)"
}

Write-Host 'ADA_BUILD=PASS'
