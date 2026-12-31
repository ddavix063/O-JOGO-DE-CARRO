param(
    [string]$UnrealRoot = $env:UE_5_9_ROOT,
    [string]$ArchiveDirectory = (Join-Path $PSScriptRoot "Builds/Windows")
)
$ErrorActionPreference="Stop"
if([string]::IsNullOrWhiteSpace($UnrealRoot)){
    $UnrealRoot="C:\Program Files\Epic Games\UE_5.9"
}
$runUat=Join-Path $UnrealRoot "Engine/Build/BatchFiles/RunUAT.bat"
$uproject=Join-Path $PSScriptRoot "UNDERGROUND.uproject"
if(!(Test-Path $uproject)){throw "UNDERGROUND.uproject not found at $uproject"}
if(!(Test-Path $runUat)){
    throw "Unreal Engine 5.9 RunUAT.bat not found. Set UE_5_9_ROOT to your UE 5.9 installation folder."
}
New-Item -ItemType Directory -Path $ArchiveDirectory -Force | Out-Null
Write-Host "Packaging UNDERGROUND for Windows x64..."
Write-Host "Engine: $UnrealRoot"
Write-Host "Output: $ArchiveDirectory"
& $runUat BuildCookRun "-project=$uproject" -noP4 -platform=Win64 -clientconfig=Shipping -build -cook -stage -pak -archive -package -prereqs -unattended -utf8output "-archivedirectory=$ArchiveDirectory"
if($LASTEXITCODE -ne 0){throw "Unreal BuildCookRun failed with exit code $LASTEXITCODE"}
$executables=Get-ChildItem -Path $ArchiveDirectory -Filter *.exe -Recurse -ErrorAction SilentlyContinue
if(!$executables){Write-Warning "BuildCookRun completed but no .exe was found under $ArchiveDirectory"}
else{Write-Host "Playable executable(s):"; $executables | ForEach-Object { Write-Host $_.FullName }}
