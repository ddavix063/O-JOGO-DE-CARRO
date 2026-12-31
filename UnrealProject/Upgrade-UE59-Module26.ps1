# UNDERGROUND UE 5.9 - Module 26: purchasable cars with distinct handling profiles
$ErrorActionPreference="Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$nl=[Environment]::NewLine
$engineHPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundEngineComponent.h"
$engineH=[System.IO.File]::ReadAllText($engineHPath)
if($engineH -notmatch "SetEnginePreset"){
    $engineH=$engineH.Replace("void CycleEnginePreset();","void CycleEnginePreset();"+$nl+"    void SetEnginePreset(int32 Index);")
    [System.IO.File]::WriteAllText($engineHPath,$engineH,$utf8)
}
$engineCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundEngineComponent.cpp"
$engineCpp=[System.IO.File]::ReadAllText($engineCppPath)
if($engineCpp -notmatch "void UUndergroundEngineComponent::SetEnginePreset"){
    $engineCpp += $nl+@'
void UUndergroundEngineComponent::SetEnginePreset(int32 Index)
{
    EnginePresetIndex=FMath::Clamp(Index,0,4);
    switch(EnginePresetIndex)
    {
        case 1: PeakTorqueNm=420.0f; RedlineRPM=6500.0f; FinalDrive=3.70f; break;
        case 2: PeakTorqueNm=520.0f; RedlineRPM=6200.0f; FinalDrive=3.50f; break;
        case 3: PeakTorqueNm=460.0f; RedlineRPM=7200.0f; FinalDrive=4.10f; break;
        case 4: PeakTorqueNm=330.0f; RedlineRPM=9000.0f; FinalDrive=4.30f; break;
        default: PeakTorqueNm=310.0f; RedlineRPM=6800.0f; FinalDrive=3.90f; break;
    }
    ShiftUpRPM=RedlineRPM-500.0f;
    EngineRPM=IdleRPM;
}
'@
    [System.IO.File]::WriteAllText($engineCppPath,$engineCpp,$utf8)
}
$vehicleHPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundVehiclePawn.h"
$vehicleH=[System.IO.File]::ReadAllText($vehicleHPath)
if($vehicleH -notmatch "GetActiveVehicleName"){
    $vehicleH=$vehicleH.Replace("class UUndergroundCustomizationComponent;","class UUndergroundCustomizationComponent;"+$nl+"class UUndergroundGarageComponent;")
    $vehicleH=$vehicleH.Replace("void BuyWheelPackage();","void BuyWheelPackage();"+$nl+"    void BuyMuscleCar();"+$nl+"    void BuyTrackCar();"+$nl+"    FString GetActiveVehicleName() const { return ActiveVehicleName; }")
    $vehicleH=$vehicleH.Replace("TObjectPtr<UUndergroundCustomizationComponent> Customization;","TObjectPtr<UUndergroundCustomizationComponent> Customization;"+$nl+"    UPROPERTY(VisibleAnywhere, Category=""Vehicle"") TObjectPtr<UUndergroundGarageComponent> Garage;")
    $vehicleH=$vehicleH.Replace("float WheelSpinAngle = 0.0f;","float WheelSpinAngle = 0.0f;"+$nl+"    FString ActiveVehicleName=TEXT(""Street Coupe"");")
    [System.IO.File]::WriteAllText($vehicleHPath,$vehicleH,$utf8)
}
$vehicleCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"
$vehicleCpp=[System.IO.File]::ReadAllText($vehicleCppPath)
if($vehicleCpp -notmatch '#include "UndergroundGarageComponent.h"'){
    $vehicleCpp=$vehicleCpp.Replace('#include "UndergroundCustomizationComponent.h"','#include "UndergroundCustomizationComponent.h"'+$nl+'#include "UndergroundGarageComponent.h"')
}
if($vehicleCpp -notmatch 'CreateDefaultSubobject<UUndergroundGarageComponent>'){
    $vehicleCpp=$vehicleCpp.Replace('Customization = CreateDefaultSubobject<UUndergroundCustomizationComponent>(TEXT("Customization"));','Customization = CreateDefaultSubobject<UUndergroundCustomizationComponent>(TEXT("Customization"));'+$nl+'    Garage = CreateDefaultSubobject<UUndergroundGarageComponent>(TEXT("Garage"));')
}
if($vehicleCpp -notmatch 'ActionName="VehicleMuscle"'){
    $vehicleCpp=$vehicleCpp.Replace('Input->BindAction(TEXT("WheelPackage"), IE_Pressed, this, &AUndergroundVehiclePawn::BuyWheelPackage);','Input->BindAction(TEXT("WheelPackage"), IE_Pressed, this, &AUndergroundVehiclePawn::BuyWheelPackage);'+$nl+'    Input->BindAction(TEXT("VehicleMuscle"), IE_Pressed, this, &AUndergroundVehiclePawn::BuyMuscleCar);'+$nl+'    Input->BindAction(TEXT("VehicleTrack"), IE_Pressed, this, &AUndergroundVehiclePawn::BuyTrackCar);')
}
if($vehicleCpp -notmatch 'void AUndergroundVehiclePawn::BuyMuscleCar'){
    $vehicleCpp += $nl+@'
void AUndergroundVehiclePawn::BuyMuscleCar()
{
    if(!IsNearWorkshop()||!Garage) return;
    const FName Id(TEXT("V8_MUSCLE"));
    if(!Garage->OwnsVehicle(Id) && !Garage->BuyVehicle(Id,15000)) return;
    Garage->SelectVehicle(Id);
    if(Engine) Engine->SetEnginePreset(2);
    if(Chassis) Chassis->SetMassOverrideInKg(NAME_None,1520.0f,true);
    SetGripMultiplier(1.08f);
    if(Customization) Customization->SetPaintColor(FLinearColor(0.42f,0.035f,0.025f));
    ApplyBodyKitLevel(2);ApplyWheelPackageLevel(1);
    ActiveVehicleName=TEXT("V8 Muscle");
}
void AUndergroundVehiclePawn::BuyTrackCar()
{
    if(!IsNearWorkshop()||!Garage) return;
    const FName Id(TEXT("TURBO_TRACK"));
    if(!Garage->OwnsVehicle(Id) && !Garage->BuyVehicle(Id,22000)) return;
    Garage->SelectVehicle(Id);
    if(Engine) Engine->SetEnginePreset(3);
    if(Chassis) Chassis->SetMassOverrideInKg(NAME_None,1260.0f,true);
    SetGripMultiplier(1.24f);
    if(Customization) Customization->SetPaintColor(FLinearColor(0.015f,0.42f,0.62f));
    ApplyBodyKitLevel(3);ApplyWheelPackageLevel(2);
    ActiveVehicleName=TEXT("Turbo Track");
}
'@
}
[System.IO.File]::WriteAllText($vehicleCppPath,$vehicleCpp,$utf8)
$inputPath=Join-Path $root "Config/DefaultInput.ini"
$input=[System.IO.File]::ReadAllText($inputPath)
if($input -notmatch 'ActionName="VehicleMuscle"'){$input+=$nl+'+ActionMappings=(ActionName="VehicleMuscle",Key=Six)'}
if($input -notmatch 'ActionName="VehicleTrack"'){$input+=$nl+'+ActionMappings=(ActionName="VehicleTrack",Key=Seven)'}
[System.IO.File]::WriteAllText($inputPath,$input,$utf8)
$hudPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"
$hud=[System.IO.File]::ReadAllText($hudPath)
if($hud -notmatch "V8 MUSCLE"){
    $last=$hud.LastIndexOf("}")
    if($last -lt 0){throw "HUD DrawHUD closing brace not found"}
    $line='    Canvas->SetDrawColor(FColor(220,225,235));'+$nl+'    Canvas->DrawText(Font,FString::Printf(TEXT("CAR  %s  |  V8 MUSCLE [6] $15,000  |  TURBO TRACK [7] $22,000"),*Car->GetActiveVehicleName()),42.0f,478.0f,0.30f,0.30f);'+$nl
    $hud=$hud.Insert($last,$line)
    [System.IO.File]::WriteAllText($hudPath,$hud,$utf8)
}
Write-Host "UNDERGROUND Module 26 installed: purchasable V8 Muscle and Turbo Track cars with unique engine, weight and grip profiles."
