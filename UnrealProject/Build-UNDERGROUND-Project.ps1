$ErrorActionPreference = "Stop"
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
Push-Location $repoRoot
try {
    Write-Host "Generating UNDERGROUND for Unreal Engine 5.9..."
    & (Join-Path $PSScriptRoot "Setup-UE59.ps1")
    if (!$?) { throw "Base Unreal project generation failed." }

    for ($module = 2; $module -le 26; $module++) {
        $scriptPath = Join-Path $PSScriptRoot ("Upgrade-UE59-Module{0}.ps1" -f $module)
        if (!(Test-Path $scriptPath)) {
            throw "Missing project module script: $scriptPath"
        }
        Write-Host ("Installing module {0}/26..." -f $module)
        & $scriptPath
        if (!$?) { throw ("Project module {0} failed." -f $module) }
    }

    Write-Host ""
    Write-Host "UNDERGROUND project source generated successfully."
    Write-Host ("Open: {0}" -f (Join-Path $PSScriptRoot "UNDERGROUND.uproject"))
    Write-Host "Next: import the included CC0 assets in the Unreal Editor, then build the C++ project."
}
finally {
    Pop-Location
}
