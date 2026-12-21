$ErrorActionPreference = 'Stop'

$checker = Join-Path $PSScriptRoot 'check-ci-evidence.ps1'
$fixtures = @{
    'cucumber.json' = '[{"name":"fixture"}]'
    'pytest-cucumber.json' = '[{"name":"fixture"}]'
    'cucumber-junit.xml' = '<testsuite name="fixture" tests="1" />'
    'pytest-junit.xml' = '<testsuites><testsuite name="fixture" tests="1" /></testsuites>'
    'coverage.xml' = '<coverage line-rate="1" branch-rate="1" />'
    'component.trx' = '<TestRun name="component" />'
    'reqnroll.trx' = '<TestRun name="reqnroll" />'
    'reqnroll.ndjson' = "{`"meta`":{`"protocolVersion`":`"30.1.0`"}}`n{`"testRunStarted`":{}}`n"
    'coverage.cobertura.xml' = '<coverage line-rate="1" branch-rate="1" />'
    'lcov.info' = "TN:`nSF:app_src/fixture.ts`nDA:1,1`nend_of_record`n"
    'component-coverage.txt' = 'fixture coverage summary'
    'dependency-audit-native.txt' = '{"fixture":"native audit output"}'
}

$malformedFixtures = @{
    'cucumber.json' = '{not-valid-json'
    'pytest-cucumber.json' = '[]'
    'cucumber-junit.xml' = '<wrongroot />'
    'pytest-junit.xml' = '<broken-xml'
    'coverage.xml' = '<notcoverage />'
    'component.trx' = '<broken-trx'
    'reqnroll.trx' = '<WrongRoot />'
    'reqnroll.ndjson' = "{`"meta`":{}}`nnot json`n"
    'coverage.cobertura.xml' = '<wrongroot />'
    'lcov.info' = "TN:`nend_of_record`n"
    'component-coverage.txt' = "   `r`n   "
    'dependency-audit-native.txt' = "   `t`n"
    'dependency-audit-summary.json' = '{"schemaVersion":1,"stack":"wrong","status":"fail"}'
}

$mutationCount = 0
foreach ($stack in @('demoapp001', 'demoapp002', 'demoapp003')) {
    $root = Join-Path ([IO.Path]::GetTempPath()) "sudoku-ci-evidence-$stack-$([guid]::NewGuid())"
    try {
        $required = @(& $checker -Stack $stack -ListRequired)
        foreach ($relativePath in $required) {
            $path = Join-Path $root ($relativePath -replace '/', [IO.Path]::DirectorySeparatorChar)
            New-Item -ItemType Directory -Path (Split-Path -Parent $path) -Force | Out-Null
            if ([IO.Path]::GetFileName($path) -eq 'dependency-audit-summary.json') {
                $auditSummary = [ordered]@{
                    schemaVersion = 1
                    generatedAt = '2026-07-28T12:00:00Z'
                    stack = $stack
                    tool = "fixture-$stack"
                    status = 'pass'
                    toolStatus = 'success'
                    threshold = 'high'
                    findingCount = 0
                    unexceptedFindingCount = 0
                } | ConvertTo-Json
                [IO.File]::WriteAllText($path, $auditSummary)
            } else {
                [IO.File]::WriteAllText($path, $fixtures[[IO.Path]::GetFileName($path)])
            }
        }

        $baselineOutput = & $checker -Stack $stack -EvidenceRoot $root *>&1
        if ($LASTEXITCODE -ne 0) {
            $baselineOutput | Write-Host
            throw "$stack baseline evidence fixture must pass"
        }

        foreach ($relativePath in $required) {
            $path = Join-Path $root ($relativePath -replace '/', [IO.Path]::DirectorySeparatorChar)
            $leaf = [IO.Path]::GetFileName($path)
            $content = Get-Content -LiteralPath $path -Raw -Encoding UTF8

            # 1. Missing file
            Remove-Item -LiteralPath $path -Force
            $mutationOutput = & $checker -Stack $stack -EvidenceRoot $root *>&1
            if ($LASTEXITCODE -eq 0) {
                $mutationOutput | Write-Host
                throw "$stack evidence contract accepted missing $relativePath"
            }
            $mutationCount += 1
            Write-Host "  OK    $stack rejected missing $relativePath"

            # 2. Empty (0-byte) file (BACKLOG-105)
            [IO.File]::WriteAllBytes($path, [byte[]]@())
            $emptyOutput = & $checker -Stack $stack -EvidenceRoot $root *>&1
            if ($LASTEXITCODE -eq 0) {
                $emptyOutput | Write-Host
                throw "$stack evidence contract accepted empty $relativePath"
            }
            $mutationCount += 1
            Write-Host "  OK    $stack rejected empty $relativePath"

            # 3. Malformed content (BACKLOG-105)
            [IO.File]::WriteAllText($path, $malformedFixtures[$leaf])
            $malformedOutput = & $checker -Stack $stack -EvidenceRoot $root *>&1
            if ($LASTEXITCODE -eq 0) {
                $malformedOutput | Write-Host
                throw "$stack evidence contract accepted malformed $relativePath"
            }
            $mutationCount += 1
            Write-Host "  OK    $stack rejected malformed $relativePath"

            [IO.File]::WriteAllText($path, $content)
        }
    } finally {
        if (Test-Path -LiteralPath $root) {
            Remove-Item -LiteralPath $root -Recurse -Force
        }
    }
}

# Additional Cucumber Messages content mutation: valid JSONL without 'meta' record, and malformed JSON audit summary.
$ndjsonRoot = Join-Path ([IO.Path]::GetTempPath()) "sudoku-ci-evidence-ndjson-$([guid]::NewGuid())"
try {
    $ndjsonStack = 'demoapp003'
    foreach ($relativePath in @(& $checker -Stack $ndjsonStack -ListRequired)) {
        $path = Join-Path $ndjsonRoot ($relativePath -replace '/', [IO.Path]::DirectorySeparatorChar)
        New-Item -ItemType Directory -Path (Split-Path -Parent $path) -Force | Out-Null
        if ([IO.Path]::GetFileName($path) -eq 'dependency-audit-summary.json') {
            [IO.File]::WriteAllText($path, ([ordered]@{ schemaVersion = 1; generatedAt = '2026-07-28T12:00:00Z'; stack = $ndjsonStack; tool = 'fixture'; status = 'pass'; toolStatus = 'success'; threshold = 'high'; findingCount = 0; unexceptedFindingCount = 0 } | ConvertTo-Json))
        } else {
            [IO.File]::WriteAllText($path, $fixtures[[IO.Path]::GetFileName($path)])
        }
    }
    $messages = Join-Path $ndjsonRoot 'test-results/reqnroll.ndjson'
    $good = Get-Content -LiteralPath $messages -Raw -Encoding UTF8
    [IO.File]::WriteAllText($messages, "{`"testRunStarted`":{}}`n")
    $output = & $checker -Stack $ndjsonStack -EvidenceRoot $ndjsonRoot *>&1
    if ($LASTEXITCODE -eq 0) {
        $output | Write-Host
        throw 'evidence contract accepted reqnroll.ndjson without meta'
    }
    $mutationCount += 1
    Write-Host '  OK    demoapp003 rejected reqnroll.ndjson without meta'
    [IO.File]::WriteAllText($messages, $good)

    $auditPath = Join-Path $ndjsonRoot 'audit/dependency-audit-summary.json'
    [IO.File]::WriteAllText($auditPath, '{broken-audit-json')
    $auditOut = & $checker -Stack $ndjsonStack -EvidenceRoot $ndjsonRoot *>&1
    if ($LASTEXITCODE -eq 0) {
        $auditOut | Write-Host
        throw 'evidence contract accepted unparseable audit summary JSON'
    }
    $mutationCount += 1
    Write-Host '  OK    demoapp003 rejected unparseable audit summary JSON'
} finally {
    if (Test-Path -LiteralPath $ndjsonRoot) {
        Remove-Item -LiteralPath $ndjsonRoot -Recurse -Force
    }
}

Write-Host "CI evidence negative controls: PASS ($mutationCount/$mutationCount mutations rejected)"
exit 0
