# UNDERGROUND UE 5.9 - Module 2 upgrade
# Run after Setup-UE59.ps1 from repository root.
$ErrorActionPreference = "Stop"
$root = Join-Path (Get-Location) "UnrealProject"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$nl = [Environment]::NewLine

$engineH = @'
#pragma once
#include "CoreMinimal.h"
#include "Components/ActorComponent.h"
#include "UndergroundEngineComponent.generated.h"
UCLASS(ClassGroup=(Vehicle), meta=(BlueprintSpawnableComponent))
class UNDERGROUNDGAME_API UUndergroundEngineComponent : public UActorComponent
{
    GENERATED_BODY()
public:
    UUndergroundEngineComponent();
    float GetDriveForce(float Throttle, float SpeedKmh, float DeltaSeconds);
    float GetRPM() const { return EngineRPM; }
    int32 GetGear() const { return CurrentGear; }
    float GetTorqueNm() const { return CurrentTorqueNm; }
private:
    float EvaluateTorque(float RPM) const;
    UPROPERTY(EditAnywhere, Category="Engine") float IdleRPM = 850.0f;
    UPROPERTY(EditAnywhere, Category="Engine") float RedlineRPM = 6800.0f;
    UPROPERTY(EditAnywhere, Category="Engine") float PeakTorqueNm = 310.0f;
    UPROPERTY(EditAnywhere, Category="Engine") float FinalDrive = 3.90f;
    UPROPERTY(EditAnywhere, Category="Engine") float WheelRadiusCm = 33.0f;
    UPROPERTY(EditAnywhere, Category="Transmission") TArray<float> ForwardRatios = { 3.10f, 2.15f, 1.55f, 1.20f, 0.96f, 0.78f };
    UPROPERTY(EditAnywhere, Category="Transmission") float ReverseRatio = 3.20f;
    UPROPERTY(EditAnywhere, Category="Transmission") float ShiftUpRPM = 6200.0f;
    UPROPERTY(EditAnywhere, Category="Transmission") float ShiftDownRPM = 1900.0f;
    UPROPERTY(EditAnywhere, Category="Transmission") float ShiftDelay = 0.22f;
    float EngineRPM = 850.0f;
    float CurrentTorqueNm = 0.0f;
    float ShiftTimer = 0.0f;
    int32 CurrentGear = 1;
};
'@
$engineCpp = @'
#include "UndergroundEngineComponent.h"
UUndergroundEngineComponent::UUndergroundEngineComponent() { PrimaryComponentTick.bCanEverTick = false; }
float UUndergroundEngineComponent::EvaluateTorque(float RPM) const
{
    const float N = FMath::Clamp((RPM-IdleRPM)/FMath::Max(1.0f,RedlineRPM-IdleRPM),0.0f,1.0f);
    return PeakTorqueNm * FMath::Lerp(0.72f,1.0f,FMath::Clamp(N*3.0f,0.0f,1.0f)) * (1.0f-0.24f*FMath::Pow(N,2.2f));
}
float UUndergroundEngineComponent::GetDriveForce(float Throttle,float SpeedKmh,float DeltaSeconds)
{
    if (ForwardRatios.IsEmpty()) return 0.0f;
    ShiftTimer=FMath::Max(0.0f,ShiftTimer-DeltaSeconds);
    const float WheelRPM=(FMath::Abs(SpeedKmh)/3.6f)/FMath::Max(0.01f,WheelRadiusCm/100.0f)*60.0f/(2.0f*PI);
    const float Ratio=CurrentGear<0?ReverseRatio:ForwardRatios[FMath::Clamp(CurrentGear-1,0,ForwardRatios.Num()-1)];
    const float CoupledRPM=FMath::Max(IdleRPM,WheelRPM*Ratio*FinalDrive);
    if (Throttle < -0.05f && SpeedKmh < 3.0f) CurrentGear=-1;
    else if (Throttle > 0.05f && CurrentGear < 1) CurrentGear=1;
    if (CurrentGear>0 && ShiftTimer<=0.0f)
    {
        if (CoupledRPM>ShiftUpRPM && CurrentGear<ForwardRatios.Num()) { ++CurrentGear; ShiftTimer=ShiftDelay; }
        else if (CoupledRPM<ShiftDownRPM && CurrentGear>1) { --CurrentGear; ShiftTimer=ShiftDelay; }
    }
    const float NewRPM=FMath::Clamp(CoupledRPM,IdleRPM,RedlineRPM);
    EngineRPM=FMath::FInterpTo(EngineRPM,FMath::Lerp(IdleRPM,NewRPM,FMath::Abs(Throttle)),DeltaSeconds,7.0f);
    CurrentTorqueNm=EvaluateTorque(EngineRPM)*FMath::Abs(Throttle);
    const float ActiveRatio=CurrentGear<0?ReverseRatio:ForwardRatios[FMath::Clamp(CurrentGear-1,0,ForwardRatios.Num()-1)];
    return CurrentTorqueNm*ActiveRatio*FinalDrive*0.88f/FMath::Max(0.01f,WheelRadiusCm/100.0f)*(CurrentGear<0?-1.0f:1.0f);
}
'@
[System.IO.File]::WriteAllText((Join-Path $root "Source/UndergroundGame/Public/UndergroundEngineComponent.h"),$engineH,$utf8)
[System.IO.File]::WriteAllText((Join-Path $root "Source/UndergroundGame/Private/UndergroundEngineComponent.cpp"),$engineCpp,$utf8)

$headerPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundVehiclePawn.h"
$header=[System.IO.File]::ReadAllText($headerPath)
$header=$header.Replace("class UCameraComponent;","class UCameraComponent;"+$nl+"class UUndergroundEngineComponent;")
$header=$header.Replace("UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Chassis;","UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Chassis;"+$nl+'    UPROPERTY(VisibleAnywhere, Category="Vehicle") TObjectPtr<UUndergroundEngineComponent> Engine;')
[System.IO.File]::WriteAllText($headerPath,$header,$utf8)

$cppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"
$cpp=[System.IO.File]::ReadAllText($cppPath)
$cpp=$cpp.Replace('#include "UndergroundVehiclePawn.h"','#include "UndergroundVehiclePawn.h"'+$nl+'#include "UndergroundEngineComponent.h"')
$cpp=$cpp.Replace('    Chassis->SetCollisionProfileName(TEXT("PhysicsActor"));','    Chassis->SetCollisionProfileName(TEXT("PhysicsActor"));'+$nl+'    Engine = CreateDefaultSubobject<UUndergroundEngineComponent>(TEXT("EngineTransmission"));')
$old='    const float Limiter = SpeedKmh >= MaximumSpeedKmh && ThrottleInput > 0.0f ? 0.0f : 1.0f;'+$nl+'    Chassis->AddForce(Forward * ThrottleInput * EngineForce * Limiter);'
$new='    const float Limiter = SpeedKmh >= MaximumSpeedKmh && ThrottleInput > 0.0f ? 0.0f : 1.0f;'+$nl+'    const float DriveForce = Engine ? Engine->GetDriveForce(ThrottleInput, SpeedKmh, DeltaSeconds) : ThrottleInput * EngineForce;'+$nl+'    Chassis->AddForce(Forward * DriveForce * Limiter);'
$cpp=$cpp.Replace($old,$new)
[System.IO.File]::WriteAllText($cppPath,$cpp,$utf8)

$hudH=@'
#pragma once
#include "CoreMinimal.h"
#include "GameFramework/HUD.h"
#include "UndergroundHUD.generated.h"
UCLASS()
class UNDERGROUNDGAME_API AUndergroundHUD : public AHUD
{
    GENERATED_BODY()
public:
    virtual void DrawHUD() override;
};
'@
$hudCpp=@'
#include "UndergroundHUD.h"
#include "UndergroundVehiclePawn.h"
#include "Engine/Canvas.h"
#include "Engine/Font.h"
#include "Engine/Engine.h"
void AUndergroundHUD::DrawHUD()
{
    Super::DrawHUD();
    const AUndergroundVehiclePawn* Car=Cast<AUndergroundVehiclePawn>(GetOwningPawn());
    if (!Car || !Canvas || !GEngine) return;
    UFont* Font=GEngine->GetLargeFont();
    if (!Font) return;
    Canvas->SetDrawColor(FColor(235,245,255));
    Canvas->DrawText(Font,FString::Printf(TEXT("%03.0f KM/H"),Car->GetSpeedKmh()),42.0f,38.0f,0.75f,0.75f);
    Canvas->DrawText(Font,TEXT("UNDERGROUND"),42.0f,88.0f,0.42f,0.42f);
}
'@
[System.IO.File]::WriteAllText((Join-Path $root "Source/UndergroundGame/Public/UndergroundHUD.h"),$hudH,$utf8)
[System.IO.File]::WriteAllText((Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"),$hudCpp,$utf8)

$modePath=Join-Path $root "Source/UndergroundGame/Private/UndergroundGameMode.cpp"
$mode=[System.IO.File]::ReadAllText($modePath)
$mode=$mode.Replace('#include "UndergroundGameMode.h"','#include "UndergroundGameMode.h"'+$nl+'#include "UndergroundHUD.h"')
$mode=$mode.Replace("    DefaultPawnClass = nullptr;","    DefaultPawnClass = nullptr;"+$nl+"    HUDClass = AUndergroundHUD::StaticClass();")
[System.IO.File]::WriteAllText($modePath,$mode,$utf8)
Write-Host "UNDERGROUND Module 2 installed: torque curve, six-speed automatic gearbox and speed HUD."
