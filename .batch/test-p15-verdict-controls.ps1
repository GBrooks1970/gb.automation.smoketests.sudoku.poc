# test-p15-verdict-controls.ps1
#
# Runs isolated process-exit-code negative controls (empty, missing, malformed, and
# below-threshold inputs) across the P-15 verdict scripts covered by BACKLOG-103,
# BACKLOG-104, BACKLOG-105, and BACKLOG-106:
#   - .batch/check-memory-key-parity.ps1       (BACKLOG-103)
#   - .batch/generate-feature-parity-report.ps1 (BACKLOG-104)
#   - demo-apps/demoapp003-csharp-specflow/tooling/coverage/Write-CoverageSummary.ps1 (BACKLOG-105)
#   - demo-apps/demoapp003-csharp-specflow/tooling/coverage/CheckCoverage.cs          (BACKLOG-105/108)
#   - .batch/check-step-text-parity.ps1        (BACKLOG-106)
#   - .batch/check-puzzles-parity.ps1          (BACKLOG-106)
#   - demo-apps/demoapp001-typescript-cypress/scripts/check-pages.cjs                 (BACKLOG-106)
#
# Never mutates tracked repository files. Exits 0 if all controls pass; 1 otherwise.

param(
    [switch]$RequireNode,
    [switch]$RequireDotnet
)

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path -LiteralPath "$PSScriptRoot\..").Path
$tempRoot = Join-Path ([IO.Path]::GetTempPath()) "sudoku-p15-controls-$([guid]::NewGuid())"
New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null
$script:PassedControls = 0

function Invoke-PwshScript {
    param(
        [string]$ScriptPath,
        [string[]]$Arguments
    )
    $pwshExe = (Get-Process -Id $PID).Path
    $output = & $pwshExe -NoLogo -NoProfile -File $ScriptPath @Arguments 2>&1
    return [pscustomobject]@{
        ExitCode = $LASTEXITCODE
        Output   = ($output | Out-String)
    }
}

function Assert-ExitCode {
    param(
        [string]$Name,
        [int]$Actual,
        [int]$Expected,
        [string]$Output
    )
    if ($Actual -ne $Expected) {
        Write-Host $Output
        throw "P-15 control '$Name' expected exit $Expected, received $Actual"
    }
    $script:PassedControls += 1
    Write-Host "  OK    $Name (exit $Actual)"
}

function Assert-NonZeroExit {
    param(
        [string]$Name,
        [int]$Actual,
        [string]$Output
    )
    if ($Actual -eq 0) {
        Write-Host $Output
        throw "P-15 control '$Name' expected non-zero exit code, received 0"
    }
    $script:PassedControls += 1
    Write-Host "  OK    $Name (exit $Actual)"
}

try {
    Write-Host ""
    Write-Host "=== P-15 Verdict-Script Bad-Input Controls (BACKLOG-103..106) ==="

    # -------------------------------------------------------------------------
    # 1. BACKLOG-103: check-memory-key-parity.ps1
    # -------------------------------------------------------------------------
    $memScript = Join-Path $repoRoot '.batch/check-memory-key-parity.ps1'
    $memRelPaths = @(
        'demo-apps/demoapp001-typescript-cypress/tests/screenplay/support/memory-keys.ts',
        'demo-apps/demoapp002-python-pytest/tests/screenplay/support/memory_keys.py',
        'demo-apps/demoapp003-csharp-specflow/tests/screenplay/support/MemoryKeys.cs'
    )

    $memDir = Join-Path $tempRoot 'mem-keys'
    foreach ($rel in $memRelPaths) {
        $dst = Join-Path $memDir $rel
        New-Item -ItemType Directory -Path (Split-Path -Parent $dst) -Force | Out-Null
        Copy-Item -LiteralPath (Join-Path $repoRoot $rel) -Destination $dst
    }
    $res = Invoke-PwshScript $memScript @('-RepositoryRoot', $memDir)
    Assert-ExitCode 'BACKLOG-103 memory-key baseline' $res.ExitCode 0 $res.Output

    # Three empty (0-byte) memory-key files -> must fail closed (exit 1)
    $memEmptyDir = Join-Path $tempRoot 'mem-keys-empty'
    foreach ($rel in $memRelPaths) {
        $dst = Join-Path $memEmptyDir $rel
        New-Item -ItemType Directory -Path (Split-Path -Parent $dst) -Force | Out-Null
        [IO.File]::WriteAllBytes($dst, [byte[]]@())
    }
    $res = Invoke-PwshScript $memScript @('-RepositoryRoot', $memEmptyDir)
    Assert-ExitCode 'BACKLOG-103 memory-key three empty files' $res.ExitCode 1 $res.Output

    # Missing file -> must fail closed (exit 1)
    Remove-Item -LiteralPath (Join-Path $memDir $memRelPaths[1]) -Force
    $res = Invoke-PwshScript $memScript @('-RepositoryRoot', $memDir)
    Assert-ExitCode 'BACKLOG-103 memory-key missing file' $res.ExitCode 1 $res.Output

    # -------------------------------------------------------------------------
    # 2. BACKLOG-104: generate-feature-parity-report.ps1
    # -------------------------------------------------------------------------
    $featScript = Join-Path $repoRoot '.batch/generate-feature-parity-report.ps1'
    $featRelPaths = @(
        'features-shared/util-tests/sudoku-solver/BasicSudokuSolverLogic.feature',
        'demo-apps/demoapp001-typescript-cypress/tests/features/BasicSudokuSolverLogic.feature',
        'demo-apps/demoapp002-python-pytest/tests/features/BasicSudokuSolverLogic.feature',
        'demo-apps/demoapp003-csharp-specflow/tests/features/BasicSudokuSolverLogic.feature'
    )

    $featDir = Join-Path $tempRoot 'feature-parity'
    $featOut = Join-Path $tempRoot 'feature-parity-out'
    foreach ($rel in $featRelPaths) {
        $dst = Join-Path $featDir $rel
        New-Item -ItemType Directory -Path (Split-Path -Parent $dst) -Force | Out-Null
        Copy-Item -LiteralPath (Join-Path $repoRoot $rel) -Destination $dst
    }
    $res = Invoke-PwshScript $featScript @('-RepositoryRoot', $featDir, '-OutputDirectory', $featOut)
    Assert-ExitCode 'BACKLOG-104 feature-parity baseline' $res.ExitCode 0 $res.Output

    # Empty canonical feature file (0 bytes across all copies) -> exit 1
    foreach ($rel in $featRelPaths) {
        [IO.File]::WriteAllBytes((Join-Path $featDir $rel), [byte[]]@())
    }
    $res = Invoke-PwshScript $featScript @('-RepositoryRoot', $featDir, '-OutputDirectory', $featOut)
    Assert-ExitCode 'BACKLOG-104 feature-parity empty canonical feature file' $res.ExitCode 1 $res.Output

    # Empty canonical folder (0 .feature files) -> exit 1
    Remove-Item -LiteralPath (Join-Path $featDir $featRelPaths[0]) -Force
    $res = Invoke-PwshScript $featScript @('-RepositoryRoot', $featDir, '-OutputDirectory', $featOut)
    Assert-ExitCode 'BACKLOG-104 feature-parity empty canonical folder' $res.ExitCode 1 $res.Output

    # Missing canonical folder -> exit 1
    Remove-Item -LiteralPath (Join-Path $featDir 'features-shared') -Recurse -Force
    $res = Invoke-PwshScript $featScript @('-RepositoryRoot', $featDir, '-OutputDirectory', $featOut)
    Assert-ExitCode 'BACKLOG-104 feature-parity missing canonical folder' $res.ExitCode 1 $res.Output

    # -------------------------------------------------------------------------
    # 3. BACKLOG-105: DEMOAPP003 Write-CoverageSummary.ps1 (+ CheckCoverage.cs)
    # -------------------------------------------------------------------------
    $covPs1 = Join-Path $repoRoot 'demo-apps/demoapp003-csharp-specflow/tooling/coverage/Write-CoverageSummary.ps1'
    $covOkDir = Join-Path $tempRoot 'cov-ok'
    $covEmptyDir = Join-Path $tempRoot 'cov-empty-dir'
    $covZeroByteDir = Join-Path $tempRoot 'cov-zero-byte'
    $covMalformedDir = Join-Path $tempRoot 'cov-malformed'
    $covLowLineDir = Join-Path $tempRoot 'cov-low-line'
    $covLowBranchDir = Join-Path $tempRoot 'cov-low-branch'
    foreach ($d in @($covOkDir, $covEmptyDir, $covZeroByteDir, $covMalformedDir, $covLowLineDir, $covLowBranchDir)) {
        New-Item -ItemType Directory -Path $d -Force | Out-Null
    }
    '<?xml version="1.0"?><coverage lines-covered="85" lines-valid="100" branches-covered="85" branches-valid="100"></coverage>' | Set-Content (Join-Path $covOkDir 'coverage.cobertura.xml') -Encoding UTF8
    [IO.File]::WriteAllBytes((Join-Path $covZeroByteDir 'coverage.cobertura.xml'), [byte[]]@())
    '<broken-xml' | Set-Content (Join-Path $covMalformedDir 'coverage.cobertura.xml') -Encoding UTF8
    '<?xml version="1.0"?><coverage lines-covered="75" lines-valid="100" branches-covered="85" branches-valid="100"></coverage>' | Set-Content (Join-Path $covLowLineDir 'coverage.cobertura.xml') -Encoding UTF8
    '<?xml version="1.0"?><coverage lines-covered="85" lines-valid="100" branches-covered="75" branches-valid="100"></coverage>' | Set-Content (Join-Path $covLowBranchDir 'coverage.cobertura.xml') -Encoding UTF8

    $res = Invoke-PwshScript $covPs1 @('-CoverageDirectory', $covOkDir, '-MinimumLinePercent', '80', '-MinimumBranchPercent', '80')
    Assert-ExitCode 'BACKLOG-105 Write-CoverageSummary baseline 85/85' $res.ExitCode 0 $res.Output

    $res = Invoke-PwshScript $covPs1 @('-CoverageDirectory', (Join-Path $tempRoot 'cov-missing-dir'), '-MinimumLinePercent', '80', '-MinimumBranchPercent', '80')
    Assert-NonZeroExit 'BACKLOG-105 Write-CoverageSummary missing directory' $res.ExitCode $res.Output

    $res = Invoke-PwshScript $covPs1 @('-CoverageDirectory', $covEmptyDir, '-MinimumLinePercent', '80', '-MinimumBranchPercent', '80')
    Assert-NonZeroExit 'BACKLOG-105 Write-CoverageSummary missing Cobertura XML' $res.ExitCode $res.Output

    $res = Invoke-PwshScript $covPs1 @('-CoverageDirectory', $covZeroByteDir, '-MinimumLinePercent', '80', '-MinimumBranchPercent', '80')
    Assert-NonZeroExit 'BACKLOG-105 Write-CoverageSummary empty 0-byte XML' $res.ExitCode $res.Output

    $res = Invoke-PwshScript $covPs1 @('-CoverageDirectory', $covMalformedDir, '-MinimumLinePercent', '80', '-MinimumBranchPercent', '80')
    Assert-NonZeroExit 'BACKLOG-105 Write-CoverageSummary malformed XML' $res.ExitCode $res.Output

    $res = Invoke-PwshScript $covPs1 @('-CoverageDirectory', $covLowLineDir, '-MinimumLinePercent', '80', '-MinimumBranchPercent', '80')
    Assert-NonZeroExit 'BACKLOG-105 Write-CoverageSummary below line floor (75% < 80%)' $res.ExitCode $res.Output

    $res = Invoke-PwshScript $covPs1 @('-CoverageDirectory', $covLowBranchDir, '-MinimumLinePercent', '80', '-MinimumBranchPercent', '80')
    Assert-NonZeroExit 'BACKLOG-105 Write-CoverageSummary below branch floor (75% < 80%)' $res.ExitCode $res.Output

    # CheckCoverage.cs (file-based .NET 10 verifier)
    $dotnetCmd = Get-Command dotnet -ErrorAction SilentlyContinue
    if ($null -eq $dotnetCmd) {
        if ($RequireDotnet) {
            throw 'dotnet CLI is required when -RequireDotnet is specified'
        }
        Write-Host '  SKIP  CheckCoverage.cs controls (dotnet not present in this shell environment)'
    } else {
        $checkCovCs = Join-Path $repoRoot 'demo-apps/demoapp003-csharp-specflow/tooling/coverage/CheckCoverage.cs'
        foreach ($case in @(
            @{ Name = 'BACKLOG-105 CheckCoverage.cs baseline 85/85'; Dir = $covOkDir; ExpectZero = $true }
            @{ Name = 'BACKLOG-105 CheckCoverage.cs missing directory'; Dir = (Join-Path $tempRoot 'cov-missing-dir'); ExpectZero = $false }
            @{ Name = 'BACKLOG-105 CheckCoverage.cs missing XML'; Dir = $covEmptyDir; ExpectZero = $false }
            @{ Name = 'BACKLOG-105 CheckCoverage.cs empty 0-byte XML'; Dir = $covZeroByteDir; ExpectZero = $false }
            @{ Name = 'BACKLOG-105 CheckCoverage.cs malformed XML'; Dir = $covMalformedDir; ExpectZero = $false }
            @{ Name = 'BACKLOG-105 CheckCoverage.cs below floor (75% < 80%)'; Dir = $covLowLineDir; ExpectZero = $false }
        )) {
            $out = (& dotnet run $checkCovCs -- $case.Dir 80 80 2>&1) | Out-String
            if ($case.ExpectZero) {
                Assert-ExitCode $case.Name $LASTEXITCODE 0 $out
            } else {
                Assert-NonZeroExit $case.Name $LASTEXITCODE $out
            }
        }
    }

    # -------------------------------------------------------------------------
    # 4. BACKLOG-106: check-step-text-parity.ps1
    # -------------------------------------------------------------------------
    $stepScript = Join-Path $repoRoot '.batch/check-step-text-parity.ps1'
    $stepDir = Join-Path $tempRoot 'step-parity'
    foreach ($rel in $featRelPaths) {
        $dst = Join-Path $stepDir $rel
        New-Item -ItemType Directory -Path (Split-Path -Parent $dst) -Force | Out-Null
        Copy-Item -LiteralPath (Join-Path $repoRoot $rel) -Destination $dst
    }
    $res = Invoke-PwshScript $stepScript @('-RepositoryRoot', $stepDir)
    Assert-ExitCode 'BACKLOG-106 step-text-parity baseline' $res.ExitCode 0 $res.Output

    # Empty stack feature file -> exit 1
    [IO.File]::WriteAllBytes((Join-Path $stepDir $featRelPaths[1]), [byte[]]@())
    $res = Invoke-PwshScript $stepScript @('-RepositoryRoot', $stepDir)
    Assert-ExitCode 'BACKLOG-106 step-text-parity empty stack feature' $res.ExitCode 1 $res.Output

    # Missing stack feature file -> exit 1
    Remove-Item -LiteralPath (Join-Path $stepDir $featRelPaths[1]) -Force
    $res = Invoke-PwshScript $stepScript @('-RepositoryRoot', $stepDir)
    Assert-ExitCode 'BACKLOG-106 step-text-parity missing stack feature' $res.ExitCode 1 $res.Output

    # Empty canonical feature file (all copies 0 bytes) -> exit 1
    foreach ($rel in $featRelPaths) {
        [IO.File]::WriteAllBytes((Join-Path $stepDir $rel), [byte[]]@())
    }
    $res = Invoke-PwshScript $stepScript @('-RepositoryRoot', $stepDir)
    Assert-ExitCode 'BACKLOG-106 step-text-parity empty canonical feature' $res.ExitCode 1 $res.Output

    # Empty canonical folder -> exit 1
    Remove-Item -LiteralPath (Join-Path $stepDir $featRelPaths[0]) -Force
    $res = Invoke-PwshScript $stepScript @('-RepositoryRoot', $stepDir)
    Assert-ExitCode 'BACKLOG-106 step-text-parity empty canonical folder' $res.ExitCode 1 $res.Output

    # Missing canonical folder -> exit 1
    Remove-Item -LiteralPath (Join-Path $stepDir 'features-shared') -Recurse -Force
    $res = Invoke-PwshScript $stepScript @('-RepositoryRoot', $stepDir)
    Assert-ExitCode 'BACKLOG-106 step-text-parity missing canonical folder' $res.ExitCode 1 $res.Output

    # -------------------------------------------------------------------------
    # 5. BACKLOG-106: check-puzzles-parity.ps1 (script exit-code level)
    # -------------------------------------------------------------------------
    $puzzlesScript = Join-Path $repoRoot '.batch/check-puzzles-parity.ps1'
    $puzzleRelPaths = @(
        'demo-apps/demoapp001-typescript-cypress/puzzles.json',
        'demo-apps/demoapp002-python-pytest/puzzles.json',
        'demo-apps/demoapp003-csharp-specflow/puzzles.json'
    )
    $puzzlesDir = Join-Path $tempRoot 'puzzles-parity'
    foreach ($rel in $puzzleRelPaths) {
        $dst = Join-Path $puzzlesDir $rel
        New-Item -ItemType Directory -Path (Split-Path -Parent $dst) -Force | Out-Null
        Copy-Item -LiteralPath (Join-Path $repoRoot $rel) -Destination $dst
    }
    $res = Invoke-PwshScript $puzzlesScript @('-SkipNegativeControls', '-RepositoryRoot', $puzzlesDir)
    Assert-ExitCode 'BACKLOG-106 puzzles-parity baseline (script exit code)' $res.ExitCode 0 $res.Output

    # Single empty file -> exit 1
    $savedPuzzle = [IO.File]::ReadAllBytes((Join-Path $puzzlesDir $puzzleRelPaths[0]))
    [IO.File]::WriteAllBytes((Join-Path $puzzlesDir $puzzleRelPaths[0]), [byte[]]@())
    $res = Invoke-PwshScript $puzzlesScript @('-SkipNegativeControls', '-RepositoryRoot', $puzzlesDir)
    Assert-ExitCode 'BACKLOG-106 puzzles-parity single empty file' $res.ExitCode 1 $res.Output

    # All 3 empty (0-byte) files -> identical hash, must STILL fail closed (exit 1)
    foreach ($rel in $puzzleRelPaths) {
        [IO.File]::WriteAllBytes((Join-Path $puzzlesDir $rel), [byte[]]@())
    }
    $res = Invoke-PwshScript $puzzlesScript @('-SkipNegativeControls', '-RepositoryRoot', $puzzlesDir)
    Assert-ExitCode 'BACKLOG-106 puzzles-parity three empty 0-byte files' $res.ExitCode 1 $res.Output

    # Missing file -> exit 1
    foreach ($rel in $puzzleRelPaths) {
        [IO.File]::WriteAllBytes((Join-Path $puzzlesDir $rel), $savedPuzzle)
    }
    Remove-Item -LiteralPath (Join-Path $puzzlesDir $puzzleRelPaths[2]) -Force
    $res = Invoke-PwshScript $puzzlesScript @('-SkipNegativeControls', '-RepositoryRoot', $puzzlesDir)
    Assert-ExitCode 'BACKLOG-106 puzzles-parity missing file' $res.ExitCode 1 $res.Output

    # -------------------------------------------------------------------------
    # 6. BACKLOG-106: DEMOAPP001 scripts/check-pages.cjs (script exit-code level)
    # -------------------------------------------------------------------------
    $nodeCmd = Get-Command node -ErrorAction SilentlyContinue
    $distIndex = Join-Path $repoRoot 'demo-apps/demoapp001-typescript-cypress/dist/PuzzleLoader.js'
    if ($null -eq $nodeCmd -or -not (Test-Path -LiteralPath $distIndex -PathType Leaf)) {
        if ($RequireNode) {
            throw "node CLI and built demoapp001/dist are required when -RequireNode is specified (node=$($null -ne $nodeCmd), dist=$(Test-Path -LiteralPath $distIndex))"
        }
        Write-Host '  SKIP  check-pages.cjs controls (node or demoapp001/dist not present in this shell environment)'
    } else {
        $checkPagesCjs = Join-Path $repoRoot 'demo-apps/demoapp001-typescript-cypress/scripts/check-pages.cjs'
        $pagesAppDir = Join-Path $tempRoot 'pages-app'
        $srcApp = Join-Path $repoRoot 'demo-apps/demoapp001-typescript-cypress'
        foreach ($rel in @('puzzles.json', 'pages/index.html', 'pages/js/app.js')) {
            $dst = Join-Path $pagesAppDir $rel
            New-Item -ItemType Directory -Path (Split-Path -Parent $dst) -Force | Out-Null
            Copy-Item -LiteralPath (Join-Path $srcApp $rel) -Destination $dst
        }

        $out = (& node $checkPagesCjs --app-dir $pagesAppDir 2>&1) | Out-String
        Assert-ExitCode 'BACKLOG-106 check-pages.cjs baseline' $LASTEXITCODE 0 $out

        foreach ($rel in @('pages/index.html', 'pages/js/app.js', 'puzzles.json')) {
            $target = Join-Path $pagesAppDir $rel
            $saved = [IO.File]::ReadAllBytes($target)

            # Empty (0-byte)
            [IO.File]::WriteAllBytes($target, [byte[]]@())
            $out = (& node $checkPagesCjs --app-dir $pagesAppDir 2>&1) | Out-String
            Assert-ExitCode "BACKLOG-106 check-pages.cjs empty $rel" $LASTEXITCODE 1 $out

            # Missing
            Remove-Item -LiteralPath $target -Force
            $out = (& node $checkPagesCjs --app-dir $pagesAppDir 2>&1) | Out-String
            Assert-ExitCode "BACKLOG-106 check-pages.cjs missing $rel" $LASTEXITCODE 1 $out

            [IO.File]::WriteAllBytes($target, $saved)
        }
    }

    Write-Host ""
    Write-Host "P-15 verdict-script bad-input controls: PASS ($($script:PassedControls) controls verified)"
    exit 0
} finally {
    if (Test-Path -LiteralPath $tempRoot) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}
