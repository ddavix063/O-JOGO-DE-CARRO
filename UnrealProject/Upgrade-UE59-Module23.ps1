# UNDERGROUND UE 5.9 - Module 23: optional race venue and AI rivals, preserving the open city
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
    UPROPERTY(VisibleAnywhere) TObjectPtr<UInstancedStaticMeshComponent> Ground;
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
    Ground=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("TrackGround"));
    SetRootComponent(Ground);
    Asphalt=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("TrackAsphalt"));
    Asphalt->SetupAttachment(Ground);
    Barriers=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("TrackBarriers"));
    Barriers->SetupAttachment(Ground);
    Markings=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("TrackMarkings"));
    Markings->SetupAttachment(Ground);
    if(Cube.Succeeded())
    {
        Ground->SetStaticMesh(Cube.Object);
        Asphalt->SetStaticMesh(Cube.Object);
        Barriers->SetStaticMesh(Cube.Object);
        Markings->SetStaticMesh(Cube.Object);
    }
    Ground->SetCollisionProfileName(TEXT("BlockAll"));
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
    Ground->AddInstance(FTransform(FRotator::ZeroRotator,FVector(0,0,-60),FVector(150,100,1.0f)));
    const float Step=2.0f*PI/static_cast<float>(Segments);
    for(int32 I=0;I<Segments;++I)
    {
        const float A0=I*Step,A1=(I+1)*Step,AM=(A0+A1)*0.5f;
        const FVector P0(RadiusX*FMath::Cos(A0),RadiusY*FMath::Sin(A0),-10.0f);
        const FVector P1(RadiusX*FMath::Cos(A1),RadiusY*FMath::Sin(A1),-10.0f);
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
            Markings->AddInstance(FTransform(FRotator(0,Yaw,0),Mid+FVector(0,0,12),FVector(Length/100.0f*0.42f,0.035f,0.018f)));
    }
    // Checkered start/finish stripe across the main straight.
    for(int32 I=0;I<16;++I)
    {
        const float X=-RoadWidth*0.5f+(I+0.5f)*(RoadWidth/16.0f);
        Markings->AddInstance(FTransform(FRotator::ZeroRotator,FVector(X,-RadiusY,2),FVector(0.48f,0.45f,0.025f)));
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
    FVector TrackCenter=FVector::ZeroVector;
    float Phase=0.0f;
    float SpeedScale=1.0f;
    float LaneOffset=0.0f;
    bool bUsesCC0Car=false;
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
    static ConstructorHelpers::FObjectFinder<UStaticMesh> Car(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_Carro.SM_Carro"));
    Body=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("RivalBody"));
    SetRootComponent(Body);
    if(Car.Succeeded()){Body->SetStaticMesh(Car.Object);Body->SetRelativeScale3D(FVector(4.0f));bUsesCC0Car=true;}else if(Cube.Succeeded()){Body->SetStaticMesh(Cube.Object);Body->SetRelativeScale3D(FVector(2.25f,0.92f,0.28f));}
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
        Wheel->SetCollisionEnabled(ECollisionEnabled::NoCollision);
        Wheels.Add(Wheel);
    }
    if(bUsesCC0Car){Cabin->SetVisibility(false,false);for(UStaticMeshComponent* Wheel:Wheels)if(Wheel)Wheel->SetVisibility(false,false);}
}
void AUndergroundAIRival::ConfigureRival(float InPhase,float InSpeedScale,int32 InNumber)
{
    TrackCenter=GetActorLocation();
    Phase=InPhase;
    SpeedScale=InSpeedScale;
    LaneOffset=static_cast<float>((InNumber%3)-1)*360.0f;
    const float VehicleZ=bUsesCC0Car?1.0f:43.0f;
    const FVector Pos=TrackCenter+FVector((5600.0f+LaneOffset)*FMath::Cos(Phase),(3400.0f+LaneOffset)*FMath::Sin(Phase),VehicleZ);
    SetActorLocation(Pos);
}
void AUndergroundAIRival::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    Phase=FMath::Fmod(Phase+DeltaSeconds*0.55f*SpeedScale,2.0f*PI);
    const float VehicleZ=bUsesCC0Car?1.0f:43.0f;
    const FVector Pos=TrackCenter+FVector((5600.0f+LaneOffset)*FMath::Cos(Phase),(3400.0f+LaneOffset)*FMath::Sin(Phase),VehicleZ);
    const FVector Tangent(-5600.0f*FMath::Sin(Phase),3400.0f*FMath::Cos(Phase),0.0f);
    SetActorLocationAndRotation(Pos,Tangent.Rotation());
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
$mode=$mode.Replace('#include "UndergroundCityGenerator.h"','#include "UndergroundRaceTrack.h"'+$nl+'#include "UndergroundAIRival.h"')
$mode=[regex]::Replace($mode,'(?m)^\s*GetWorld\(\)->SpawnActor<AUnderground(?:CityGenerator|TrafficDirector|DayNightCycle|PoliceDirector|DeliveryMission)>.*;\r?\n','')
$trackSpawn='    GetWorld()->SpawnActor<AUndergroundRaceTrack>(AUndergroundRaceTrack::StaticClass(),FVector::ZeroVector,FRotator::ZeroRotator,P);'
if($mode -notmatch 'SpawnActor<AUndergroundRaceTrack>'){
    $needle='    P.SpawnCollisionHandlingOverride = ESpawnActorCollisionHandlingMethod::AlwaysSpawn;'
    $mode=$mode.Replace($needle,$needle+$nl+$trackSpawn+$nl+'    for(int32 I=0;I<5;++I){AUndergroundAIRival* Rival=GetWorld()->SpawnActor<AUndergroundAIRival>(AUndergroundAIRival::StaticClass(),FVector::ZeroVector,FRotator::ZeroRotator,P);if(Rival)Rival->ConfigureRival(4.62f+I*0.035f,0.92f+I*0.035f,I+1);}')
}
if($mode -notmatch 'SpawnActor<AUndergroundAIRival>'){
    $mode=$mode.Replace($trackSpawn,$trackSpawn+$nl+'    for(int32 I=0;I<5;++I){AUndergroundAIRival* Rival=GetWorld()->SpawnActor<AUndergroundAIRival>(AUndergroundAIRival::StaticClass(),FVector::ZeroVector,FRotator::ZeroRotator,P);if(Rival)Rival->ConfigureRival(4.62f+I*0.035f,0.92f+I*0.035f,I+1);}')
}
$mode=$mode.Replace('FVector(3500,-1200,120),FVector(6000,-1200,120),FVector(6000,1200,120),FVector(-1200,1200,120),FVector(-1200,-1200,120)','FVector(3000,-2900,120),FVector(5400,0,120),FVector(0,3200,120),FVector(-5400,0,120),FVector(-3000,-2900,120)')
$modeLines=$mode -split '\r?\n'
$modeLines=$modeLines | Where-Object { $_ -notmatch 'SpawnActor<AUnderground(?:CityGenerator|TrafficDirector|DayNightCycle|PoliceDirector|DeliveryMission)>' }
$mode=$modeLines -join $nl
if($mode -notmatch 'SpawnActor<AUndergroundRaceTrack>' -or $mode -notmatch 'SpawnActor<AUndergroundAIRival>' -or $mode -match 'SpawnActor<AUnderground(?:CityGenerator|TrafficDirector|DayNightCycle|PoliceDirector|DeliveryMission)>'){throw "Circuit-only game mode generation failed"}
[System.IO.File]::WriteAllText($modePath,$mode,$utf8)
$controllerPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundPlayerController.cpp"
$controller=[System.IO.File]::ReadAllText($controllerPath)
$controller=$controller.Replace('FVector(0,-1200,180), FRotator::ZeroRotator','FVector(0,-3400,180), FRotator(0,0,0)')
$controller=$controller.Replace('FVector(0,-1550,180), FRotator::ZeroRotator','FVector(0,-3400,180), FRotator(0,0,0)')
[System.IO.File]::WriteAllText($controllerPath,$controller,$utf8)
$vehiclePath=Join-Path $root "Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"
$vehicle=[System.IO.File]::ReadAllText($vehiclePath)
foreach($old in @('FVector(3600.0f,0.0f,0.0f)','FVector(4800.0f,0.0f,0.0f)','FVector(15000.0f,-2500.0f,0.0f)')){$vehicle=$vehicle.Replace($old,'FVector(0.0f,-2550.0f,0.0f)')}
$vehicle=$vehicle.Replace('return FVector::Dist2D(Location,FVector(0.0f,-2550.0f,0.0f))<=850.0f || FVector::Dist2D(Location,FVector(0.0f,-2550.0f,0.0f))<=1000.0f;','return FVector::Dist2D(Location,FVector(0.0f,-2550.0f,0.0f))<=1000.0f;')
[System.IO.File]::WriteAllText($vehiclePath,$vehicle,$utf8)
$rivalPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundAIRival.cpp"
$rival=[System.IO.File]::ReadAllText($rivalPath)
$rival=$rival.Replace('DeltaSeconds*0.55f*SpeedScale','DeltaSeconds*0.82f*SpeedScale')
$rival=$rival.Replace('0.35f+I*0.32f','4.62f+I*0.035f')
[System.IO.File]::WriteAllText($rivalPath,$rival,$utf8)
Write-Host "UNDERGROUND Module 23 installed: one closed asphalt circuit, five AI rivals and no city actors."
