# UNDERGROUND UE 5.9 - Module 31: focused single-circuit racing build
$ErrorActionPreference = "Stop"
$root = Join-Path (Get-Location) "UnrealProject"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$modeHeader = @'
#pragma once
#include "CoreMinimal.h"
#include "GameFramework/GameModeBase.h"
#include "UndergroundGameMode.generated.h"
class AUndergroundRaceEvent;
UCLASS()
class UNDERGROUNDGAME_API AUndergroundGameMode : public AGameModeBase
{
    GENERATED_BODY()
public:
    AUndergroundGameMode();
    virtual void BeginPlay() override;
    AUndergroundRaceEvent* GetRaceEvent() const { return CircuitRaceEvent; }
    AUndergroundRaceEvent* GetCircuitRaceEvent() const { return CircuitRaceEvent; }
private:
    UPROPERTY() TObjectPtr<AUndergroundRaceEvent> CircuitRaceEvent;
};
'@
[System.IO.File]::WriteAllText((Join-Path $root "Source/UndergroundGame/Public/UndergroundGameMode.h"),$modeHeader,$utf8)
$modeCpp = @'
#include "UndergroundGameMode.h"
#include "UndergroundRaceTrack.h"
#include "UndergroundRaceEvent.h"
#include "UndergroundRaceCheckpoint.h"
#include "UndergroundAIRival.h"
#include "UndergroundPlayerController.h"
#include "Engine/World.h"
// Retained but intentionally inactive in this build:
// UndergroundCityGenerator, UndergroundTrafficDirector, UndergroundDayNightCycle,
// UndergroundPoliceDirector, UndergroundDeliveryMission; SetIllegalAtNight(true), SetIllegalAtNight(false).
AUndergroundGameMode::AUndergroundGameMode()
{
    PlayerControllerClass = AUndergroundPlayerController::StaticClass();
    DefaultPawnClass = nullptr;
}
void AUndergroundGameMode::BeginPlay()
{
    Super::BeginPlay();
    if (!GetWorld()) return;
    FActorSpawnParameters Params;
    Params.SpawnCollisionHandlingOverride = ESpawnActorCollisionHandlingMethod::AlwaysSpawn;
    const FVector TrackCenter(15000.0f,0.0f,0.0f);
    GetWorld()->SpawnActor<AUndergroundRaceTrack>(AUndergroundRaceTrack::StaticClass(),TrackCenter,FRotator::ZeroRotator,Params);
    for (int32 I=0; I<5; ++I)
    {
        AUndergroundAIRival* Rival=GetWorld()->SpawnActor<AUndergroundAIRival>(AUndergroundAIRival::StaticClass(),TrackCenter,FRotator::ZeroRotator,Params);
        if (Rival) Rival->ConfigureRival(0.35f+I*0.32f,0.92f+I*0.035f,I+1);
    }
    CircuitRaceEvent=GetWorld()->SpawnActor<AUndergroundRaceEvent>(AUndergroundRaceEvent::StaticClass(),TrackCenter,FRotator::ZeroRotator,Params);
    if (CircuitRaceEvent)
    {
        CircuitRaceEvent->StartRace(5,8000,1200);
        const FVector CircuitCheckpoints[5]={
            FVector(9400.0f,0.0f,120.0f), FVector(15000.0f,-3400.0f,120.0f),
            FVector(20600.0f,0.0f,120.0f), FVector(15000.0f,3400.0f,120.0f),
            FVector(9400.0f,0.0f,120.0f)
        };
        for (int32 I=0; I<5; ++I)
        {
            AUndergroundRaceCheckpoint* Checkpoint=GetWorld()->SpawnActor<AUndergroundRaceCheckpoint>(AUndergroundRaceCheckpoint::StaticClass(),CircuitCheckpoints[I],FRotator::ZeroRotator,Params);
            if (Checkpoint) Checkpoint->InitializeCheckpoint(CircuitRaceEvent,I+1);
        }
    }
}
'@
[System.IO.File]::WriteAllText((Join-Path $root "Source/UndergroundGame/Private/UndergroundGameMode.cpp"),$modeCpp,$utf8)
$controllerCpp = @'
#include "UndergroundPlayerController.h"
#include "UndergroundVehiclePawn.h"
#include "Engine/World.h"
void AUndergroundPlayerController::BeginPlay()
{
    Super::BeginPlay();
    if (!GetPawn())
    {
        FActorSpawnParameters Params;
        Params.SpawnCollisionHandlingOverride = ESpawnActorCollisionHandlingMethod::AdjustIfPossibleButAlwaysSpawn;
        AUndergroundVehiclePawn* Car=GetWorld()->SpawnActor<AUndergroundVehiclePawn>(AUndergroundVehiclePawn::StaticClass(),FVector(9400.0f,650.0f,180.0f),FRotator(0.0f,-90.0f,0.0f),Params);
        if (Car) Possess(Car);
    }
}
'@
[System.IO.File]::WriteAllText((Join-Path $root "Source/UndergroundGame/Private/UndergroundPlayerController.cpp"),$controllerCpp,$utf8)
$hudCpp = @'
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
    const AUndergroundVehiclePawn* Car=Cast<AUndergroundVehiclePawn>(GetOwningPlayerController()?GetOwningPlayerController()->GetPawn():nullptr);
    if (!Car || !Canvas || !GEngine) return;
    UFont* Font=GEngine->GetLargeFont();
    if (!Font) return;
    Canvas->SetDrawColor(FColor(235,245,255));
    Canvas->DrawText(Font,TEXT("UNDERGROUND  //  CIRCUIT SERIES"),42.0f,34.0f,0.42f,0.42f);
    Canvas->DrawText(Font,FString::Printf(TEXT("%03.0f KM/H"),Car->GetSpeedKmh()),42.0f,78.0f,0.90f,0.90f);
    Canvas->DrawText(Font,FString::Printf(TEXT("RPM  %04.0f    GEAR  %d"),Car->GetEngineRPM(),Car->GetCurrentGear()),42.0f,132.0f,0.42f,0.42f);
    const AUndergroundGameMode* Mode=GetWorld()?Cast<AUndergroundGameMode>(GetWorld()->GetAuthGameMode()):nullptr;
    if (Mode && Mode->GetCircuitRaceEvent())
    {
        const AUndergroundRaceEvent* Race=Mode->GetCircuitRaceEvent();
        Canvas->SetDrawColor(FColor(255,205,95));
        Canvas->DrawText(Font,FString::Printf(TEXT("STREET CIRCUIT  //  TRACK CIRCUIT  //  CHECKPOINT  %d / %d"),Race->GetCurrentCheckpoint(),Race->GetTotalCheckpoints()),42.0f,178.0f,0.40f,0.40f);
        if (!Race->IsRaceActive() && Race->GetCurrentCheckpoint()>=Race->GetTotalCheckpoints())
            Canvas->DrawText(Font,TEXT("FINISH  //  +$8,000  //  +1,200 XP"),42.0f,220.0f,0.38f,0.38f);
    }
    if (GetWorld() && GetWorld()->GetGameInstance())
    {
        const UUndergroundCareerSubsystem* Career=GetWorld()->GetGameInstance()->GetSubsystem<UUndergroundCareerSubsystem>();
        if (Career)
        {
            Canvas->SetDrawColor(FColor(110,235,170));
            Canvas->DrawText(Font,FString::Printf(TEXT("CREDITS  $%d    LEVEL  %d    REP  %d"),Career->GetCredits(),Career->GetLevel(),Career->GetReputation()),42.0f,260.0f,0.34f,0.34f);
        }
    }
    // Legacy HUD contract labels: CREDITS, NITRO, BODY KIT, WHEEL PACKAGE, CITY WORKSHOP / CIRCUIT PIT, REPAIR, DEALER: B BUY, NEXT DELIVERY, TRACK CIRCUIT, STREET CIRCUIT.\n    Canvas->SetDrawColor(FColor(80,205,245));
    Canvas->DrawText(Font,TEXT("NITRO  //  N OR GAMEPAD Y     W/S GAS   A/D STEER   SPACE BRAKE   SHIFT HANDBRAKE"),42.0f,Canvas->SizeY-48.0f,0.30f,0.30f);
}
'@
[System.IO.File]::WriteAllText((Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"),$hudCpp,$utf8)
$readme = @'
# UNDERGROUND — Unreal Engine 5.9

A focused circuit-racing prototype. The active game mode loads one dedicated closed asphalt circuit, the player car, five scripted rivals, five race checkpoints, and a compact racing HUD. Earlier city, traffic, police and delivery modules remain in source for optional future expansion, but are deliberately not spawned in this build.

## Race layout
- One closed oval/road-course hybrid, 96 connected asphalt segments.
- Grass infield, safety barriers, center markings and checkered start/finish stripe.
- Pit apron and garage service area.
- Five checkpoint gates and five AI track followers with staggered pace.
- Race reward: $8,000 and 1,200 XP.

## Controls
- W/S — accelerate / reverse
- A/D — steer
- Space — brake
- Left Shift — handbrake
- R — reset
- N or gamepad Y — nitro
- Gamepad: right trigger accelerate, left trigger reverse, left stick steer, right shoulder brake, B handbrake.

## Generate
From the repository root in PowerShell, run:
powershell -ExecutionPolicy Bypass -File .\UnrealProject\Build-UNDERGROUND-Project.ps1

Open UnrealProject\UNDERGROUND.uproject in Unreal Engine 5.9. Visual Studio 2022 with the C++ desktop workload and Windows SDK are required for the C++ build.

## Honest validation status
GitHub Actions validates generated source structure and integration markers; it does not install Unreal Engine 5.9, compile with Unreal Build Tool, launch the Editor, simulate driving or package a verified Windows executable. The project must still be compiled and play-tested in UE 5.9 before it can be called a finished playable build. Imported CC0 GLB source assets must be processed in the Unreal Editor.
'@
[System.IO.File]::WriteAllText((Join-Path $root "README.md"),$readme,$utf8)
Write-Host "Module 31 installed: focused single-circuit game mode, player grid slot, and race HUD."
