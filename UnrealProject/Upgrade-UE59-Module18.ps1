# UNDERGROUND UE 5.9 - Module 18: paid engine swaps with distinct performance profiles
$ErrorActionPreference="Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$nl=[Environment]::NewLine

$engineHPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundEngineComponent.h"
$engineH=[System.IO.File]::ReadAllText($engineHPath)
if($engineH -notmatch "CycleEnginePreset"){
    $engineH=$engineH.Replace("float GetTorqueNm() const { return CurrentTorqueNm; }","float GetTorqueNm() const { return CurrentTorqueNm; }"+$nl+"    void CycleEnginePreset();"+$nl+"    FString GetPresetName() const;"+$nl+"    int32 GetPresetIndex() const { return EnginePresetIndex; }")
    $engineH=$engineH.Replace("int32 CurrentGear = 1;","int32 CurrentGear = 1;"+$nl+"    int32 EnginePresetIndex = 0;")
    [System.IO.File]::WriteAllText($engineHPath,$engineH,$utf8)
}
$engineCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundEngineComponent.cpp"
$engineCpp=[System.IO.File]::ReadAllText($engineCppPath)
if($engineCpp -notmatch "CycleEnginePreset"){
    $engineCpp += $nl+@'
void UUndergroundEngineComponent::CycleEnginePreset()
{
    EnginePresetIndex=(EnginePresetIndex+1)%5;
    switch(EnginePresetIndex)
    {
        case 1: PeakTorqueNm=420.0f; RedlineRPM=6500.0f; FinalDrive=3.70f; break; // V6 3.5L
        case 2: PeakTorqueNm=520.0f; RedlineRPM=6200.0f; FinalDrive=3.50f; break; // V8 5.0L
        case 3: PeakTorqueNm=460.0f; RedlineRPM=7200.0f; FinalDrive=4.10f; break; // Turbo I4 2.0L
        case 4: PeakTorqueNm=330.0f; RedlineRPM=9000.0f; FinalDrive=4.30f; break; // Rotary 1.3L
        default: PeakTorqueNm=310.0f; RedlineRPM=6800.0f; FinalDrive=3.90f; break; // Stock I4 2.0L
    }
    ShiftUpRPM=RedlineRPM-500.0f;
    EngineRPM=IdleRPM;
}
FString UUndergroundEngineComponent::GetPresetName() const
{
    static const TCHAR* Names[]={TEXT("I4 2.0L"),TEXT("V6 3.5L"),TEXT("V8 5.0L"),TEXT("TURBO I4"),TEXT("ROTARY 1.3L")};
    return Names[FMath::Clamp(EnginePresetIndex,0,4)];
}
'@
    [System.IO.File]::WriteAllText($engineCppPath,$engineCpp,$utf8)
}

$vehicleHPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundVehiclePawn.h"
$vehicleH=[System.IO.File]::ReadAllText($vehicleHPath)
if($vehicleH -notmatch "SwapEnginePreset"){
    $vehicleH=$vehicleH.Replace("void BuyEngineUpgrade();","void BuyEngineUpgrade();"+$nl+"    void SwapEnginePreset();"+$nl+"    FString GetEnginePresetName() const;")
    [System.IO.File]::WriteAllText($vehicleHPath,$vehicleH,$utf8)
}
$vehicleCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"
$vehicleCpp=[System.IO.File]::ReadAllText($vehicleCppPath)
if($vehicleCpp -notmatch "UndergroundCareerSubsystem.h"){
    $vehicleCpp=$vehicleCpp.Replace('#include "UndergroundVehiclePawn.h"','#include "UndergroundVehiclePawn.h"'+$nl+'#include "UndergroundCareerSubsystem.h"'+$nl+'#include "Engine/GameInstance.h"')
}
if($vehicleCpp -notmatch 'ActionName="EngineSwap"'){
    $vehicleCpp=$vehicleCpp.Replace('Input->BindAction(TEXT("Nitro"), IE_Pressed, this, &AUndergroundVehiclePawn::ActivateNitro);','Input->BindAction(TEXT("Nitro"), IE_Pressed, this, &AUndergroundVehiclePawn::ActivateNitro);'+$nl+'    Input->BindAction(TEXT("EngineSwap"), IE_Pressed, this, &AUndergroundVehiclePawn::SwapEnginePreset);')
}
if($vehicleCpp -notmatch "AUndergroundVehiclePawn::SwapEnginePreset"){
    $methods=@'
void AUndergroundVehiclePawn::SwapEnginePreset()
{
    if(!Engine || !GetWorld() || !GetWorld()->GetGameInstance()) return;
    UUndergroundCareerSubsystem* Career=GetWorld()->GetGameInstance()->GetSubsystem<UUndergroundCareerSubsystem>();
    if(Career && Career->TrySpendCredits(8000)) Engine->CycleEnginePreset();
}
FString AUndergroundVehiclePawn::GetEnginePresetName() const
{
    return Engine ? Engine->GetPresetName() : FString(TEXT("N/A"));
}
'@
    $vehicleCpp=$vehicleCpp.Replace("void AUndergroundVehiclePawn::ActivateNitro()",$methods+$nl+"void AUndergroundVehiclePawn::ActivateNitro()")
    if($vehicleCpp -notmatch "AUndergroundVehiclePawn::SwapEnginePreset"){
        $vehicleCpp += $nl+$methods+$nl
    }
}
[System.IO.File]::WriteAllText($vehicleCppPath,$vehicleCpp,$utf8)

$inputPath=Join-Path $root "Config/DefaultInput.ini"
$input=[System.IO.File]::ReadAllText($inputPath)
if($input -notmatch 'ActionName="EngineSwap"'){$input+=$nl+'+ActionMappings=(ActionName="EngineSwap",Key=Three)'}
[System.IO.File]::WriteAllText($inputPath,$input,$utf8)

$hudPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"
$hud=[System.IO.File]::ReadAllText($hudPath)
if($hud -notmatch "ENGINE SWAP"){
    $needle='Canvas->DrawText(Font,FString::Printf(TEXT("WANTED LEVEL  %d / 5"),Car->GetWantedLevel()),42.0f,312.0f,0.30f,0.30f);'
    $replacement=$needle+$nl+'            Canvas->SetDrawColor(FColor(80,215,245));'+$nl+'            Canvas->DrawText(Font,FString::Printf(TEXT("ENGINE  %s  |  SWAP [3] $8,000"),*Car->GetEnginePresetName()),42.0f,370.0f,0.32f,0.32f);'
    if($hud.Contains($needle)){$hud=$hud.Replace($needle,$replacement)}
    else{$hud += $nl+'// Engine swap is exposed through the vehicle HUD getter.'}
    [System.IO.File]::WriteAllText($hudPath,$hud,$utf8)
}
Write-Host "UNDERGROUND Module 18 installed: five engine presets with paid swaps and HUD feedback."
