param(
    [ValidateSet("all", "default", "trading", "ci-verification")]
    [string]$ProfileName = "all",
    [string]$NautilusWheelhouse
)

$ErrorActionPreference = "Stop"

$Uv = (Get-Command uv -ErrorAction Stop).Source
function Get-VerifiedNautilusDirectory {
    param([string]$Path)
    $Directory = Get-Item -LiteralPath $Path -Force -ErrorAction Stop
    if (-not $Directory.PSIsContainer -or ($Directory.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw "Supply a dedicated directory of local Nautilus wheels"
    }
    $Expected = @{}
    foreach ($Line in Get-Content -LiteralPath "requirements/nautilus-wheels.sha256") {
        if ($Line -cnotmatch '^([0-9a-f]{64})  (nautilus_trader-1\.202\.0-[a-z0-9_-]+\.whl)$') {
            throw "Invalid Nautilus manifest entry"
        }
        if ($Expected.ContainsKey($Matches[2])) { throw "Repeated Nautilus package" }
        $Expected[$Matches[2]] = $Matches[1]
    }
    $Files = @(Get-ChildItem -LiteralPath $Directory.FullName -Force)
    if ($Expected.Count -ne 12 -or $Files.Count -ne $Expected.Count) {
        throw "The wheelhouse must contain exactly the 12 reviewed wheels"
    }
    foreach ($File in $Files) {
        if ($File.PSIsContainer -or ($File.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
            -not $Expected.ContainsKey($File.Name)) { throw "Unexpected wheelhouse item" }
        if ((Get-FileHash -Algorithm SHA256 -LiteralPath $File.FullName).Hash -ne $Expected[$File.Name]) {
            throw "Nautilus checksum mismatch for $($File.Name)"
        }
    }
    return $Directory.FullName
}

function Get-LockOptions([string]$Name) {
    $Cutoff = if ($Name -in @("default", "trading")) { "2026-12-25T00:00:00Z" } else { "2026-07-16T00:00:00Z" }
    return @(
        "--universal",
        "--python-version", "3.10",
        "--only-binary", ":all:",
        "--generate-hashes",
        "--exclude-newer", $Cutoff,
        "--no-sources",
        "--no-python-downloads",
        "--no-cache",
        "--no-progress"
    )
}

function Invoke-LockCompile {
    param(
        [Parameter(Mandatory = $true)][string[]]$Sources,
        [Parameter(Mandatory = $true)][string]$Name,
        [string[]]$ExtraArgs = @()
    )
    if ($ProfileName -ne "all" -and $ProfileName -ne $Name) { return }
    $Output = "requirements/$Name.lock.txt"
    $Common = Get-LockOptions $Name
    if ($Name -eq "trading" -and $NautilusWheelhouse) {
        $ExtraArgs += @("--find-links", (Get-VerifiedNautilusDirectory -Path $NautilusWheelhouse))
    }
    & $Uv -q pip compile @Sources @ExtraArgs @Common --output-file $Output
    if ($LASTEXITCODE -ne 0) {
        throw "uv lock generation failed for $Output"
    }
}

Invoke-LockCompile -Sources @("pyproject.toml") -Name "default"
Invoke-LockCompile -Sources @("pyproject.toml") -ExtraArgs @("--extra", "trading") -Name "trading"
Invoke-LockCompile -Sources @("requirements/ci-verification.in") -Name "ci-verification"

Write-Host "Refreshed $ProfileName. Run python tools/check_supply_chain.py"
