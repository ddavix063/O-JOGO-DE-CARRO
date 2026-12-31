# UNDERGROUND UE 5.9 - Module 25: pit garage and opponent pace tuning
$ErrorActionPreference="Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$nl=[Environment]::NewLine
$trackHPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundRaceTrack.h"
$trackH=[System.IO.File]::ReadAllText($trackHPath)
if($trackH -notmatch "PitArea"){
    $trackH=$trackH.Replace("TObjectPtr<UInstancedStaticMeshComponent> Markings;","TObjectPtr<UInstancedStaticMeshComponent> Markings;"+$nl+"    UPROPERTY(VisibleAnywhere) TObjectPtr<UInstancedStaticMeshComponent> PitArea;"+$nl+"    UPROPERTY(VisibleAnywhere) TObjectPtr<UInstancedStaticMeshComponent> GarageBuilding;")
    [System.IO.File]::WriteAllText($trackHPath,$trackH,$utf8)
}
$trackCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundRaceTrack.cpp"
$trackCpp=[System.IO.File]::ReadAllText($trackCppPath)
if($trackCpp -notmatch 'TEXT\("PitArea"\)'){
    $trackCpp=$trackCpp.Replace('Markings->SetupAttachment(Asphalt);','Markings->SetupAttachment(Asphalt);'+$nl+'    PitArea=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("PitArea"));PitArea->SetupAttachment(Asphalt);'+$nl+'    GarageBuilding=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("GarageBuilding"));GarageBuilding->SetupAttachment(Asphalt);')
    $trackCpp=$trackCpp.Replace('if(Cube.Succeeded()){Asphalt->SetStaticMesh(Cube.Object);Barriers->SetStaticMesh(Cube.Object);Markings->SetStaticMesh(Cube.Object);}',
    'if(Cube.Succeeded()){Asphalt->SetStaticMesh(Cube.Object);Barriers->SetStaticMesh(Cube.Object);Markings->SetStaticMesh(Cube.Object);PitArea->SetStaticMesh(Cube.Object);GarageBuilding->SetStaticMesh(Cube.Object);}')
    $needle='    // Start/finish stripe across the full track.'
    $addition=@'
    // Dedicated pit apron and garage, placed just outside the start/finish bend.
    PitArea->SetCollisionProfileName(TEXT("BlockAll"));
    PitArea->AddInstance(FTransform(FRotator::ZeroRotator,FVector(0.0f,-2500.0f,-42.0f),FVector(12.0f,9.0f,0.16f)));
    GarageBuilding->SetCollisionProfileName(TEXT("BlockAll"));
    GarageBuilding->AddInstance(FTransform(FRotator::ZeroRotator,FVector(0.0f,-1900.0f,185.0f),FVector(6.0f,4.0f,2.2f)));
'@
    $trackCpp=$trackCpp.Replace($needle,$addition+$needle)
    [System.IO.File]::WriteAllText($trackCppPath,$trackCpp,$utf8)
}
$rivalPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundAIRival.cpp"
$rival=[System.IO.File]::ReadAllText($rivalPath)
$rival=$rival.Replace('DeltaSeconds*0.55f*SpeedScale','DeltaSeconds*0.82f*SpeedScale')
[System.IO.File]::WriteAllText($rivalPath,$rival,$utf8)
$hudPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"
$hud=[System.IO.File]::ReadAllText($hudPath)
if($hud -notmatch "PIT GARAGE"){
    $hud=$hud.Replace('TEXT("UNDERGROUND  |  W/S GAS  A/D STEER  SPACE BRAKE  SHIFT HANDBRAKE  R RESET")','TEXT("UNDERGROUND  |  W/S GAS  A/D STEER  SPACE BRAKE  SHIFT HANDBRAKE  R RESET  |  PIT GARAGE")')
    [System.IO.File]::WriteAllText($hudPath,$hud,$utf8)
}
Write-Host "UNDERGROUND Module 25 installed: physical pit apron and garage area, tuned AI pace."
