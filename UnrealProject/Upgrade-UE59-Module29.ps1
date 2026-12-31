# UNDERGROUND UE 5.9 - Module 29: legal daytime / illegal nighttime street racing
$ErrorActionPreference="Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$nl=[Environment]::NewLine

$raceHPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundRaceEvent.h"
$raceH=[System.IO.File]::ReadAllText($raceHPath)
if($raceH -notmatch "SetIllegalAtNight")
{
    $raceH=$raceH.Replace('UFUNCTION(BlueprintCallable, Category="Race") void StartRace(int32 CheckpointCount, int32 RewardCredits, int32 RewardXP);','UFUNCTION(BlueprintCallable, Category="Race") void StartRace(int32 CheckpointCount, int32 RewardCredits, int32 RewardXP);'+$nl+'    UFUNCTION(BlueprintCallable, Category="Race") void SetIllegalAtNight(bool bValue) { bIllegalAtNight=bValue; }'+$nl+'    UFUNCTION(BlueprintPure, Category="Race") bool IsIllegalAtNight() const { return bIllegalAtNight; }')
    $raceH=$raceH.Replace("UPROPERTY() bool bRaceActive = false;","UPROPERTY() bool bRaceActive = false;"+$nl+"    UPROPERTY() bool bIllegalAtNight=false;")
    [System.IO.File]::WriteAllText($raceHPath,$raceH,$utf8)
}
$raceCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundRaceEvent.cpp"
$raceCpp=[System.IO.File]::ReadAllText($raceCppPath)
if($raceCpp -notmatch "AUndergroundDayNightCycle")
{
    $raceCpp=$raceCpp.Replace('#include "Engine/World.h"','#include "Engine/World.h"'+$nl+'#include "Kismet/GameplayStatics.h"'+$nl+'#include "UndergroundDayNightCycle.h"'+$nl+'#include "UndergroundWantedComponent.h"'+$nl+'#include "GameFramework/Pawn.h"')
    $old='    Career->AddCredits(RewardCredits); Career->AddExperience(RewardXP);'
    $new=@'
    float TimeOfDay=12.0f;
    if(AActor* TimeActor=UGameplayStatics::GetActorOfClass(GetWorld(),AUndergroundDayNightCycle::StaticClass()))
        if(AUndergroundDayNightCycle* Cycle=Cast<AUndergroundDayNightCycle>(TimeActor)) TimeOfDay=Cycle->GetTimeOfDay();
    const bool bNight=TimeOfDay>=20.0f || TimeOfDay<6.0f;
    const bool bIllegalRun=bIllegalAtNight && bNight;
    const int32 FinalCredits=bIllegalRun?FMath::RoundToInt(RewardCredits*1.5f):RewardCredits;
    const int32 FinalXP=bIllegalRun?FMath::RoundToInt(RewardXP*1.25f):RewardXP;
    Career->AddCredits(FinalCredits); Career->AddExperience(FinalXP);
    if(bIllegalRun)
    {
        if(APawn* PlayerPawn=UGameplayStatics::GetPlayerPawn(this,0))
            if(UUndergroundWantedComponent* Wanted=PlayerPawn->FindComponentByClass<UUndergroundWantedComponent>())
                Wanted->AddHeat(35.0f);
    }
'@
    if(!$raceCpp.Contains($old)){throw "Could not locate race reward block"}
    $raceCpp=$raceCpp.Replace($old,$new.TrimEnd())
    [System.IO.File]::WriteAllText($raceCppPath,$raceCpp,$utf8)
}
$modePath=Join-Path $root "Source/UndergroundGame/Private/UndergroundGameMode.cpp"
$mode=[System.IO.File]::ReadAllText($modePath)
$mode=$mode.Replace("RaceEvent->StartRace(5,5000,750);","RaceEvent->SetIllegalAtNight(true);"+$nl+"        RaceEvent->StartRace(5,5000,750);")
$mode=$mode.Replace("CircuitRaceEvent->StartRace(5,8000,1200);","CircuitRaceEvent->SetIllegalAtNight(false);"+$nl+"        CircuitRaceEvent->StartRace(5,8000,1200);")
[System.IO.File]::WriteAllText($modePath,$mode,$utf8)

$hudPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"
$hud=[System.IO.File]::ReadAllText($hudPath)
$hud=$hud.Replace('TEXT("STREET CIRCUIT  %d / %d")','TEXT("STREET CIRCUIT / DAY LEGAL / NIGHT ILLEGAL  %d / %d")')
[System.IO.File]::WriteAllText($hudPath,$hud,$utf8)
Write-Host "UNDERGROUND Module 29 installed: daytime street races are legal; nighttime street races pay more and raise police heat. The dedicated circuit stays legal."
