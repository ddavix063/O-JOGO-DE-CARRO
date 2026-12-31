# UNDERGROUND UE 5.9 - Module 6: vehicle customization and upgrades
$ErrorActionPreference = "Stop"
$root = Join-Path (Get-Location) "UnrealProject"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$nl = [Environment]::NewLine
$files = @{}
$files["Source/UndergroundGame/Public/UndergroundCustomizationComponent.h"] = @'
#pragma once
#include "CoreMinimal.h"
#include "Components/ActorComponent.h"
#include "UndergroundCustomizationComponent.generated.h"
UCLASS(ClassGroup=(Vehicle), meta=(BlueprintSpawnableComponent))
class UNDERGROUNDGAME_API UUndergroundCustomizationComponent : public UActorComponent
{
    GENERATED_BODY()
public:
    UFUNCTION(BlueprintCallable, Category="Customization") void SetPaintColor(FLinearColor Color);
    UFUNCTION(BlueprintCallable, Category="Customization") bool PurchaseEngineUpgrade(int32 Cost);
    UFUNCTION(BlueprintCallable, Category="Customization") bool PurchaseTireUpgrade(int32 Cost);
    UFUNCTION(BlueprintPure, Category="Customization") int32 GetEngineLevel() const { return EngineLevel; }
    UFUNCTION(BlueprintPure, Category="Customization") int32 GetTireLevel() const { return TireLevel; }
private:
    UPROPERTY() int32 EngineLevel=0;
    UPROPERTY() int32 TireLevel=0;
};
'@
$files["Source/UndergroundGame/Private/UndergroundCustomizationComponent.cpp"] = @'
#include "UndergroundCustomizationComponent.h"
#include "UndergroundCareerSubsystem.h"
#include "UndergroundEngineComponent.h"
#include "UndergroundVehiclePawn.h"
#include "Components/StaticMeshComponent.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "Materials/Material.h"
#include "Engine/GameInstance.h"
UUndergroundCareerSubsystem* GetCareerForCustomization(const UObject* Context)
{
    if (!Context || !Context->GetWorld() || !Context->GetWorld()->GetGameInstance()) return nullptr;
    return Context->GetWorld()->GetGameInstance()->GetSubsystem<UUndergroundCareerSubsystem>();
}
void UUndergroundCustomizationComponent::SetPaintColor(FLinearColor Color)
{
    if (!GetOwner()) return;
    TArray<UStaticMeshComponent*> Meshes;
    GetOwner()->GetComponents<UStaticMeshComponent>(Meshes);
    for (UStaticMeshComponent* Mesh : Meshes)
    {
        if (!Mesh || (Mesh->GetFName()!=FName("Chassis") && Mesh->GetFName()!=FName("Cabin") && !Mesh->ComponentHasTag(FName("Paintable")))) continue;
        UMaterialInstanceDynamic* Material=Mesh->CreateAndSetMaterialInstanceDynamic(0);
        if (!Material) Material=UMaterialInstanceDynamic::Create(UMaterial::GetDefaultMaterial(MD_Surface),this);
        if (Material) { Material->SetVectorParameterValue(FName("BaseColor"),Color); Mesh->SetMaterial(0,Material); }
    }
}
bool UUndergroundCustomizationComponent::PurchaseEngineUpgrade(int32 Cost)
{
    UUndergroundCareerSubsystem* Career=GetCareerForCustomization(this);
    AUndergroundVehiclePawn* Car=Cast<AUndergroundVehiclePawn>(GetOwner());
    if (!Career || !Car || EngineLevel>=5 || !Career->TrySpendCredits(Cost)) return false;
    ++EngineLevel;
    if (UUndergroundEngineComponent* Engine=Car->FindComponentByClass<UUndergroundEngineComponent>())
        Engine->SetPerformanceMultiplier(1.0f+0.08f*EngineLevel);
    return true;
}
bool UUndergroundCustomizationComponent::PurchaseTireUpgrade(int32 Cost)
{
    UUndergroundCareerSubsystem* Career=GetCareerForCustomization(this);
    AUndergroundVehiclePawn* Car=Cast<AUndergroundVehiclePawn>(GetOwner());
    if (!Career || !Car || TireLevel>=5 || !Career->TrySpendCredits(Cost)) return false;
    ++TireLevel; Car->SetGripMultiplier(1.0f+0.07f*TireLevel); return true;
}
'@
foreach ($entry in $files.GetEnumerator()) {
    $path=Join-Path $root $entry.Key
    $dir=Split-Path $path -Parent
    if (!(Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    [System.IO.File]::WriteAllText($path,$entry.Value,$utf8)
}
$engineHPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundEngineComponent.h"
$engineH=[System.IO.File]::ReadAllText($engineHPath)
if ($engineH -notmatch "SetPerformanceMultiplier") {
    $engineH=$engineH.Replace("float GetDriveForce(float Throttle, float SpeedKmh, float DeltaSeconds);","float GetDriveForce(float Throttle, float SpeedKmh, float DeltaSeconds);"+$nl+"    void SetPerformanceMultiplier(float Value) { PerformanceMultiplier=FMath::Clamp(Value,1.0f,2.0f); }")
    $engineH=$engineH.Replace("float CurrentTorqueNm = 0.0f;","float CurrentTorqueNm = 0.0f;"+$nl+"    float PerformanceMultiplier = 1.0f;")
    [System.IO.File]::WriteAllText($engineHPath,$engineH,$utf8)
}
$engineCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundEngineComponent.cpp"
$engineCpp=[System.IO.File]::ReadAllText($engineCppPath)
$engineCpp=$engineCpp.Replace("return PeakTorqueNm * FMath::Lerp(","return PeakTorqueNm * PerformanceMultiplier * FMath::Lerp(")
[System.IO.File]::WriteAllText($engineCppPath,$engineCpp,$utf8)
$vehicleHPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundVehiclePawn.h"
$vehicleH=[System.IO.File]::ReadAllText($vehicleHPath)
if ($vehicleH -notmatch "SetGripMultiplier") {
    $vehicleH=$vehicleH.Replace("class UUndergroundEngineComponent;","class UUndergroundEngineComponent;"+$nl+"class UUndergroundCustomizationComponent;")
    $vehicleH=$vehicleH.Replace("UPROPERTY(VisibleAnywhere, Category=""Vehicle"") TObjectPtr<UUndergroundEngineComponent> Engine;","UPROPERTY(VisibleAnywhere, Category=""Vehicle"") TObjectPtr<UUndergroundEngineComponent> Engine;"+$nl+"    UPROPERTY(VisibleAnywhere, Category=""Vehicle"") TObjectPtr<UUndergroundCustomizationComponent> Customization;")
    $vehicleH=$vehicleH.Replace("void ResetVehicle();","void ResetVehicle();"+$nl+"    void SetGripMultiplier(float Value) { GripUpgradeMultiplier=FMath::Clamp(Value,1.0f,1.5f); }")
    $vehicleH=$vehicleH.Replace("float WheelSpinAngle = 0.0f;","float WheelSpinAngle = 0.0f;"+$nl+"    float GripUpgradeMultiplier = 1.0f;")
    [System.IO.File]::WriteAllText($vehicleHPath,$vehicleH,$utf8)
}
$vehicleCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"
$vehicleCpp=[System.IO.File]::ReadAllText($vehicleCppPath)
if ($vehicleCpp -notmatch "UndergroundCustomizationComponent.h") {
    $vehicleCpp=$vehicleCpp.Replace('#include "UndergroundEngineComponent.h"','#include "UndergroundEngineComponent.h"'+$nl+'#include "UndergroundCustomizationComponent.h"')
}
if ($vehicleCpp -notmatch 'CreateDefaultSubobject<UUndergroundCustomizationComponent>') {
    $vehicleCpp=$vehicleCpp.Replace('Engine = CreateDefaultSubobject<UUndergroundEngineComponent>(TEXT("EngineTransmission"));','Engine = CreateDefaultSubobject<UUndergroundEngineComponent>(TEXT("EngineTransmission"));'+$nl+'    Customization = CreateDefaultSubobject<UUndergroundCustomizationComponent>(TEXT("Customization"));')
}
$vehicleCpp=$vehicleCpp.Replace("const float Grip = HandbrakeInput > 0.1f ? LateralGrip * 0.22f : LateralGrip;","const float UpgradedGrip=LateralGrip*GripUpgradeMultiplier;"+$nl+"    const float Grip = HandbrakeInput > 0.1f ? UpgradedGrip * 0.22f : UpgradedGrip;")
[System.IO.File]::WriteAllText($vehicleCppPath,$vehicleCpp,$utf8)
Write-Host "UNDERGROUND Module 6 installed: paint color, engine upgrades and tire grip upgrades."
