# UNDERGROUND UE 5.9 - Module 10: playable street circuit and career HUD
$ErrorActionPreference = "Stop"
$root = Join-Path (Get-Location) "UnrealProject"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$nl = [Environment]::NewLine
$files = @{}
$files["Source/UndergroundGame/Public/UndergroundRaceCheckpoint.h"] = @'
#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "UndergroundRaceCheckpoint.generated.h"
class UBoxComponent;
class UStaticMeshComponent;
class AUndergroundRaceEvent;
UCLASS()
class UNDERGROUNDGAME_API AUndergroundRaceCheckpoint : public AActor
{
    GENERATED_BODY()
public:
    AUndergroundRaceCheckpoint();
    void InitializeCheckpoint(AUndergroundRaceEvent* InRace,int32 InIndex);
protected:
    virtual void BeginPlay() override;
private:
    UFUNCTION() void OnCheckpointOverlap(UPrimitiveComponent* OverlappedComponent,AActor* OtherActor,UPrimitiveComponent* OtherComponent,int32 OtherBodyIndex,bool bFromSweep,const FHitResult& SweepResult);
    UPROPERTY(VisibleAnywhere) TObjectPtr<UBoxComponent> Trigger;
    UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Marker;
    UPROPERTY() TWeakObjectPtr<AUndergroundRaceEvent> Race;
    int32 CheckpointIndex=0;
    bool bConsumed=false;
};
'@
$files["Source/UndergroundGame/Private/UndergroundRaceCheckpoint.cpp"] = @'
#include "UndergroundRaceCheckpoint.h"
#include "UndergroundRaceEvent.h"
#include "Components/BoxComponent.h"
#include "Components/StaticMeshComponent.h"
#include "UObject/ConstructorHelpers.h"
#include "GameFramework/Pawn.h"
AUndergroundRaceCheckpoint::AUndergroundRaceCheckpoint()
{
    PrimaryActorTick.bCanEverTick=false;
    Trigger=CreateDefaultSubobject<UBoxComponent>(TEXT("CheckpointTrigger"));
    SetRootComponent(Trigger);
    Trigger->SetBoxExtent(FVector(260.0f,320.0f,220.0f));
    Trigger->SetCollisionEnabled(ECollisionEnabled::QueryOnly);
    Trigger->SetCollisionResponseToAllChannels(ECR_Ignore);
    Trigger->SetCollisionResponseToChannel(ECC_Pawn,ECR_Overlap);
    Trigger->SetCollisionResponseToChannel(ECC_PhysicsBody,ECR_Overlap);
    Trigger->SetGenerateOverlapEvents(true);
    Marker=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("CheckpointMarker"));
    Marker->SetupAttachment(Trigger);
    static ConstructorHelpers::FObjectFinder<UStaticMesh> Cube(TEXT("/Engine/BasicShapes/Cube.Cube"));
    if (Cube.Succeeded()) { Marker->SetStaticMesh(Cube.Object); Marker->SetRelativeScale3D(FVector(0.12f,0.12f,2.2f)); }
    Marker->SetCollisionEnabled(ECollisionEnabled::NoCollision);
}
void AUndergroundRaceCheckpoint::BeginPlay()
{
    Super::BeginPlay();
    Trigger->OnComponentBeginOverlap.AddDynamic(this,&AUndergroundRaceCheckpoint::OnCheckpointOverlap);
}
void AUndergroundRaceCheckpoint::InitializeCheckpoint(AUndergroundRaceEvent* InRace,int32 InIndex)
{
    Race=InRace; CheckpointIndex=InIndex;
}
void AUndergroundRaceCheckpoint::OnCheckpointOverlap(UPrimitiveComponent* OverlappedComponent,AActor* OtherActor,UPrimitiveComponent* OtherComponent,int32 OtherBodyIndex,bool bFromSweep,const FHitResult& SweepResult)
{
    if (bConsumed || !Cast<APawn>(OtherActor) || !Race.IsValid()) return;
    if (Race->RegisterCheckpoint(CheckpointIndex))
    {
        bConsumed=true;
        Marker->SetVisibility(false,true);
        if (Race->GetCurrentCheckpoint()>=Race->GetTotalCheckpoints()) Race->FinishRace();
    }
}
'@
foreach ($entry in $files.GetEnumerator()) {
    $path=Join-Path $root $entry.Key
    $dir=Split-Path $path -Parent
    if (!(Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    [System.IO.File]::WriteAllText($path,$entry.Value,$utf8)
}
$raceHPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundRaceEvent.h"
$raceH=[System.IO.File]::ReadAllText($raceHPath)
if ($raceH -notmatch "GetTotalCheckpoints") {
    $raceH=$raceH.Replace("int32 GetCurrentCheckpoint() const { return CurrentCheckpoint; }","int32 GetCurrentCheckpoint() const { return CurrentCheckpoint; }"+$nl+"    UFUNCTION(BlueprintPure, Category=""Race"") int32 GetTotalCheckpoints() const { return TotalCheckpoints; }")
    [System.IO.File]::WriteAllText($raceHPath,$raceH,$utf8)
}
$modeHPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundGameMode.h"
$modeH=[System.IO.File]::ReadAllText($modeHPath)
if ($modeH -notmatch "GetRaceEvent") {
    $modeH=$modeH.Replace('#include "GameFramework/GameModeBase.h"','#include "GameFramework/GameModeBase.h"'+$nl+'class AUndergroundRaceEvent;')
    $modeH=$modeH.Replace("virtual void BeginPlay() override;","virtual void BeginPlay() override;"+$nl+"    AUndergroundRaceEvent* GetRaceEvent() const { return RaceEvent; }"+$nl+"private:"+$nl+"    UPROPERTY() TObjectPtr<AUndergroundRaceEvent> RaceEvent;")
    [System.IO.File]::WriteAllText($modeHPath,$modeH,$utf8)
}
$modePath=Join-Path $root "Source/UndergroundGame/Private/UndergroundGameMode.cpp"
$mode=[System.IO.File]::ReadAllText($modePath)
if ($mode -notmatch "UndergroundRaceCheckpoint.h") {
    $mode=$mode.Replace('#include "UndergroundPoliceDirector.h"','#include "UndergroundPoliceDirector.h"'+$nl+'#include "UndergroundRaceEvent.h"'+$nl+'#include "UndergroundRaceCheckpoint.h"')
    $needle='    GetWorld()->SpawnActor<AUndergroundPoliceDirector>(AUndergroundPoliceDirector::StaticClass(), FVector::ZeroVector, FRotator::ZeroRotator, P);'
    $addition=@'
    RaceEvent=GetWorld()->SpawnActor<AUndergroundRaceEvent>(AUndergroundRaceEvent::StaticClass(),FVector::ZeroVector,FRotator::ZeroRotator,P);
    if (RaceEvent)
    {
        RaceEvent->StartRace(5,5000,750);
        const FVector Checkpoints[5]={FVector(3500,-1200,120),FVector(6000,-1200,120),FVector(6000,1200,120),FVector(-1200,1200,120),FVector(-1200,-1200,120)};
        for (int32 I=0;I<5;++I)
        {
            AUndergroundRaceCheckpoint* Checkpoint=GetWorld()->SpawnActor<AUndergroundRaceCheckpoint>(AUndergroundRaceCheckpoint::StaticClass(),Checkpoints[I],FRotator::ZeroRotator,P);
            if (Checkpoint) Checkpoint->InitializeCheckpoint(RaceEvent,I+1);
        }
    }
'@
    $mode=$mode.Replace($needle,$needle+$nl+$addition)
    [System.IO.File]::WriteAllText($modePath,$mode,$utf8)
}
$controllerPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundPlayerController.cpp"
$controller=[System.IO.File]::ReadAllText($controllerPath)
$controller=$controller.Replace("FVector(0,0,180)","FVector(0,-1200,180)")
[System.IO.File]::WriteAllText($controllerPath,$controller,$utf8)
$vehicleCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"
$vehicleCpp=[System.IO.File]::ReadAllText($vehicleCppPath)
$vehicleCpp=$vehicleCpp.Replace("FVector(135.0f, -92.0f, -25.0f), FVector(135.0f, 92.0f, -25.0f),","FVector(135.0f, -92.0f, 8.0f), FVector(135.0f, 92.0f, 8.0f),")
$vehicleCpp=$vehicleCpp.Replace("FVector(-135.0f, -92.0f, -25.0f), FVector(-135.0f, 92.0f, -25.0f)","FVector(-135.0f, -92.0f, 8.0f), FVector(-135.0f, 92.0f, 8.0f)")
$vehicleCpp=$vehicleCpp.Replace("R.Roll = WheelSpinAngle;","R.Pitch = WheelSpinAngle;")
[System.IO.File]::WriteAllText($vehicleCppPath,$vehicleCpp,$utf8)
$hudCpp=@'
#include "UndergroundHUD.h"
#include "UndergroundVehiclePawn.h"
#include "UndergroundGameMode.h"
#include "UndergroundRaceEvent.h"
#include "UndergroundCareerSubsystem.h"
#include "Engine/Canvas.h"
#include "GameFramework/PlayerController.h"
#include "Engine/Font.h"
#include "Engine/Engine.h"
#include "Engine/GameInstance.h"
void AUndergroundHUD::DrawHUD()
{
    Super::DrawHUD();
    const AUndergroundVehiclePawn* Car=Cast<AUndergroundVehiclePawn>(GetOwningPlayerController() ? GetOwningPlayerController()->GetPawn() : nullptr);
    if (!Car || !Canvas || !GEngine) return;
    UFont* Font=GEngine->GetLargeFont();
    if (!Font) return;
    const float RPM=Car->GetEngineRPM();
    const float RPMFill=FMath::Clamp(RPM/6800.0f,0.0f,1.0f);
    Canvas->SetDrawColor(FColor(235,245,255));
    Canvas->DrawText(Font,FString::Printf(TEXT("%03.0f KM/H"),Car->GetSpeedKmh()),42.0f,38.0f,0.75f,0.75f);
    const FString Gear=Car->GetCurrentGear()<0?TEXT("R"):FString::FromInt(Car->GetCurrentGear());
    Canvas->DrawText(Font,FString::Printf(TEXT("GEAR %s    RPM %04.0f"),*Gear,RPM),42.0f,88.0f,0.48f,0.48f);
    Canvas->SetDrawColor(FColor(30,45,58,220));
    Canvas->DrawRect(FVector2D(42.0f,126.0f),240.0f,9.0f);
    Canvas->SetDrawColor(FColor(35,205,245,235));
    Canvas->DrawRect(FVector2D(42.0f,126.0f),240.0f*RPMFill,9.0f);
    Canvas->SetDrawColor(FColor(190,205,220));
    Canvas->DrawText(Font,TEXT("UNDERGROUND  |  W/S GAS  A/D STEER  SPACE BRAKE  SHIFT HANDBRAKE  R RESET"),42.0f,148.0f,0.28f,0.28f);
    const AUndergroundGameMode* Mode=GetWorld()?Cast<AUndergroundGameMode>(GetWorld()->GetAuthGameMode()):nullptr;
    if (Mode && Mode->GetRaceEvent())
    {
        const AUndergroundRaceEvent* Race=Mode->GetRaceEvent();
        Canvas->SetDrawColor(FColor(255,210,90));
        Canvas->DrawText(Font,FString::Printf(TEXT("STREET CIRCUIT  %d / %d"),Race->GetCurrentCheckpoint(),Race->GetTotalCheckpoints()),42.0f,182.0f,0.42f,0.42f);
        if (!Race->IsRaceActive() && Race->GetCurrentCheckpoint()>=Race->GetTotalCheckpoints())
            Canvas->DrawText(Font,TEXT("RACE COMPLETE  +$5,000  +750 XP"),42.0f,220.0f,0.38f,0.38f);
    }
    if (GetWorld() && GetWorld()->GetGameInstance())
    {
        const UUndergroundCareerSubsystem* Career=GetWorld()->GetGameInstance()->GetSubsystem<UUndergroundCareerSubsystem>();
        if (Career)
        {
            Canvas->SetDrawColor(FColor(110,235,170));
            Canvas->DrawText(Font,FString::Printf(TEXT("CREDITS  $%d   LEVEL %d   REP %d"),Career->GetCredits(),Career->GetLevel(),Career->GetReputation()),42.0f,252.0f,0.34f,0.34f);
        }
    }
}
'@
[System.IO.File]::WriteAllText((Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"),$hudCpp,$utf8)
Write-Host "UNDERGROUND Module 10 installed: 5 checkpoint street circuit, automatic race rewards and career HUD."
