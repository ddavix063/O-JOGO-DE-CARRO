# UNDERGROUND UE 5.9 - Module 8: dynamic day/night cycle
$ErrorActionPreference = "Stop"
$root = Join-Path (Get-Location) "UnrealProject"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$nl = [Environment]::NewLine
$files = @{}
$files["Source/UndergroundGame/Public/UndergroundDayNightCycle.h"] = @'
#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "UndergroundDayNightCycle.generated.h"
class UDirectionalLightComponent;
class USkyLightComponent;
UCLASS()
class UNDERGROUNDGAME_API AUndergroundDayNightCycle : public AActor
{
    GENERATED_BODY()
public:
    AUndergroundDayNightCycle();
    virtual void BeginPlay() override;
    virtual void Tick(float DeltaSeconds) override;
    UFUNCTION(BlueprintCallable, Category="World|Time") void SetTimeOfDay(float Hours);
    UFUNCTION(BlueprintPure, Category="World|Time") float GetTimeOfDay() const { return TimeOfDayHours; }
private:
    void UpdateLighting();
    UPROPERTY(VisibleAnywhere) TObjectPtr<UDirectionalLightComponent> SunLight;
    UPROPERTY(VisibleAnywhere) TObjectPtr<USkyLightComponent> SkyLight;
    UPROPERTY(EditAnywhere, Category="World|Time", meta=(ClampMin="0.1")) float DayLengthMinutes=24.0f;
    UPROPERTY(EditAnywhere, Category="World|Time") float TimeOfDayHours=16.5f;
};
'@
$files["Source/UndergroundGame/Private/UndergroundDayNightCycle.cpp"] = @'
#include "UndergroundDayNightCycle.h"
#include "Components/DirectionalLightComponent.h"
#include "Components/SkyLightComponent.h"
AUndergroundDayNightCycle::AUndergroundDayNightCycle()
{
    PrimaryActorTick.bCanEverTick=true;
    SunLight=CreateDefaultSubobject<UDirectionalLightComponent>(TEXT("SunLight"));
    SetRootComponent(SunLight);
    SunLight->SetMobility(EComponentMobility::Movable);
    SunLight->SetIntensity(8.0f);
    SunLight->SetLightColor(FLinearColor(1.0f,0.82f,0.66f));
    SkyLight=CreateDefaultSubobject<USkyLightComponent>(TEXT("SkyLight"));
    SkyLight->SetupAttachment(SunLight);
    SkyLight->SetMobility(EComponentMobility::Movable);
    SkyLight->SetIntensity(0.8f);
    SkyLight->bRealTimeCapture=true;
}
void AUndergroundDayNightCycle::BeginPlay()
{
    Super::BeginPlay(); UpdateLighting();
}
void AUndergroundDayNightCycle::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    TimeOfDayHours=FMath::Fmod(TimeOfDayHours+(24.0f/FMath::Max(0.1f,DayLengthMinutes*60.0f))*DeltaSeconds,24.0f);
    UpdateLighting();
}
void AUndergroundDayNightCycle::SetTimeOfDay(float Hours)
{
    TimeOfDayHours=FMath::Fmod(FMath::Max(0.0f,Hours),24.0f); UpdateLighting();
}
void AUndergroundDayNightCycle::UpdateLighting()
{
    const float SunAngle=(TimeOfDayHours/24.0f)*360.0f-90.0f;
    SunLight->SetWorldRotation(FRotator(SunAngle,35.0f,0.0f));
    const float Daylight=FMath::Clamp(FMath::Sin((TimeOfDayHours-6.0f)*PI/12.0f),0.0f,1.0f);
    const float Warmth=FMath::Clamp(1.0f-FMath::Abs(TimeOfDayHours-18.0f)/6.0f,0.0f,1.0f);
    const FLinearColor SunColor=FLinearColor::LerpUsingHSV(FLinearColor(0.28f,0.36f,0.62f),FLinearColor(1.0f,0.82f,0.62f),FMath::Clamp(Daylight+Warmth*0.22f,0.0f,1.0f));
    SunLight->SetLightColor(SunColor);
    SunLight->SetIntensity(FMath::Lerp(0.12f,8.0f,Daylight));
    SkyLight->SetIntensity(FMath::Lerp(0.18f,1.15f,Daylight));
}
'@
foreach ($entry in $files.GetEnumerator()) {
    $path=Join-Path $root $entry.Key
    $dir=Split-Path $path -Parent
    if (!(Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    [System.IO.File]::WriteAllText($path,$entry.Value,$utf8)
}
$modePath=Join-Path $root "Source/UndergroundGame/Private/UndergroundGameMode.cpp"
$mode=[System.IO.File]::ReadAllText($modePath)
if ($mode -notmatch 'UndergroundDayNightCycle.h') {
    $mode=$mode.Replace('#include "UndergroundTrafficDirector.h"','#include "UndergroundTrafficDirector.h"'+$nl+'#include "UndergroundDayNightCycle.h"')
    $needle='    GetWorld()->SpawnActor<AUndergroundTrafficDirector>(AUndergroundTrafficDirector::StaticClass(), FVector::ZeroVector, FRotator::ZeroRotator, P);'
    $mode=$mode.Replace($needle,$needle+$nl+'    GetWorld()->SpawnActor<AUndergroundDayNightCycle>(AUndergroundDayNightCycle::StaticClass(), FVector::ZeroVector, FRotator::ZeroRotator, P);')
    [System.IO.File]::WriteAllText($modePath,$mode,$utf8)
}
Write-Host "UNDERGROUND Module 8 installed: dynamic sun, sky light and time-of-day cycle."
