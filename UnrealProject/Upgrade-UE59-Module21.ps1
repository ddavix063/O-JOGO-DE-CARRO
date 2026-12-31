# UNDERGROUND UE 5.9 - Module 21: workshop-gated service and tuning
$ErrorActionPreference="Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$nl=[Environment]::NewLine
$headerPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundVehiclePawn.h"
$header=[System.IO.File]::ReadAllText($headerPath)
if($header -notmatch "IsNearWorkshop"){
    $header=$header.Replace("void ApplyDrivingForces(float DeltaSeconds);","bool IsNearWorkshop() const;"+$nl+"    void ApplyDrivingForces(float DeltaSeconds);")
    [System.IO.File]::WriteAllText($headerPath,$header,$utf8)
}
$cppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"
$cpp=[System.IO.File]::ReadAllText($cppPath)
$cpp=$cpp.Replace('if (Customization) Customization->PurchaseEngineUpgrade(2500);','if (Customization && IsNearWorkshop()) Customization->PurchaseEngineUpgrade(2500);')
$cpp=$cpp.Replace('if (Customization) Customization->PurchaseTireUpgrade(2000);','if (Customization && IsNearWorkshop()) Customization->PurchaseTireUpgrade(2000);')
$cpp=$cpp.Replace('if(Career && Career->TrySpendCredits(8000)) Engine->CycleEnginePreset();','if(IsNearWorkshop() && Career && Career->TrySpendCredits(8000)) Engine->CycleEnginePreset();')
$cpp=$cpp.Replace('void AUndergroundVehiclePawn::RepairVehicle() { if (DamageSystem) DamageSystem->Repair(1000); }','void AUndergroundVehiclePawn::RepairVehicle() { if (DamageSystem && IsNearWorkshop()) DamageSystem->Repair(1000); }')
if($cpp -notmatch 'bool AUndergroundVehiclePawn::IsNearWorkshop'){
    $cpp += $nl+'bool AUndergroundVehiclePawn::IsNearWorkshop() const'+$nl+'{'+$nl+'    const FVector Location=GetActorLocation();
    return FVector::Dist2D(Location,FVector(4800.0f,0.0f,0.0f))<=850.0f || FVector::Dist2D(Location,FVector(15000.0f,-2500.0f,0.0f))<=1000.0f;'+$nl+'}'+$nl
}
[System.IO.File]::WriteAllText($cppPath,$cpp,$utf8)
$hudPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"
$hud=[System.IO.File]::ReadAllText($hudPath)
$hud=$hud.Replace('ENGINE UPGRADE %d/5  [1]   TIRES %d/5  [2]   PAINT [C]   POLICE HEAT [P]','ENGINE UPGRADE %d/5  [1]   TIRES %d/5  [2]   AT WORKSHOP   PAINT [C]   POLICE [P]')
$hud=$hud.Replace('REPAIR [H] $1,000','REPAIR [H] AT WORKSHOP  $1,000')
$hud=$hud.Replace('SWAP [3] $8,000','SWAP [3] AT WORKSHOP  $8,000')
[System.IO.File]::WriteAllText($hudPath,$hud,$utf8)
Write-Host "UNDERGROUND Module 21 installed: repairs, performance upgrades and engine swaps require the city workshop or circuit pit garage."
