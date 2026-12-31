# UNDERGROUND UE 5.9 - Module 27: playable AI circuit race event
$ErrorActionPreference="Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$nl=[Environment]::NewLine
$modeHPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundGameMode.h"
$modeH=[System.IO.File]::ReadAllText($modeHPath)
if($modeH -notmatch "GetCircuitRaceEvent")
{
    $modeH=$modeH.Replace("AUndergroundRaceEvent* GetRaceEvent() const { return RaceEvent; }","AUndergroundRaceEvent* GetRaceEvent() const { return RaceEvent; }"+$nl+"    AUndergroundRaceEvent* GetCircuitRaceEvent() const { return CircuitRaceEvent; }")
    $modeH=$modeH.Replace("UPROPERTY() TObjectPtr<AUndergroundRaceEvent> RaceEvent;","UPROPERTY() TObjectPtr<AUndergroundRaceEvent> RaceEvent;"+$nl+"    UPROPERTY() TObjectPtr<AUndergroundRaceEvent> CircuitRaceEvent;")
    [System.IO.File]::WriteAllText($modeHPath,$modeH,$utf8)
}
$modePath=Join-Path $root "Source/UndergroundGame/Private/UndergroundGameMode.cpp"
$mode=[System.IO.File]::ReadAllText($modePath)
if($mode -notmatch "CircuitRaceEvent=GetWorld")
{
    $block=@'
    CircuitRaceEvent=GetWorld()->SpawnActor<AUndergroundRaceEvent>(AUndergroundRaceEvent::StaticClass(),FVector(15000.0f,0.0f,0.0f),FRotator::ZeroRotator,P);
    if(CircuitRaceEvent)
    {
        CircuitRaceEvent->StartRace(5,8000,1200);
        const FVector CircuitCheckpoints[5]={
            FVector(9400.0f,0.0f,120.0f),
            FVector(15000.0f,-3400.0f,120.0f),
            FVector(20600.0f,0.0f,120.0f),
            FVector(15000.0f,3400.0f,120.0f),
            FVector(9400.0f,0.0f,120.0f)
        };
        for(int32 I=0;I<5;++I)
        {
            AUndergroundRaceCheckpoint* Checkpoint=GetWorld()->SpawnActor<AUndergroundRaceCheckpoint>(AUndergroundRaceCheckpoint::StaticClass(),CircuitCheckpoints[I],FRotator::ZeroRotator,P);
            if(Checkpoint) Checkpoint->InitializeCheckpoint(CircuitRaceEvent,I+1);
        }
    }
'@
    $close=$mode.LastIndexOf("}")
    if($close -lt 0){throw "Could not locate GameMode BeginPlay closing brace"}
    $mode=$mode.Insert($close,$nl+$block+$nl)
    [System.IO.File]::WriteAllText($modePath,$mode,$utf8)
}
$hudPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"
$hud=[System.IO.File]::ReadAllText($hudPath)
if(!$hud.Contains("TRACK CIRCUIT"))
{
    $close=$hud.LastIndexOf("}")
    if($close -lt 0){throw "Could not locate DrawHUD closing brace for circuit race telemetry"}
    $line=@'
    if(Mode && Mode->GetCircuitRaceEvent())
    {
        const AUndergroundRaceEvent* TrackRace=Mode->GetCircuitRaceEvent();
        Canvas->SetDrawColor(FColor(255,205,115));
        Canvas->DrawText(Font,FString::Printf(TEXT("TRACK CIRCUIT  %d / %d"),TrackRace->GetCurrentCheckpoint(),TrackRace->GetTotalCheckpoints()),42.0f,210.0f,0.38f,0.38f);
    }
'@
    $hud=$hud.Insert($close,$nl+$line+$nl)
    [System.IO.File]::WriteAllText($hudPath,$hud,$utf8)
}
Write-Host 'UNDERGROUND Module 27 installed: second checkpoint race on the AI circuit with $8,000 and 1,200 XP rewards.'
