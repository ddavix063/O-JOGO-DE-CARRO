# UNDERGROUND UE 5.9 - Module 9: wanted level and police pursuit
$ErrorActionPreference = "Stop"
$root = Join-Path (Get-Location) "UnrealProject"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$nl = [Environment]::NewLine
$files = @{}
$files["Source/UndergroundGame/Public/UndergroundWantedComponent.h"] = @'
#pragma once
#include "CoreMinimal.h"
#include "Components/ActorComponent.h"
#include "UndergroundWantedComponent.generated.h"
UCLASS(ClassGroup=(Gameplay), meta=(BlueprintSpawnableComponent))
class UNDERGROUNDGAME_API UUndergroundWantedComponent : public UActorComponent
{
    GENERATED_BODY()
public:
    UUndergroundWantedComponent();
    virtual void TickComponent(float DeltaSeconds,ELevelTick TickType,FActorComponentTickFunction* ThisTickFunction) override;
    UFUNCTION(BlueprintCallable, Category="Police") void AddHeat(float Amount);
    UFUNCTION(BlueprintCallable, Category="Police") void ClearWantedLevel();
    UFUNCTION(BlueprintPure, Category="Police") int32 GetWantedLevel() const;
    UFUNCTION(BlueprintPure, Category="Police") float GetHeat() const { return Heat; }
private:
    UPROPERTY(EditAnywhere, Category="Police") float HeatDecayPerSecond=1.5f;
    UPROPERTY() float Heat=0.0f;
};
'@
$files["Source/UndergroundGame/Private/UndergroundWantedComponent.cpp"] = @'
#include "UndergroundWantedComponent.h"
UUndergroundWantedComponent::UUndergroundWantedComponent() { PrimaryComponentTick.bCanEverTick=true; }
void UUndergroundWantedComponent::TickComponent(float DeltaSeconds,ELevelTick TickType,FActorComponentTickFunction* ThisTickFunction)
{
    Super::TickComponent(DeltaSeconds,TickType,ThisTickFunction);
    Heat=FMath::Max(0.0f,Heat-HeatDecayPerSecond*DeltaSeconds);
}
void UUndergroundWantedComponent::AddHeat(float Amount) { Heat=FMath::Clamp(Heat+FMath::Max(0.0f,Amount),0.0f,500.0f); }
void UUndergroundWantedComponent::ClearWantedLevel() { Heat=0.0f; }
int32 UUndergroundWantedComponent::GetWantedLevel() const
{
    if (Heat>=160.0f) return 5;
    if (Heat>=100.0f) return 4;
    if (Heat>=60.0f) return 3;
    if (Heat>=30.0f) return 2;
    return Heat>=10.0f?1:0;
}
'@
$files["Source/UndergroundGame/Public/UndergroundPoliceVehicle.h"] = @'
#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "UndergroundPoliceVehicle.generated.h"
class UStaticMeshComponent;
class UPointLightComponent;
UCLASS()
class UNDERGROUNDGAME_API AUndergroundPoliceVehicle : public AActor
{
    GENERATED_BODY()
public:
    AUndergroundPoliceVehicle();
    virtual void Tick(float DeltaSeconds) override;
    void SetPursuitTarget(AActor* Target,int32 WantedLevel);
private:
    UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Body;
    UPROPERTY(VisibleAnywhere) TObjectPtr<UPointLightComponent> RedLight;
    UPROPERTY(VisibleAnywhere) TObjectPtr<UPointLightComponent> BlueLight;
    UPROPERTY() TWeakObjectPtr<AActor> TargetActor;
    UPROPERTY() int32 CurrentWantedLevel=1;
    float SirenClock=0.0f;
};
'@
$files["Source/UndergroundGame/Private/UndergroundPoliceVehicle.cpp"] = @'
#include "UndergroundPoliceVehicle.h"
#include "Components/StaticMeshComponent.h"
#include "Components/PointLightComponent.h"
#include "UObject/ConstructorHelpers.h"
AUndergroundPoliceVehicle::AUndergroundPoliceVehicle()
{
    PrimaryActorTick.bCanEverTick=true;
    Body=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("PoliceBody"));
    SetRootComponent(Body);
    static ConstructorHelpers::FObjectFinder<UStaticMesh> Cube(TEXT("/Engine/BasicShapes/Cube.Cube"));
    if (Cube.Succeeded()) { Body->SetStaticMesh(Cube.Object); Body->SetRelativeScale3D(FVector(2.15f,0.95f,0.48f)); }
    Body->SetCollisionProfileName(TEXT("BlockAll"));
    Body->SetSimulatePhysics(false);
    RedLight=CreateDefaultSubobject<UPointLightComponent>(TEXT("RedSiren"));
    RedLight->SetupAttachment(Body); RedLight->SetRelativeLocation(FVector(0,-32,70));
    RedLight->SetLightColor(FLinearColor(1.0f,0.02f,0.01f)); RedLight->SetIntensity(3500.0f); RedLight->SetAttenuationRadius(900.0f);
    BlueLight=CreateDefaultSubobject<UPointLightComponent>(TEXT("BlueSiren"));
    BlueLight->SetupAttachment(Body); BlueLight->SetRelativeLocation(FVector(0,32,70));
    BlueLight->SetLightColor(FLinearColor(0.02f,0.12f,1.0f)); BlueLight->SetIntensity(3500.0f); BlueLight->SetAttenuationRadius(900.0f);
}
void AUndergroundPoliceVehicle::SetPursuitTarget(AActor* Target,int32 Level)
{
    TargetActor=Target; CurrentWantedLevel=FMath::Clamp(Level,1,5);
}
void AUndergroundPoliceVehicle::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    SirenClock+=DeltaSeconds;
    const bool bRed=(FMath::Fmod(SirenClock,0.5f)<0.25f);
    RedLight->SetVisibility(bRed); BlueLight->SetVisibility(!bRed);
    if (!TargetActor.IsValid()) return;
    const FVector Target=TargetActor->GetActorLocation();
    const FVector Delta=Target-GetActorLocation();
    const float Distance=Delta.Size();
    const float Speed=FMath::Lerp(720.0f,1350.0f,CurrentWantedLevel/5.0f);
    const FVector Direction=Delta.GetSafeNormal();
    if (Distance>450.0f) SetActorLocation(GetActorLocation()+Direction*Speed*DeltaSeconds,true);
    if (!Direction.IsNearlyZero()) SetActorRotation(FMath::RInterpTo(GetActorRotation(),Direction.Rotation(),DeltaSeconds,3.5f));
}
'@
$files["Source/UndergroundGame/Public/UndergroundPoliceDirector.h"] = @'
#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "UndergroundPoliceDirector.generated.h"
class AUndergroundPoliceVehicle;
UCLASS()
class UNDERGROUNDGAME_API AUndergroundPoliceDirector : public AActor
{
    GENERATED_BODY()
public:
    AUndergroundPoliceDirector();
    virtual void Tick(float DeltaSeconds) override;
private:
    void UpdatePursuit();
    UPROPERTY() TArray<TObjectPtr<AUndergroundPoliceVehicle>> PoliceUnits;
    float UpdateClock=0.0f;
};
'@
$files["Source/UndergroundGame/Private/UndergroundPoliceDirector.cpp"] = @'
#include "UndergroundPoliceDirector.h"
#include "UndergroundPoliceVehicle.h"
#include "UndergroundWantedComponent.h"
#include "Engine/World.h"
#include "GameFramework/PlayerController.h"
#include "GameFramework/Pawn.h"
AUndergroundPoliceDirector::AUndergroundPoliceDirector() { PrimaryActorTick.bCanEverTick=true; }
void AUndergroundPoliceDirector::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    UpdateClock-=DeltaSeconds;
    if (UpdateClock<=0.0f) { UpdateClock=0.8f; UpdatePursuit(); }
}
void AUndergroundPoliceDirector::UpdatePursuit()
{
    if (!GetWorld()) return;
    APlayerController* PC=GetWorld()->GetFirstPlayerController();
    APawn* Player=PC?PC->GetPawn():nullptr;
    UUndergroundWantedComponent* Wanted=Player?Player->FindComponentByClass<UUndergroundWantedComponent>():nullptr;
    const int32 Level=Wanted?Wanted->GetWantedLevel():0;
    if (Level<=0)
    {
        for (AUndergroundPoliceVehicle* Unit:PoliceUnits) if (IsValid(Unit)) Unit->Destroy();
        PoliceUnits.Empty(); return;
    }
    const int32 Desired=FMath::Clamp((Level+1)/2,1,3);
    while (PoliceUnits.Num()<Desired)
    {
        const FVector Spawn=Player->GetActorLocation()-Player->GetActorForwardVector()*1800.0f+FVector(0,0,100);
        FActorSpawnParameters Params; Params.SpawnCollisionHandlingOverride=ESpawnActorCollisionHandlingMethod::AdjustIfPossibleButAlwaysSpawn;
        AUndergroundPoliceVehicle* Unit=GetWorld()->SpawnActor<AUndergroundPoliceVehicle>(AUndergroundPoliceVehicle::StaticClass(),Spawn,Player->GetActorRotation(),Params);
        if (!Unit) break;
        PoliceUnits.Add(Unit);
    }
    while (PoliceUnits.Num()>Desired)
    {
        if (IsValid(PoliceUnits.Last())) PoliceUnits.Last()->Destroy();
        PoliceUnits.Pop();
    }
    for (AUndergroundPoliceVehicle* Unit:PoliceUnits) if (IsValid(Unit)) Unit->SetPursuitTarget(Player,Level);
}
'@
foreach ($entry in $files.GetEnumerator()) {
    $path=Join-Path $root $entry.Key
    $dir=Split-Path $path -Parent
    if (!(Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    [System.IO.File]::WriteAllText($path,$entry.Value,$utf8)
}
$vehicleHPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundVehiclePawn.h"
$vehicleH=[System.IO.File]::ReadAllText($vehicleHPath)
if ($vehicleH -notmatch "UndergroundWantedComponent") {
    $vehicleH=$vehicleH.Replace("class UUndergroundCustomizationComponent;","class UUndergroundCustomizationComponent;"+$nl+"class UUndergroundWantedComponent;")
    $vehicleH=$vehicleH.Replace("TObjectPtr<UUndergroundCustomizationComponent> Customization;","TObjectPtr<UUndergroundCustomizationComponent> Customization;"+$nl+"    UPROPERTY(VisibleAnywhere, Category=""Gameplay"") TObjectPtr<UUndergroundWantedComponent> Wanted;")
    [System.IO.File]::WriteAllText($vehicleHPath,$vehicleH,$utf8)
}
$vehicleCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"
$vehicleCpp=[System.IO.File]::ReadAllText($vehicleCppPath)
if ($vehicleCpp -notmatch "UndergroundWantedComponent.h") {
    $vehicleCpp=$vehicleCpp.Replace('#include "UndergroundCustomizationComponent.h"','#include "UndergroundCustomizationComponent.h"'+$nl+'#include "UndergroundWantedComponent.h"')
}
if ($vehicleCpp -notmatch 'CreateDefaultSubobject<UUndergroundWantedComponent>') {
    $vehicleCpp=$vehicleCpp.Replace('Customization = CreateDefaultSubobject<UUndergroundCustomizationComponent>(TEXT("Customization"));','Customization = CreateDefaultSubobject<UUndergroundCustomizationComponent>(TEXT("Customization"));'+$nl+'    Wanted = CreateDefaultSubobject<UUndergroundWantedComponent>(TEXT("Wanted"));')
}
[System.IO.File]::WriteAllText($vehicleCppPath,$vehicleCpp,$utf8)
$modePath=Join-Path $root "Source/UndergroundGame/Private/UndergroundGameMode.cpp"
$mode=[System.IO.File]::ReadAllText($modePath)
if ($mode -notmatch 'UndergroundPoliceDirector.h') {
    $mode=$mode.Replace('#include "UndergroundDayNightCycle.h"','#include "UndergroundDayNightCycle.h"'+$nl+'#include "UndergroundPoliceDirector.h"')
    $needle='    GetWorld()->SpawnActor<AUndergroundDayNightCycle>(AUndergroundDayNightCycle::StaticClass(), FVector::ZeroVector, FRotator::ZeroRotator, P);'
    $mode=$mode.Replace($needle,$needle+$nl+'    GetWorld()->SpawnActor<AUndergroundPoliceDirector>(AUndergroundPoliceDirector::StaticClass(), FVector::ZeroVector, FRotator::ZeroRotator, P);')
    [System.IO.File]::WriteAllText($modePath,$mode,$utf8)
}
Write-Host "UNDERGROUND Module 9 installed: wanted heat, five wanted levels and police pursuit units."
