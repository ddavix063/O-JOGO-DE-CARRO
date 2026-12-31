# UNDERGROUND UE 5.9 - Module 7: delivery jobs and timed contracts
$ErrorActionPreference = "Stop"
$root = Join-Path (Get-Location) "UnrealProject"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$files = @{}
$files["Source/UndergroundGame/Public/UndergroundDeliveryJob.h"] = @'
#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "UndergroundDeliveryJob.generated.h"
UENUM(BlueprintType)
enum class EUndergroundJobState : uint8
{
    Available,
    Active,
    Completed,
    Failed
};
UCLASS()
class UNDERGROUNDGAME_API AUndergroundDeliveryJob : public AActor
{
    GENERATED_BODY()
public:
    AUndergroundDeliveryJob();
    virtual void Tick(float DeltaSeconds) override;
    UFUNCTION(BlueprintCallable, Category="Jobs") bool StartDelivery(int32 CreditReward, int32 XPReward, float TimeLimitSeconds);
    UFUNCTION(BlueprintCallable, Category="Jobs") bool CompleteDelivery();
    UFUNCTION(BlueprintCallable, Category="Jobs") void FailDelivery();
    UFUNCTION(BlueprintPure, Category="Jobs") EUndergroundJobState GetJobState() const { return JobState; }
    UFUNCTION(BlueprintPure, Category="Jobs") float GetRemainingTime() const { return RemainingTime; }
private:
    UPROPERTY() EUndergroundJobState JobState=EUndergroundJobState::Available;
    UPROPERTY() int32 CreditReward=0;
    UPROPERTY() int32 XPReward=0;
    UPROPERTY() float RemainingTime=0.0f;
};
'@
$files["Source/UndergroundGame/Private/UndergroundDeliveryJob.cpp"] = @'
#include "UndergroundDeliveryJob.h"
#include "UndergroundCareerSubsystem.h"
#include "Engine/GameInstance.h"
#include "Engine/World.h"
AUndergroundDeliveryJob::AUndergroundDeliveryJob() { PrimaryActorTick.bCanEverTick=true; }
bool AUndergroundDeliveryJob::StartDelivery(int32 Credits,int32 XP,float TimeLimit)
{
    if (JobState==EUndergroundJobState::Active || JobState==EUndergroundJobState::Completed) return false;
    CreditReward=FMath::Max(0,Credits); XPReward=FMath::Max(0,XP);
    RemainingTime=FMath::Max(15.0f,TimeLimit); JobState=EUndergroundJobState::Active; return true;
}
void AUndergroundDeliveryJob::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    if (JobState!=EUndergroundJobState::Active) return;
    RemainingTime=FMath::Max(0.0f,RemainingTime-DeltaSeconds);
    if (RemainingTime<=0.0f) FailDelivery();
}
bool AUndergroundDeliveryJob::CompleteDelivery()
{
    if (JobState!=EUndergroundJobState::Active || !GetWorld() || !GetWorld()->GetGameInstance()) return false;
    UUndergroundCareerSubsystem* Career=GetWorld()->GetGameInstance()->GetSubsystem<UUndergroundCareerSubsystem>();
    if (!Career) return false;
    Career->AddCredits(CreditReward); Career->AddExperience(XPReward);
    JobState=EUndergroundJobState::Completed; return true;
}
void AUndergroundDeliveryJob::FailDelivery()
{
    if (JobState==EUndergroundJobState::Active) JobState=EUndergroundJobState::Failed;
}
'@
foreach ($entry in $files.GetEnumerator()) {
    $path=Join-Path $root $entry.Key
    $dir=Split-Path $path -Parent
    if (!(Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    [System.IO.File]::WriteAllText($path,$entry.Value,$utf8)
}
Write-Host "UNDERGROUND Module 7 installed: timed delivery jobs with career rewards and failure state."
