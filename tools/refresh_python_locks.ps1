param(
    [ValidateSet("all", "default", "trading", "ci-verification")]
    [string]$ProfileName = "all"
)

$ErrorActionPreference = "Stop"

$Uv = (Get-Command uv -ErrorAction Stop).Source
function Get-LockOptions([string]$Name) {
    $Cutoff = if ($Name -eq "default") { "2026-12-25T00:00:00Z" } else { "2026-07-16T00:00:00Z" }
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
    & $Uv -q pip compile @Sources @ExtraArgs @Common --output-file $Output
    if ($LASTEXITCODE -ne 0) {
        throw "uv lock generation failed for $Output"
    }
}

Invoke-LockCompile -Sources @("pyproject.toml") -Name "default"
Invoke-LockCompile -Sources @("pyproject.toml") -ExtraArgs @("--extra", "trading") -Name "trading"
Invoke-LockCompile -Sources @("requirements/ci-verification.in") -Name "ci-verification"

Write-Host "Refreshed $ProfileName. Run python tools/check_supply_chain.py"
