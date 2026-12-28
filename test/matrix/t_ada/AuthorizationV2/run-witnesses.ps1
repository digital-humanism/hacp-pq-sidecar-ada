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

$WitnessDir =
    Join-Path $RepoRoot 'test\matrix\t_ada\fixtures\auth-v2'

$Runner =
    Join-Path $RepoRoot 'bin\hacp_ada_auth_v2_runner.exe'

foreach ($Required in @(
    $Runner
)) {
    if (-not (Test-Path -LiteralPath $Required -PathType Leaf)) {
        throw "Authorization-v2 input missing: $Required"
    }
}

if (-not (Test-Path -LiteralPath $WitnessDir -PathType Container)) {
    throw "Frozen Authorization-v2 witness directory missing: $WitnessDir"
}

function Invoke-Witness {
    param(
        [Parameter(Mandatory)]
        [string]$Name,

        [Parameter(Mandatory)]
        [string]$File,

        [Parameter(Mandatory)]
        [string]$ExpectedDecision,

        [Parameter(Mandatory)]
        [string]$ExpectedReason
    )

    $Witness =
        Get-Content `
            -LiteralPath $File `
            -Raw `
            -Encoding UTF8 |
        ConvertFrom-Json

    $Request =
        [ordered]@{
            protocol_version = '1'
            operation        = 'evaluate'
            vector_id        = $Name
            input            = $Witness.input
            policy_context   = $Witness.policy_context
        } |
        ConvertTo-Json `
            -Depth 100 `
            -Compress

    $Output =
        @(
            $Request |
                & $Runner
        )

    $RC =
        if ($null -eq $LASTEXITCODE) {
            0
        }
        else {
            $LASTEXITCODE
        }

    if ($RC -ne 0) {
        throw "$Name runner exit code $RC"
    }

    if ($Output.Count -lt 1) {
        throw "$Name returned no response"
    }

    $Response =
        $Output[-1] |
        ConvertFrom-Json

    $Decision =
        [string]$Response.decision

    $Reasons =
        @(
            $Response.reason_codes |
                ForEach-Object {
                    [string]$_
                }
        )

    if ($Decision -ne $ExpectedDecision) {
        throw (
            "$Name expected decision $ExpectedDecision, " +
            "observed $Decision"
        )
    }

    if ($Reasons -notcontains $ExpectedReason) {
        throw (
            "$Name expected reason $ExpectedReason, " +
            "observed: $($Reasons -join ',')"
        )
    }

    Write-Host "$Name=PASS"
}

Invoke-Witness `
        -Name 'ACTION_HASH_WITNESS' `
        -File (Join-Path $WitnessDir 'action_hash_witness.json') `
        -ExpectedDecision 'DENY' `
        -ExpectedReason 'SIGNATURE_FAILURE'

    Invoke-Witness `
        -Name 'ENVELOPE_SIGNATURE_WITNESS' `
        -File (Join-Path $WitnessDir 'envelope_signature_witness.json') `
        -ExpectedDecision 'DENY' `
        -ExpectedReason 'SIGNATURE_FAILURE'

    Invoke-Witness `
        -Name 'SIGNED_DENY_WITNESS' `
        -File (Join-Path $WitnessDir 'signed_deny_witness.json') `
        -ExpectedDecision 'DENY' `
        -ExpectedReason 'POLICY_DENIED'

    Write-Host 'ADA_AUTHORIZATION_V2_WITNESSES=PASS'
    Write-Host 'RESULT=3/3'
    Write-Host 'ERRORS=NONE'
