# UNDERGROUND UE 5.9 - Module 19: fuel economy and gas station refueling
$ErrorActionPreference="Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$nl=[Environment]::NewLine
$headerPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundVehiclePawn.h"
$header=[System.IO.File]::ReadAllText($headerPath)
if($header -notmatch "GetFuelAmount"){
    $header=$header.Replace("void SwapEnginePreset();","void SwapEnginePreset();"+$nl+"    void RefuelAtStation();"+$nl+"    float GetFuelAmount() const { return FuelAmount; }")
    $header=$header.Replace("void ApplyDrivingForces(float DeltaSeconds);","void ApplyDrivingForces(float DeltaSeconds);"+$nl+"    void UpdateFuel(float DeltaSeconds);")
    $header=$header.Replace("float NitroAmount = 100.0f;","float NitroAmount = 100.0f;"+$nl+"    UPROPERTY(EditAnywhere, Category=""Vehicle|Fuel"") float FuelAmount=100.0f;")
    [System.IO.File]::WriteAllText($headerPath,$header,$utf8)
}
$cppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"
$cpp=[System.IO.File]::ReadAllText($cppPath)
if($cpp -notmatch 'ActionName="RefuelCar"'){
    $cpp=$cpp.Replace('Input->BindAction(TEXT("EngineSwap"), IE_Pressed, this, &AUndergroundVehiclePawn::SwapEnginePreset);','Input->BindAction(TEXT("EngineSwap"), IE_Pressed, this, &AUndergroundVehiclePawn::SwapEnginePreset);'+$nl+'    Input->BindAction(TEXT("RefuelCar"), IE_Pressed, this, &AUndergroundVehiclePawn::RefuelAtStation);')
}
$cpp=$cpp.Replace('    ApplyDrivingForces(DeltaSeconds);','    UpdateFuel(DeltaSeconds);'+$nl+'    ApplyDrivingForces(DeltaSeconds);')
$cpp=$cpp.Replace('    Chassis->AddForce(Forward * DriveForce * Limiter * NitroMultiplier * DamageMultiplier);','    const float FuelMultiplier=FuelAmount>0.0f?1.0f:0.08f;'+$nl+'    Chassis->AddForce(Forward * DriveForce * Limiter * NitroMultiplier * DamageMultiplier * FuelMultiplier);')
if($cpp -notmatch 'AUndergroundVehiclePawn::UpdateFuel'){
    $methods=@'
void AUndergroundVehiclePawn::UpdateFuel(float DeltaSeconds)
{
    if(FuelAmount<=0.0f) { FuelAmount=0.0f; return; }
    const float Speed=GetSpeedKmh();
    const float Load=FMath::Abs(ThrottleInput);
    const float ConsumptionPerSecond=0.008f+Load*(0.03f+Speed*0.0008f);
    FuelAmount=FMath::Max(0.0f,FuelAmount-ConsumptionPerSecond*DeltaSeconds);
}
void AUndergroundVehiclePawn::RefuelAtStation()
{
    if(!GetWorld() || !GetWorld()->GetGameInstance()) return;
    const float Distance=FVector::Dist2D(GetActorLocation(),FVector(-4800.0f,0.0f,0.0f));
    if(Distance>750.0f || FuelAmount>=99.9f) return;
    UUndergroundCareerSubsystem* Career=GetWorld()->GetGameInstance()->GetSubsystem<UUndergroundCareerSubsystem>();
    const int32 Cost=FMath::CeilToInt((100.0f-FuelAmount)*8.0f);
    if(Career && Career->TrySpendCredits(Cost)) FuelAmount=100.0f;
}
'@
    $cpp += $nl+$methods+$nl
}
[System.IO.File]::WriteAllText($cppPath,$cpp,$utf8)
$inputPath=Join-Path $root "Config/DefaultInput.ini"
$input=[System.IO.File]::ReadAllText($inputPath)
if($input -notmatch 'ActionName="RefuelCar"'){$input+=$nl+'+ActionMappings=(ActionName="RefuelCar",Key=F)'}
[System.IO.File]::WriteAllText($inputPath,$input,$utf8)
$hudPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"
$hud=[System.IO.File]::ReadAllText($hudPath)
if($hud -notmatch "FUEL  %03.0f"){
    $needle='Canvas->DrawText(Font,FString::Printf(TEXT("ENGINE  %s  |  SWAP [3] $8,000"),*Car->GetEnginePresetName()),42.0f,440.0f,0.32f,0.32f);'
    $line='Canvas->DrawText(Font,FString::Printf(TEXT("FUEL  %03.0f%%  |  REFUEL [F] AT GAS STATION"),Car->GetFuelAmount()),42.0f,470.0f,0.32f,0.32f);'
    if($hud.Contains($needle)){$hud=$hud.Replace($needle,$needle+$nl+'            Canvas->SetDrawColor(FColor(245,195,85));'+$nl+'            '+$line)}
    else {
        $close=$hud.LastIndexOf("}")
        if($close -lt 0){throw "Could not locate HUD DrawHUD closing brace"}
        $fallback=$nl+'    Canvas->SetDrawColor(FColor(245,195,85));'+$nl+'    '+$line+$nl
        $hud=$hud.Insert($close,$fallback)
    }
    [System.IO.File]::WriteAllText($hudPath,$hud,$utf8)
}
Write-Host "UNDERGROUND Module 19 installed: fuel consumption, low-fuel limp mode and paid gas station refueling."
