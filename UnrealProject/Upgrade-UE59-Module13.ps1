# UNDERGROUND UE 5.9 - Module 13: playable delivery route
$ErrorActionPreference = "Stop"
$root = Join-Path (Get-Location) "UnrealProject"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$files = @{}
$files["Source/UndergroundGame/Public/UndergroundDeliveryMission.h"] = @'
#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "UndergroundDeliveryMission.generated.h"
class UStaticMeshComponent;
class USceneComponent;
UENUM(BlueprintType)
enum class EUndergroundDeliveryState : uint8 { WaitingForPickup, CarryingPackage, Delivered };
UCLASS()
class UNDERGROUNDGAME_API AUndergroundDeliveryMission : public AActor
{
    GENERATED_BODY()
public:
    AUndergroundDeliveryMission();
    virtual void Tick(float DeltaSeconds) override;
    UFUNCTION(BlueprintPure, Category="Jobs") EUndergroundDeliveryState GetDeliveryState() const { return State; }
    UFUNCTION(BlueprintPure, Category="Jobs") float GetDistanceToObjective() const;
private:
    void UpdateObjectiveVisuals();
    UPROPERTY(VisibleAnywhere) TObjectPtr<USceneComponent> SceneRoot;
    UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> PickupMarker;
    UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> DropoffMarker;
    UPROPERTY() EUndergroundDeliveryState State=EUndergroundDeliveryState::WaitingForPickup;
    UPROPERTY(EditAnywhere, Category="Jobs") FVector PickupLocation=FVector(700,500,100);
    UPROPERTY(EditAnywhere, Category="Jobs") FVector DropoffLocation=FVector(5200,-3600,100);
    UPROPERTY(EditAnywhere, Category="Jobs") float InteractionRadius=420.0f;
    UPROPERTY(EditAnywhere, Category="Jobs") int32 CreditReward=1800;
    UPROPERTY(EditAnywhere, Category="Jobs") int32 XPReward=220;
};
'@
$files["Source/UndergroundGame/Private/UndergroundDeliveryMission.cpp"] = @'
#include "UndergroundDeliveryMission.h"
#include "Components/StaticMeshComponent.h"
#include "Components/SceneComponent.h"
#include "Components/SceneComponent.h"
#include "Engine/World.h"
#include "GameFramework/Pawn.h"
#include "Engine/GameInstance.h"
#include "UndergroundCareerSubsystem.h"
#include "UObject/ConstructorHelpers.h"
AUndergroundDeliveryMission::AUndergroundDeliveryMission()
{
    PrimaryActorTick.bCanEverTick=true;
    static ConstructorHelpers::FObjectFinder<UStaticMesh> Cube(TEXT("/Engine/BasicShapes/Cube.Cube"));
    SceneRoot=CreateDefaultSubobject<USceneComponent>(TEXT("SceneRoot"));
    SetRootComponent(SceneRoot);
    PickupMarker=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("PickupMarker"));
    PickupMarker->SetupAttachment(SceneRoot);
    DropoffMarker=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("DropoffMarker"));
    DropoffMarker->SetupAttachment(SceneRoot);
    if (Cube.Succeeded()) { PickupMarker->SetStaticMesh(Cube.Object); DropoffMarker->SetStaticMesh(Cube.Object); }
    PickupMarker->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    DropoffMarker->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    PickupMarker->SetRelativeScale3D(FVector(2.8f,2.8f,0.12f));
    DropoffMarker->SetRelativeScale3D(FVector(3.2f,3.2f,0.12f));
    PickupMarker->SetRelativeLocation(PickupLocation);
    DropoffMarker->SetRelativeLocation(DropoffLocation);
    DropoffMarker->SetVisibility(false,true);
}
void AUndergroundDeliveryMission::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    if (!GetWorld()) return;
    APlayerController* PC=GetWorld()->GetFirstPlayerController();
    APawn* Player=PC?PC->GetPawn():nullptr;
    if (!Player) return;
    const FVector Objective=(State==EUndergroundDeliveryState::WaitingForPickup)?PickupLocation:DropoffLocation;
    if (FVector::Dist2D(Player->GetActorLocation(),Objective)>InteractionRadius) return;
    if (State==EUndergroundDeliveryState::WaitingForPickup)
    {
        State=EUndergroundDeliveryState::CarryingPackage;
        PickupMarker->SetVisibility(false,true);
        DropoffMarker->SetVisibility(true,true);
    }
    else if (State==EUndergroundDeliveryState::CarryingPackage)
    {
        if (UGameInstance* GI=GetWorld()->GetGameInstance())
            if (UUndergroundCareerSubsystem* Career=GI->GetSubsystem<UUndergroundCareerSubsystem>())
            { Career->AddCredits(CreditReward); Career->AddExperience(XPReward); }
        State=EUndergroundDeliveryState::Delivered;
        DropoffMarker->SetVisibility(false,true);
        SetActorTickEnabled(false);
    }
}
float AUndergroundDeliveryMission::GetDistanceToObjective() const
{
    if (!GetWorld()) return -1.0f;
    APlayerController* PC=GetWorld()->GetFirstPlayerController();
    APawn* Player=PC?PC->GetPawn():nullptr;
    if (!Player || State==EUndergroundDeliveryState::Delivered) return -1.0f;
    const FVector Objective=State==EUndergroundDeliveryState::WaitingForPickup?PickupLocation:DropoffLocation;
    return FVector::Dist2D(Player->GetActorLocation(),Objective);
}
void AUndergroundDeliveryMission::UpdateObjectiveVisuals()
{
    PickupMarker->SetVisibility(State==EUndergroundDeliveryState::WaitingForPickup,true);
    DropoffMarker->SetVisibility(State==EUndergroundDeliveryState::CarryingPackage,true);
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
if ($mode -notmatch 'UndergroundDeliveryMission.h') {
    $mode=$mode.Replace('#include "UndergroundCityGenerator.h"','#include "UndergroundCityGenerator.h"'+[Environment]::NewLine+'#include "UndergroundDeliveryMission.h"')
    $needle='    GetWorld()->SpawnActor<AUndergroundCityGenerator>(AUndergroundCityGenerator::StaticClass(), FVector::ZeroVector, FRotator::ZeroRotator, P);'
    $mode=$mode.Replace($needle,$needle+[Environment]::NewLine+'    GetWorld()->SpawnActor<AUndergroundDeliveryMission>(AUndergroundDeliveryMission::StaticClass(), FVector::ZeroVector, FRotator::ZeroRotator, P);')
    [System.IO.File]::WriteAllText($modePath,$mode,$utf8)
}
$hudPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"
$hud=[System.IO.File]::ReadAllText($hudPath)
if ($hud -notmatch 'UndergroundDeliveryMission.h') {
    $hud=$hud.Replace('#include "UndergroundVehiclePawn.h"','#include "UndergroundVehiclePawn.h"'+[Environment]::NewLine+'#include "UndergroundDeliveryMission.h"'+[Environment]::NewLine+'#include "EngineUtils.h"')
    $insert=@'
    for (TActorIterator<AUndergroundDeliveryMission> It(GetWorld()); It; ++It)
    {
        const EUndergroundDeliveryState State=It->GetDeliveryState();
        const TCHAR* Stage=State==EUndergroundDeliveryState::WaitingForPickup?TEXT("PICKUP"):State==EUndergroundDeliveryState::CarryingPackage?TEXT("DROP-OFF"):TEXT("COMPLETED");
        const float Distance=FMath::Max(0.0f,It->GetDistanceToObjective())/100.0f;
        Canvas->SetDrawColor(FColor(255,195,65));
        Canvas->DrawText(Font,FString::Printf(TEXT("DELIVERY  %s  |  %0.0f M"),Stage,Distance),42.0f,350.0f,0.34f,0.34f);
        break;
    }
'@
    $close=$hud.LastIndexOf("}")
    if ($close -lt 0) { throw "Could not locate HUD DrawHUD closing brace" }
    $hud=$hud.Insert($close,$insert+[Environment]::NewLine)
    [System.IO.File]::WriteAllText($hudPath,$hud,$utf8)
}
Write-Host "UNDERGROUND Module 13 installed: pickup and drop-off mission, HUD objective and career rewards."
