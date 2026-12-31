# UNDERGROUND UE 5.9 - Module 5: ambient traffic
$ErrorActionPreference = "Stop"
$root = Join-Path (Get-Location) "UnrealProject"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$nl = [Environment]::NewLine
$files = @{}
$files["Source/UndergroundGame/Public/UndergroundTrafficVehicle.h"] = @'
#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "UndergroundTrafficVehicle.generated.h"
class UStaticMeshComponent;
UCLASS()
class UNDERGROUNDGAME_API AUndergroundTrafficVehicle : public AActor
{
    GENERATED_BODY()
public:
    AUndergroundTrafficVehicle();
    virtual void Tick(float DeltaSeconds) override;
    void InitializeRoute(const TArray<FVector>& Points, float Speed);
private:
    UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Body;
    UPROPERTY() TArray<FVector> Route;
    UPROPERTY() int32 TargetIndex = 1;
    UPROPERTY() float CruiseSpeed = 650.0f;
};
'@
$files["Source/UndergroundGame/Private/UndergroundTrafficVehicle.cpp"] = @'
#include "UndergroundTrafficVehicle.h"
#include "Components/StaticMeshComponent.h"
#include "UObject/ConstructorHelpers.h"
AUndergroundTrafficVehicle::AUndergroundTrafficVehicle()
{
    PrimaryActorTick.bCanEverTick=true;
    Body=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("TrafficBody"));
    SetRootComponent(Body);
    static ConstructorHelpers::FObjectFinder<UStaticMesh> Cube(TEXT("/Engine/BasicShapes/Cube.Cube"));
    if (Cube.Succeeded()) { Body->SetStaticMesh(Cube.Object); Body->SetRelativeScale3D(FVector(2.0f,0.9f,0.42f)); }
    Body->SetCollisionProfileName(TEXT("BlockAll"));
    Body->SetSimulatePhysics(false);
}
void AUndergroundTrafficVehicle::InitializeRoute(const TArray<FVector>& Points,float Speed)
{
    Route=Points; CruiseSpeed=FMath::Clamp(Speed,250.0f,1100.0f); TargetIndex=1;
    if (Route.Num()>0) SetActorLocation(Route[0]);
}
void AUndergroundTrafficVehicle::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    if (Route.Num()<2) return;
    const FVector Target=Route[TargetIndex];
    if (FVector::DistSquared(GetActorLocation(),Target)<FMath::Square(140.0f))
        TargetIndex=(TargetIndex+1)%Route.Num();
    const FVector Direction=(Route[TargetIndex]-GetActorLocation()).GetSafeNormal();
    SetActorLocation(GetActorLocation()+Direction*CruiseSpeed*DeltaSeconds,true);
    if (!Direction.IsNearlyZero())
        SetActorRotation(FMath::RInterpTo(GetActorRotation(),Direction.Rotation(),DeltaSeconds,3.0f));
}
'@
$files["Source/UndergroundGame/Public/UndergroundTrafficDirector.h"] = @'
#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "UndergroundTrafficDirector.generated.h"
UCLASS()
class UNDERGROUNDGAME_API AUndergroundTrafficDirector : public AActor
{
    GENERATED_BODY()
public:
    AUndergroundTrafficDirector();
    virtual void BeginPlay() override;
private:
    void SpawnTraffic();
    UPROPERTY(EditAnywhere, Category="Traffic", meta=(ClampMin="0",ClampMax="40")) int32 VehicleCount=12;
    UPROPERTY(EditAnywhere, Category="Traffic") float CityExtent=11500.0f;
};
'@
$files["Source/UndergroundGame/Private/UndergroundTrafficDirector.cpp"] = @'
#include "UndergroundTrafficDirector.h"
#include "UndergroundTrafficVehicle.h"
#include "Engine/World.h"
AUndergroundTrafficDirector::AUndergroundTrafficDirector() { PrimaryActorTick.bCanEverTick=false; }
void AUndergroundTrafficDirector::BeginPlay() { Super::BeginPlay(); SpawnTraffic(); }
void AUndergroundTrafficDirector::SpawnTraffic()
{
    if (!GetWorld()) return;
    FRandomStream Random(5902026);
    const float E=CityExtent;
    for (int32 I=0; I<VehicleCount; ++I)
    {
        const int32 Side=I%4;
        const int32 StreetIndex=Random.RandRange(0,5);
        const float StreetCenter=-6000.0f+StreetIndex*2400.0f;
        const float LaneOffset=Random.FRandRange(300.0f,420.0f);
        TArray<FVector> Route;
        if (Side==0) Route={FVector(-E,StreetCenter+LaneOffset,95),FVector(E,StreetCenter+LaneOffset,95)};
        else if (Side==1) Route={FVector(StreetCenter-LaneOffset,-E,95),FVector(StreetCenter-LaneOffset,E,95)};
        else if (Side==2) Route={FVector(E,StreetCenter-LaneOffset,95),FVector(-E,StreetCenter-LaneOffset,95)};
        else Route={FVector(StreetCenter+LaneOffset,E,95),FVector(StreetCenter+LaneOffset,-E,95)};
        FActorSpawnParameters Params;
        Params.SpawnCollisionHandlingOverride=ESpawnActorCollisionHandlingMethod::AdjustIfPossibleButAlwaysSpawn;
        AUndergroundTrafficVehicle* Car=GetWorld()->SpawnActor<AUndergroundTrafficVehicle>(AUndergroundTrafficVehicle::StaticClass(),Route[0],FRotator::ZeroRotator,Params);
        if (Car) Car->InitializeRoute(Route,Random.FRandRange(420.0f,760.0f));
    }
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
if ($mode -notmatch 'UndergroundTrafficDirector.h') {
    $mode=$mode.Replace('#include "UndergroundCityGenerator.h"','#include "UndergroundCityGenerator.h"'+$nl+'#include "UndergroundTrafficDirector.h"')
    $needle='    GetWorld()->SpawnActor<AUndergroundCityGenerator>(AUndergroundCityGenerator::StaticClass(), FVector::ZeroVector, FRotator::ZeroRotator, P);'
    $mode=$mode.Replace($needle,$needle+$nl+'    GetWorld()->SpawnActor<AUndergroundTrafficDirector>(AUndergroundTrafficDirector::StaticClass(), FVector::ZeroVector, FRotator::ZeroRotator, P);')
    [System.IO.File]::WriteAllText($modePath,$mode,$utf8)
}
Write-Host "UNDERGROUND Module 5 installed: ambient traffic actor and deterministic traffic director."
