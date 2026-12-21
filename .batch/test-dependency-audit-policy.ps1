$ErrorActionPreference = 'Stop'

$evaluator = Join-Path $PSScriptRoot 'evaluate-dependency-audit.ps1'
$fixtureRoot = Join-Path ([IO.Path]::GetTempPath()) "sudoku-dependency-audit-$([guid]::NewGuid())"
New-Item -ItemType Directory -Path $fixtureRoot | Out-Null
$asOfDate = [datetime]'2026-07-28T12:00:00Z'
$checkCount = 0

function Write-JsonFixture {
    param([string]$Path, [object]$Value)
    New-Item -ItemType Directory -Path (Split-Path -Parent $Path) -Force | Out-Null
    [IO.File]::WriteAllText($Path, ($Value | ConvertTo-Json -Depth 12) + [Environment]::NewLine)
}

function New-Policy {
    param([object[]]$Exceptions = @())
    return [ordered]@{
        schemaVersion = 1
        blockAtOrAbove = 'high'
        maximumExceptionDays = 14
        exceptions = $Exceptions
    }
}

function Invoke-Control {
    param(
        [string]$Name,
        [string]$Stack,
        [string]$Tool,
        [object]$Report,
        [int]$NativeExitCode,
        [object]$Policy,
        [int]$ExpectedExitCode,
        [string]$ExpectedStatus,
        [int]$ExpectedMinimumBlocking = -1
    )

    $caseRoot = Join-Path $fixtureRoot $Name
    $reportPath = Join-Path $caseRoot 'native.json'
    $policyPath = Join-Path $caseRoot 'policy.json'
    $evidenceRoot = Join-Path $caseRoot 'evidence'
    Write-JsonFixture -Path $reportPath -Value $Report
    Write-JsonFixture -Path $policyPath -Value $Policy

    $output = & $evaluator -Stack $Stack -Tool $Tool -NativeReport $reportPath `
        -NativeExitCode $NativeExitCode -EvidenceRoot $evidenceRoot -PolicyPath $policyPath `
        -AsOfDate $asOfDate *>&1
    $actualExitCode = $LASTEXITCODE
    if ($actualExitCode -ne $ExpectedExitCode) {
        $output | Write-Host
        throw "$Name expected exit $ExpectedExitCode, received $actualExitCode"
    }

    $summary = Get-Content -LiteralPath (Join-Path $evidenceRoot 'audit/dependency-audit-summary.json') -Raw | ConvertFrom-Json
    if ($summary.status -ne $ExpectedStatus) {
        throw "$Name expected status $ExpectedStatus, received $($summary.status)"
    }
    if ($ExpectedMinimumBlocking -ge 0) {
        foreach ($countField in @('blockingFindingCount', 'unexceptedFindingCount')) {
            if ([int]$summary.$countField -lt $ExpectedMinimumBlocking) {
                throw "$Name expected $countField >= $ExpectedMinimumBlocking (blocking finding reported), received $($summary.$countField)"
            }
        }
    }
    $script:checkCount += 1
    Write-Host "  OK    $Name -> $ExpectedStatus"
}

$npmClean = @{ auditReportVersion = 2; vulnerabilities = @{} }
$npmHigh = @{
    auditReportVersion = 2
    vulnerabilities = @{
        'brace-expansion' = @{
            via = @(@{
                source = 1124334
                url = 'https://github.com/advisories/GHSA-mh99-v99m-4gvg'
                severity = 'high'
            })
        }
    }
}
$pipClean = @{ dependencies = @(@{ name = 'pytest'; version = '9.1.1'; vulns = @() }); fixes = @() }
$pipUnknown = @{
    dependencies = @(@{ name = 'fixture-package'; version = '1.0.0'; vulns = @(@{ id = 'PYSEC-2099-1'; fix_versions = @('1.0.1') }) })
    fixes = @()
}
$nugetClean = @{ version = 1; projects = @(@{ path = '/src/app.csproj' }) }
$nugetHigh = @{
    version = 1
    projects = @(@{
        path = '/src/app.csproj'
        frameworks = @(@{
            framework = 'net10.0'
            topLevelPackages = @(@{
                id = 'Fixture.Package'
                resolvedVersion = '1.0.0'
                vulnerabilities = @(@{ severity = 'High'; advisoryurl = 'https://github.com/advisories/GHSA-aaaa-bbbb-cccc' })
            })
        })
    })
}
$activeVulnerabilityException = @{
    kind = 'vulnerability'; stack = 'demoapp001'; id = 'GHSA-mh99-v99m-4gvg'; package = 'brace-expansion'
    owner = 'project-owner'; reason = 'Fixture verifies exact matching'; approvedBy = 'pull-request-review'
    introducedOn = '2026-07-28'; expiresOn = '2026-08-03'
}
$activeOutageException = @{
    kind = 'outage'; stack = 'demoapp001'; tool = 'npm-audit'
    owner = 'project-owner'; reason = 'Fixture verifies bounded registry outage'; approvedBy = 'pull-request-review'
    introducedOn = '2026-07-28'; expiresOn = '2026-07-29'
}

try {
    Invoke-Control 'npm-clean' demoapp001 npm-audit $npmClean 0 (New-Policy) 0 pass
    Invoke-Control 'pip-clean' demoapp002 pip-audit $pipClean 0 (New-Policy) 0 pass
    Invoke-Control 'nuget-clean' demoapp003 nuget-audit $nugetClean 0 (New-Policy) 0 pass
    Invoke-Control 'npm-unexcepted-high' demoapp001 npm-audit $npmHigh 1 (New-Policy) 1 fail
    Invoke-Control 'npm-active-exception' demoapp001 npm-audit $npmHigh 1 (New-Policy @($activeVulnerabilityException)) 0 excepted
    Invoke-Control 'pip-unknown-fails-closed' demoapp002 pip-audit $pipUnknown 1 (New-Policy) 1 fail
    Invoke-Control 'nuget-unexcepted-high' demoapp003 nuget-audit $nugetHigh 0 (New-Policy) 1 fail

    $expired = $activeVulnerabilityException.Clone()
    $expired.introducedOn = '2026-07-01'
    $expired.expiresOn = '2026-07-10'
    Invoke-Control 'expired-exception' demoapp001 npm-audit $npmHigh 1 (New-Policy @($expired)) 1 fail
    Invoke-Control 'policy-error-reports-blocking' demoapp001 npm-audit $npmHigh 1 (New-Policy @($expired)) 1 fail 1

    $unreadableThreshold = New-Policy
    $unreadableThreshold.blockAtOrAbove = 'severe'
    Invoke-Control 'unreadable-policy-reports-blocking' demoapp001 npm-audit $npmHigh 1 $unreadableThreshold 1 fail 1

    $overlong = $activeVulnerabilityException.Clone()
    $overlong.expiresOn = '2026-08-31'
    Invoke-Control 'overlong-exception' demoapp001 npm-audit $npmHigh 1 (New-Policy @($overlong)) 1 fail

    Invoke-Control 'unexcepted-outage' demoapp001 npm-audit @{ error = 'registry unavailable' } 1 (New-Policy) 1 fail
    Invoke-Control 'bounded-outage-exception' demoapp001 npm-audit @{ error = 'registry unavailable' } 1 (New-Policy @($activeOutageException)) 0 excepted

    Invoke-Control 'stale-active-exception' demoapp001 npm-audit $npmClean 0 (New-Policy @($activeVulnerabilityException)) 1 fail

    $missingOwner = $activeVulnerabilityException.Clone()
    $missingOwner.owner = ''
    Invoke-Control 'missing-owner' demoapp001 npm-audit $npmHigh 1 (New-Policy @($missingOwner)) 1 fail

    # BACKLOG-105: missing, empty, and malformed native report and policy file controls
    $badInputCases = @(
        @{ Name = 'missing-native-report'; ReportMode = 'missing'; PolicyMode = 'valid'; ExpectToolStatus = 'outage' }
        @{ Name = 'empty-native-report'; ReportMode = 'empty'; PolicyMode = 'valid'; ExpectToolStatus = 'outage' }
        @{ Name = 'malformed-native-report'; ReportMode = 'malformed'; PolicyMode = 'valid'; ExpectToolStatus = 'outage' }
        @{ Name = 'missing-policy-file'; ReportMode = 'valid'; PolicyMode = 'missing'; ExpectPolicyError = $true }
        @{ Name = 'empty-policy-file'; ReportMode = 'valid'; PolicyMode = 'empty'; ExpectPolicyError = $true }
        @{ Name = 'malformed-policy-file'; ReportMode = 'valid'; PolicyMode = 'malformed'; ExpectPolicyError = $true }
    )
    foreach ($case in $badInputCases) {
        $caseRoot = Join-Path $fixtureRoot $case.Name
        $reportPath = Join-Path $caseRoot 'native.json'
        $policyPath = Join-Path $caseRoot 'policy.json'
        $evidenceRoot = Join-Path $caseRoot 'evidence'
        New-Item -ItemType Directory -Path $caseRoot -Force | Out-Null

        if ($case.ReportMode -eq 'valid') {
            Write-JsonFixture -Path $reportPath -Value $npmClean
        } elseif ($case.ReportMode -eq 'empty') {
            [IO.File]::WriteAllBytes($reportPath, [byte[]]@())
        } elseif ($case.ReportMode -eq 'malformed') {
            [IO.File]::WriteAllText($reportPath, '{not-json')
        }

        if ($case.PolicyMode -eq 'valid') {
            Write-JsonFixture -Path $policyPath -Value (New-Policy)
        } elseif ($case.PolicyMode -eq 'empty') {
            [IO.File]::WriteAllBytes($policyPath, [byte[]]@())
        } elseif ($case.PolicyMode -eq 'malformed') {
            [IO.File]::WriteAllText($policyPath, '{not-json')
        }

        $out = & $evaluator -Stack demoapp001 -Tool npm-audit -NativeReport $reportPath `
            -NativeExitCode 0 -EvidenceRoot $evidenceRoot -PolicyPath $policyPath `
            -AsOfDate $asOfDate *>&1
        if ($LASTEXITCODE -ne 1) {
            $out | Write-Host
            throw "$($case.Name) expected exit 1, received $LASTEXITCODE"
        }
        $summary = Get-Content -LiteralPath (Join-Path $evidenceRoot 'audit/dependency-audit-summary.json') -Raw | ConvertFrom-Json
        if ($summary.status -ne 'fail') {
            throw "$($case.Name) expected status fail, received $($summary.status)"
        }
        if ($case.ExpectToolStatus -and $summary.toolStatus -ne $case.ExpectToolStatus) {
            throw "$($case.Name) expected toolStatus $($case.ExpectToolStatus), received $($summary.toolStatus)"
        }
        if ($case.ExpectPolicyError -and @($summary.policyErrors).Count -eq 0) {
            throw "$($case.Name) expected policyErrors to be non-empty"
        }
        $script:checkCount += 1
        Write-Host "  OK    $($case.Name) -> fail"
    }
} finally {
    if (Test-Path -LiteralPath $fixtureRoot) {
        Remove-Item -LiteralPath $fixtureRoot -Recurse -Force
    }
}

Write-Host "Dependency audit policy controls: PASS ($checkCount/$checkCount)"
exit 0
