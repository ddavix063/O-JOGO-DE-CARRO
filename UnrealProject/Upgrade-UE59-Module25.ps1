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
    $trackCpp=$trackCpp.Replace('Markings->SetupAttachment(Ground);','Markings->SetupAttachment(Ground);'+$nl+'    PitArea=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("PitArea"));PitArea->SetupAttachment(Ground);'+$nl+'    GarageBuilding=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("GarageBuilding"));GarageBuilding->SetupAttachment(Ground);')
    $trackCpp=$trackCpp.Replace('Markings->SetStaticMesh(Cube.Object);','Markings->SetStaticMesh(Cube.Object);PitArea->SetStaticMesh(Cube.Object);GarageBuilding->SetStaticMesh(Cube.Object);')
    $needle='    // Checkered start/finish stripe across the main straight.'
    $addition=@'
    // Pit apron and garage sit just outside the start/finish bend.
    PitArea->SetCollisionProfileName(TEXT("BlockAll"));
    PitArea->AddInstance(FTransform(FRotator::ZeroRotator,FVector(0.0f,-2500.0f,-42.0f),FVector(12.0f,9.0f,0.16f)));
    GarageBuilding->SetCollisionProfileName(TEXT("BlockAll"));
    GarageBuilding->AddInstance(FTransform(FRotator::ZeroRotator,FVector(0.0f,-1900.0f,185.0f),FVector(6.0f,4.0f,2.2f)));
'@
    if(!$trackCpp.Contains($needle)){throw "Could not locate start/finish section for pit garage"}
    $trackCpp=$trackCpp.Replace($needle,$addition+$needle)
    [System.IO.File]::WriteAllText($trackCppPath,$trackCpp,$utf8)
}
Write-Host "UNDERGROUND Module 25 installed: pit apron and garage building."
