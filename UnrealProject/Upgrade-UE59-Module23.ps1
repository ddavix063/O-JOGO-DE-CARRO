# UNDERGROUND UE 5.9 - Module 23: closed circuit, racing line and AI rivals
$ErrorActionPreference="Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$nl=[Environment]::NewLine
$files=@{}
$files["Source/UndergroundGame/Public/UndergroundRaceTrack.h"]=@'
#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "UndergroundRaceTrack.generated.h"
class UInstancedStaticMeshComponent;
UCLASS()
class UNDERGROUNDGAME_API AUndergroundRaceTrack : public AActor
{
    GENERATED_BODY()
public:
    AUndergroundRaceTrack();
protected:
    virtual void BeginPlay() override;
private:
    UPROPERTY(VisibleAnywhere) TObjectPtr<UInstancedStaticMeshComponent> Asphalt;
    UPROPERTY(VisibleAnywhere) TObjectPtr<UInstancedStaticMeshComponent> Barriers;
    UPROPERTY(VisibleAnywhere) TObjectPtr<UInstancedStaticMeshComponent> Markings;
    void BuildTrack();
};
'@
$files["Source/UndergroundGame/Private/UndergroundRaceTrack.cpp"]=@'
#include "UndergroundRaceTrack.h"
#include "Components/InstancedStaticMeshComponent.h"
#include "UObject/ConstructorHelpers.h"
AUndergroundRaceTrack::AUndergroundRaceTrack()
{
    PrimaryActorTick.bCanEverTick=false;
    static ConstructorHelpers::FObjectFinder<UStaticMesh> Cube(TEXT("/Engine/BasicShapes/Cube.Cube"));
    Asphalt=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("Asphalt"));
    SetRootComponent(Asphalt);
    Barriers=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("Barriers"));
    Barriers->SetupAttachment(Asphalt);
    Markings=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("Markings"));
    Markings->SetupAttachment(Asphalt);
    if(Cube.Succeeded()){Asphalt->SetStaticMesh(Cube.Object);Barriers->SetStaticMesh(Cube.Object);Markings->SetStaticMesh(Cube.Object);}
    Asphalt->SetCollisionProfileName(TEXT("BlockAll"));
    Barriers->SetCollisionProfileName(TEXT("BlockAll"));
    Markings->SetCollisionEnabled(ECollisionEnabled::NoCollision);
}
void AUndergroundRaceTrack::BeginPlay(){Super::BeginPlay();BuildTrack();}
void AUndergroundRaceTrack::BuildTrack()
{
    constexpr int32 Segments=96;
    constexpr float RadiusX=5600.0f,RadiusY=3400.0f;
    constexpr float RoadWidth=1600.0f;
    const float Step=2.0f*PI/static_cast<float>(Segments);
    for(int32 I=0;I<Segments;++I)
    {
        const float A0=I*Step,A1=(I+1)*Step,AM=(A0+A1)*0.5f;
        const FVector P0(RadiusX*FMath::Cos(A0),RadiusY*FMath::Sin(A0),-60.0f);
        const FVector P1(RadiusX*FMath::Cos(A1),RadiusY*FMath::Sin(A1),-60.0f);
        const FVector Mid=(P0+P1)*0.5f;
        const float Length=FVector::Dist2D(P0,P1);
        const float Yaw=FMath::RadiansToDegrees(FMath::Atan2(P1.Y-P0.Y,P1.X-P0.X));
        Asphalt->AddInstance(FTransform(FRotator(0,Yaw,0),Mid,FVector(Length/100.0f+0.12f,RoadWidth/100.0f,0.22f)));
        const FVector Normal(FMath::Cos(AM),FMath::Sin(AM),0);
        for(int32 Side : {-1,1})
        {
            const FVector Edge=Mid+Normal*(Side*(RoadWidth*0.5f+65.0f));
            Barriers->AddInstance(FTransform(FRotator(0,Yaw,0),Edge+FVector(0,0,75),FVector(Length/100.0f+0.12f,0.28f,1.5f)));
        }
        if(I%2==0)
        {
            Markings->AddInstance(FTransform(FRotator(0,Yaw,0),Mid+FVector(0,0,54),FVector(Length/100.0f*0.42f,0.035f,0.018f)));
        }
    }
    // Start/finish stripe across the full track.
    for(int32 I=0;I<16;++I)
    {
        const float Y=-RoadWidth*0.5f+(I+0.5f)*(RoadWidth/16.0f);
        const float Z=54.0f;
        Markings->AddInstance(FTransform(FRotator::ZeroRotator,FVector(0,-RadiusY+Y,Z),FVector(0.45f,0.48f,0.025f)));
    }
}
'@
$files["Source/UndergroundGame/Public/UndergroundAIRival.h"]=@'
#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "UndergroundAIRival.generated.h"
class UStaticMeshComponent;
UCLASS()
class UNDERGROUNDGAME_API AUndergroundAIRival : public AActor
{
    GENERATED_BODY()
public:
    AUndergroundAIRival();
    virtual void Tick(float DeltaSeconds) override;
    void ConfigureRival(float InPhase,float InSpeedScale,int32 InNumber);
private:
    UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Body;
    UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Cabin;
    UPROPERTY(VisibleAnywhere) TArray<TObjectPtr<UStaticMeshComponent>> Wheels;
    UPROPERTY() TArray<FVector> Route;
    int32 TargetIndex=1;
    float CruiseSpeed=700.0f;
    float LaneOffset=0.0f;
};
'@
$files["Source/UndergroundGame/Private/UndergroundAIRival.cpp"]=@'
#include "UndergroundAIRival.h"
#include "Components/StaticMeshComponent.h"
#include "UObject/ConstructorHelpers.h"
AUndergroundAIRival::AUndergroundAIRival()
{
    PrimaryActorTick.bCanEverTick=true;
    static ConstructorHelpers::FObjectFinder<UStaticMesh> Cube(TEXT("/Engine/BasicShapes/Cube.Cube"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> Cylinder(TEXT("/Engine/BasicShapes/Cylinder.Cylinder"));
    Body=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("RivalBody"));
    SetRootComponent(Body);
    if(Cube.Succeeded()){Body->SetStaticMesh(Cube.Object);Body->SetRelativeScale3D(FVector(2.25f,0.92f,0.28f));}
    Body->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    Cabin=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("RivalCabin"));
    Cabin->SetupAttachment(Body);
    if(Cube.Succeeded()){Cabin->SetStaticMesh(Cube.Object);Cabin->SetRelativeLocation(FVector(-12,0,47));Cabin->SetRelativeScale3D(FVector(0.92f,0.76f,0.4f));}
    Cabin->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    const FVector WheelPositions[4]={FVector(135,-92,-25),FVector(135,92,-25),FVector(-135,-92,-25),FVector(-135,92,-25)};
    for(int32 I=0;I<4;++I)
    {
        UStaticMeshComponent* Wheel=CreateDefaultSubobject<UStaticMeshComponent>(*FString::Printf(TEXT("RivalWheel%d"),I));
        Wheel->SetupAttachment(Body);
        if(Cylinder.Succeeded()){Wheel->SetStaticMesh(Cylinder.Object);Wheel->SetRelativeLocation(WheelPositions[I]);Wheel->SetRelativeRotation(FRotator(0,0,90));Wheel->SetRelativeScale3D(FVector(0.36f,0.18f,0.36f));}
        Wheel->SetCollisionEnabled(ECollisionEnabled::NoCollision);Wheels.Add(Wheel);
    }
}
void AUndergroundAIRival::ConfigureRival(float InPhase,float InSpeedScale,int32 InNumber)
{
    LaneOffset=160.0f+static_cast<float>(InNumber%3)*190.0f;
    const float L=LaneOffset;
    Route={
        FVector(3500.0f,-1200.0f+L,50.0f),
        FVector(6000.0f-L,-1200.0f+L,50.0f),
        FVector(6000.0f-L,1200.0f-L,50.0f),
        FVector(-1200.0f+L,1200.0f-L,50.0f),
        FVector(-1200.0f+L,-1200.0f+L,50.0f)
    };
    CruiseSpeed=FMath::Clamp(700.0f*InSpeedScale,500.0f,950.0f);
    TargetIndex=FMath::Clamp(InNumber,0,Route.Num()-1);
    if(Route.Num()>0) SetActorLocation(Route[TargetIndex]);
}
void AUndergroundAIRival::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    if(Route.Num()<2) return;
    if(FVector::DistSquared2D(GetActorLocation(),Route[TargetIndex])<FMath::Square(220.0f))
        TargetIndex=(TargetIndex+1)%Route.Num();
    const FVector Direction=(Route[TargetIndex]-GetActorLocation()).GetSafeNormal2D();
    SetActorLocation(GetActorLocation()+Direction*CruiseSpeed*DeltaSeconds);
    if(!Direction.IsNearlyZero())
        SetActorRotation(FMath::RInterpTo(GetActorRotation(),Direction.Rotation(),DeltaSeconds,4.0f));
}
'@
foreach($entry in $files.GetEnumerator()){
    $path=Join-Path $root $entry.Key
    $dir=Split-Path $path -Parent
    if(!(Test-Path $dir)){New-Item -ItemType Directory -Path $dir -Force|Out-Null}
    [System.IO.File]::WriteAllText($path,$entry.Value,$utf8)
}
$modePath=Join-Path $root "Source/UndergroundGame/Private/UndergroundGameMode.cpp"
$mode=[System.IO.File]::ReadAllText($modePath)
if($mode -notmatch "UndergroundAIRival.h"){
    $mode=$mode.Replace('#include "UndergroundCityGenerator.h"','#include "UndergroundCityGenerator.h"'+$nl+'#include "UndergroundAIRival.h"')
    $needle='            if (Checkpoint) Checkpoint->InitializeCheckpoint(RaceEvent,I+1);'
    $rivals='        for(int32 I=0;I<5;++I){AUndergroundAIRival* Rival=GetWorld()->SpawnActor<AUndergroundAIRival>(AUndergroundAIRival::StaticClass(),FVector::ZeroVector,FRotator::ZeroRotator,P);if(Rival)Rival->ConfigureRival(0.0f,0.92f+I*0.035f,I);}'
    $mode=$mode.Replace($needle,$needle+$nl+$rivals)
    [System.IO.File]::WriteAllText($modePath,$mode,$utf8)
}
$controllerPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundPlayerController.cpp"
$controller=[System.IO.File]::ReadAllText($controllerPath)
$controller=$controller.Replace('FVector(0,-1200,180), FRotator::ZeroRotator','FVector(0,-3400,180), FRotator(0,0,0)')
[System.IO.File]::WriteAllText($controllerPath,$controller,$utf8)
Write-Host "UNDERGROUND Module 23 installed: closed asphalt circuit, barriers, start stripe and five AI rivals."
