# UNDERGROUND UE 5.9 - Module 4: career, economy, garage and race events
$ErrorActionPreference = "Stop"
$root = Join-Path (Get-Location) "UnrealProject"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$files = @{}

$files["Source/UndergroundGame/Public/UndergroundProfileSaveGame.h"] = @'
#pragma once
#include "CoreMinimal.h"
#include "GameFramework/SaveGame.h"
#include "UndergroundProfileSaveGame.generated.h"
UCLASS()
class UNDERGROUNDGAME_API UUndergroundProfileSaveGame : public USaveGame
{
    GENERATED_BODY()
public:
    UPROPERTY(VisibleAnywhere, Category="Profile") int32 Credits = 25000;
    UPROPERTY(VisibleAnywhere, Category="Profile") int32 PlayerLevel = 1;
    UPROPERTY(VisibleAnywhere, Category="Profile") int32 Experience = 0;
    UPROPERTY(VisibleAnywhere, Category="Profile") int32 Reputation = 0;
    UPROPERTY(VisibleAnywhere, Category="Garage") TArray<FName> OwnedVehicles = { FName("starter_coupe") };
    UPROPERTY(VisibleAnywhere, Category="Garage") FName SelectedVehicle = FName("starter_coupe");
};
'@

$files["Source/UndergroundGame/Public/UndergroundCareerSubsystem.h"] = @'
#pragma once
#include "CoreMinimal.h"
#include "Subsystems/GameInstanceSubsystem.h"
#include "UndergroundCareerSubsystem.generated.h"
class UUndergroundProfileSaveGame;
UCLASS()
class UNDERGROUNDGAME_API UUndergroundCareerSubsystem : public UGameInstanceSubsystem
{
    GENERATED_BODY()
public:
    virtual void Initialize(FSubsystemCollectionBase& Collection) override;
    UFUNCTION(BlueprintPure, Category="Career") int32 GetCredits() const;
    UFUNCTION(BlueprintPure, Category="Career") int32 GetLevel() const;
    UFUNCTION(BlueprintPure, Category="Career") int32 GetReputation() const;
    UFUNCTION(BlueprintCallable, Category="Career") bool TrySpendCredits(int32 Amount);
    UFUNCTION(BlueprintCallable, Category="Career") void AddCredits(int32 Amount);
    UFUNCTION(BlueprintCallable, Category="Career") void AddExperience(int32 Amount);
    UFUNCTION(BlueprintCallable, Category="Career") bool OwnsVehicle(FName VehicleId) const;
    UFUNCTION(BlueprintCallable, Category="Career") bool PurchaseVehicle(FName VehicleId, int32 Price);
    UFUNCTION(BlueprintCallable, Category="Career") void SelectVehicle(FName VehicleId);
    UFUNCTION(BlueprintCallable, Category="Career") void SaveProfile();
    UFUNCTION(BlueprintCallable, Category="Career") void LoadProfile();
private:
    UPROPERTY() TObjectPtr<UUndergroundProfileSaveGame> Profile;
    UPROPERTY(EditDefaultsOnly, Category="Career") FString SaveSlot = TEXT("UNDERGROUND_PROFILE");
    int32 UserIndex = 0;
};
'@

$files["Source/UndergroundGame/Private/UndergroundCareerSubsystem.cpp"] = @'
#include "UndergroundCareerSubsystem.h"
#include "UndergroundProfileSaveGame.h"
#include "Kismet/GameplayStatics.h"
void UUndergroundCareerSubsystem::Initialize(FSubsystemCollectionBase& Collection)
{
    Super::Initialize(Collection);
    LoadProfile();
}
int32 UUndergroundCareerSubsystem::GetCredits() const { return Profile ? Profile->Credits : 0; }
int32 UUndergroundCareerSubsystem::GetLevel() const { return Profile ? Profile->PlayerLevel : 1; }
int32 UUndergroundCareerSubsystem::GetReputation() const { return Profile ? Profile->Reputation : 0; }
bool UUndergroundCareerSubsystem::TrySpendCredits(int32 Amount)
{
    if (!Profile || Amount < 0 || Profile->Credits < Amount) return false;
    Profile->Credits -= Amount; SaveProfile(); return true;
}
void UUndergroundCareerSubsystem::AddCredits(int32 Amount)
{
    if (!Profile || Amount <= 0) return;
    Profile->Credits = FMath::Min(MAX_int32 - Amount, Profile->Credits) + Amount;
    SaveProfile();
}
void UUndergroundCareerSubsystem::AddExperience(int32 Amount)
{
    if (!Profile || Amount <= 0) return;
    Profile->Experience += Amount;
    while (Profile->Experience >= Profile->PlayerLevel * 1000)
    {
        Profile->Experience -= Profile->PlayerLevel * 1000;
        ++Profile->PlayerLevel;
        Profile->Reputation += 10;
    }
    SaveProfile();
}
bool UUndergroundCareerSubsystem::OwnsVehicle(FName VehicleId) const
{
    return Profile && Profile->OwnedVehicles.Contains(VehicleId);
}
bool UUndergroundCareerSubsystem::PurchaseVehicle(FName VehicleId, int32 Price)
{
    if (!Profile || VehicleId.IsNone() || OwnsVehicle(VehicleId) || Price < 0 || !TrySpendCredits(Price)) return false;
    Profile->OwnedVehicles.Add(VehicleId);
    SaveProfile();
    return true;
}
void UUndergroundCareerSubsystem::SelectVehicle(FName VehicleId)
{
    if (OwnsVehicle(VehicleId)) { Profile->SelectedVehicle = VehicleId; SaveProfile(); }
}
void UUndergroundCareerSubsystem::SaveProfile()
{
    if (Profile) UGameplayStatics::SaveGameToSlot(Profile, SaveSlot, UserIndex);
}
void UUndergroundCareerSubsystem::LoadProfile()
{
    if (UGameplayStatics::DoesSaveGameExist(SaveSlot, UserIndex))
        Profile = Cast<UUndergroundProfileSaveGame>(UGameplayStatics::LoadGameFromSlot(SaveSlot, UserIndex));
    if (!Profile) Profile = Cast<UUndergroundProfileSaveGame>(UGameplayStatics::CreateSaveGameObject(UUndergroundProfileSaveGame::StaticClass()));
    if (Profile && Profile->OwnedVehicles.IsEmpty()) Profile->OwnedVehicles.Add(FName("starter_coupe"));
    SaveProfile();
}
'@

$files["Source/UndergroundGame/Public/UndergroundGarageComponent.h"] = @'
#pragma once
#include "CoreMinimal.h"
#include "Components/ActorComponent.h"
#include "UndergroundGarageComponent.generated.h"
USTRUCT(BlueprintType)
struct FUndergroundVehicleOffer
{
    GENERATED_BODY()
    UPROPERTY(EditAnywhere, BlueprintReadWrite) FName VehicleId = NAME_None;
    UPROPERTY(EditAnywhere, BlueprintReadWrite) int32 Price = 0;
};
UCLASS(ClassGroup=(Gameplay), meta=(BlueprintSpawnableComponent))
class UNDERGROUNDGAME_API UUndergroundGarageComponent : public UActorComponent
{
    GENERATED_BODY()
public:
    UFUNCTION(BlueprintCallable, Category="Garage") bool BuyVehicle(FName VehicleId, int32 Price);
    UFUNCTION(BlueprintCallable, Category="Garage") bool SelectVehicle(FName VehicleId);
    UFUNCTION(BlueprintPure, Category="Garage") bool OwnsVehicle(FName VehicleId) const;
};
'@

$files["Source/UndergroundGame/Private/UndergroundGarageComponent.cpp"] = @'
#include "UndergroundGarageComponent.h"
#include "UndergroundCareerSubsystem.h"
#include "Engine/GameInstance.h"
UUndergroundCareerSubsystem* GetCareerForGarage(const UObject* Context)
{
    if (!Context || !Context->GetWorld() || !Context->GetWorld()->GetGameInstance()) return nullptr;
    return Context->GetWorld()->GetGameInstance()->GetSubsystem<UUndergroundCareerSubsystem>();
}
bool UUndergroundGarageComponent::BuyVehicle(FName VehicleId, int32 Price)
{
    UUndergroundCareerSubsystem* Career=GetCareerForGarage(this);
    return Career && Career->PurchaseVehicle(VehicleId,Price);
}
bool UUndergroundGarageComponent::SelectVehicle(FName VehicleId)
{
    UUndergroundCareerSubsystem* Career=GetCareerForGarage(this);
    if (!Career || !Career->OwnsVehicle(VehicleId)) return false;
    Career->SelectVehicle(VehicleId); return true;
}
bool UUndergroundGarageComponent::OwnsVehicle(FName VehicleId) const
{
    UUndergroundCareerSubsystem* Career=GetCareerForGarage(this);
    return Career && Career->OwnsVehicle(VehicleId);
}
'@

$files["Source/UndergroundGame/Public/UndergroundRaceEvent.h"] = @'
#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "UndergroundRaceEvent.generated.h"
UCLASS()
class UNDERGROUNDGAME_API AUndergroundRaceEvent : public AActor
{
    GENERATED_BODY()
public:
    AUndergroundRaceEvent();
    UFUNCTION(BlueprintCallable, Category="Race") void StartRace(int32 CheckpointCount, int32 RewardCredits, int32 RewardXP);
    UFUNCTION(BlueprintCallable, Category="Race") bool RegisterCheckpoint(int32 CheckpointIndex);
    UFUNCTION(BlueprintCallable, Category="Race") bool FinishRace();
    UFUNCTION(BlueprintCallable, Category="Race") void CancelRace();
    UFUNCTION(BlueprintPure, Category="Race") int32 GetCurrentCheckpoint() const { return CurrentCheckpoint; }
    UFUNCTION(BlueprintPure, Category="Race") bool IsRaceActive() const { return bRaceActive; }
private:
    UPROPERTY() int32 TotalCheckpoints = 0;
    UPROPERTY() int32 CurrentCheckpoint = 0;
    UPROPERTY() int32 RewardCredits = 0;
    UPROPERTY() int32 RewardXP = 0;
    UPROPERTY() bool bRaceActive = false;
};
'@

$files["Source/UndergroundGame/Private/UndergroundRaceEvent.cpp"] = @'
#include "UndergroundRaceEvent.h"
#include "UndergroundCareerSubsystem.h"
#include "Engine/GameInstance.h"
#include "Engine/World.h"
AUndergroundRaceEvent::AUndergroundRaceEvent() { PrimaryActorTick.bCanEverTick=false; }
void AUndergroundRaceEvent::StartRace(int32 CheckpointCount,int32 Credits,int32 XP)
{
    TotalCheckpoints=FMath::Max(1,CheckpointCount); CurrentCheckpoint=0;
    RewardCredits=FMath::Max(0,Credits); RewardXP=FMath::Max(0,XP); bRaceActive=true;
}
bool AUndergroundRaceEvent::RegisterCheckpoint(int32 CheckpointIndex)
{
    if (!bRaceActive || CheckpointIndex!=CurrentCheckpoint+1 || CheckpointIndex>TotalCheckpoints) return false;
    CurrentCheckpoint=CheckpointIndex; return true;
}
bool AUndergroundRaceEvent::FinishRace()
{
    if (!bRaceActive || CurrentCheckpoint<TotalCheckpoints || !GetWorld() || !GetWorld()->GetGameInstance()) return false;
    UUndergroundCareerSubsystem* Career=GetWorld()->GetGameInstance()->GetSubsystem<UUndergroundCareerSubsystem>();
    if (!Career) return false;
    Career->AddCredits(RewardCredits); Career->AddExperience(RewardXP);
    bRaceActive=false; return true;
}
void AUndergroundRaceEvent::CancelRace() { bRaceActive=false; CurrentCheckpoint=0; }
'@

foreach ($entry in $files.GetEnumerator()) {
    $path=Join-Path $root $entry.Key
    $dir=Split-Path $path -Parent
    if (!(Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    [System.IO.File]::WriteAllText($path,$entry.Value,$utf8)
}
Write-Host "UNDERGROUND Module 4 installed: save profile, career economy, garage ownership and checkpoint race events."
