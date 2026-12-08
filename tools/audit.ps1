# Windows PowerShell CI gate: build, forbid proof shortcuts, and print the axioms behind every theorem.
$ErrorActionPreference = "Stop"
$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
Push-Location $RepoRoot

try {
    if ($env:USERPROFILE) {
        $elanBin = Join-Path $env:USERPROFILE ".elan\bin"
        if (Test-Path $elanBin) {
            $env:Path = "$elanBin;" + $env:Path
        }
    }

    Write-Output "== lake build"
    lake build
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    Write-Output "`n== forbidden tokens"
    $leanFiles = @("FoodLaw.lean", "Main.lean") + (Get-ChildItem "FoodLaw\*.lean" | ForEach-Object { "FoodLaw\$($_.Name)" })
    $bad = $false
    foreach ($f in $leanFiles) {
        $raw = Get-Content $f -Raw
        $noBlock = [regex]::Replace($raw, '/-.*?-/', '', [System.Text.RegularExpressions.RegexOptions]::Singleline)
        $noLine = [regex]::Replace($noBlock, '--.*$', '', [System.Text.RegularExpressions.RegexOptions]::Multiline)
        if ($noLine -match '\bsorry\b|native_decide|\baxiom\b|\badmit\b') {
            Write-Output "FAIL: forbidden token ($($Matches[0])) in $f"
            $bad = $true
        }
    }
    if ($bad) { exit 1 }
    Write-Output "none found"

    Write-Output "`n== core modules must not import Lean.*"
    $coreModules = @(
        "FoodLaw\Provenance.lean", "FoodLaw\Types.lean", "FoodLaw\Part113.lean",
        "FoodLaw\Part114.lean", "FoodLaw\Part117.lean", "FoodLaw\Classifier.lean",
        "FoodLaw\Theorems.lean", "FoodLaw\Cases.lean"
    )
    foreach ($m in $coreModules) {
        $hit = Select-String -Path $m -Pattern '^\s*import\s+Lean\b'
        if ($hit) {
            Write-Output "FAIL: core module $m imports Lean.*"
            exit 1
        }
    }
    Write-Output "ok"

    Write-Output "`n== #print axioms"
    $names = @()
    foreach ($m in Select-String -Path "FoodLaw\Theorems.lean" -Pattern '^theorem\s+([A-Za-z0-9_]+)') {
        $names += "FoodLaw." + $m.Matches[0].Groups[1].Value
    }
    foreach ($m in Select-String -Path "FoodLaw\Cases.lean" -Pattern '^theorem\s+([A-Za-z0-9_]+)') {
        $names += "FoodLaw.Cases." + $m.Matches[0].Groups[1].Value
    }

    $stdinSrc = (@("import FoodLaw") + ($names | ForEach-Object { "#print axioms $_" })) -join "`n"
    $out = $stdinSrc | lake env lean --stdin 2>&1
    $leanExit = $LASTEXITCODE
    $out | ForEach-Object { Write-Output $_ }
    if ($leanExit -ne 0) {
        Write-Output "FAIL: lake env lean exited $leanExit"
        exit $leanExit
    }

    foreach ($line in $out) {
        $s = [string]$line
        if ($s -match 'depends on axioms' -and $s -notmatch 'depends on axioms: \[(propext|Quot\.sound|Classical\.choice)(, (propext|Quot\.sound|Classical\.choice))*\]$') {
            Write-Output "FAIL: non-standard axiom: $s"
            exit 1
        }
        if ($s -match '(?i)\berror\b|sorryAx') {
            Write-Output "FAIL: error or sorryAx detected: $s"
            exit 1
        }
    }

    Write-Output "AUDIT PASS ($($names.Count) declarations checked)"
}
finally {
    Pop-Location
}
