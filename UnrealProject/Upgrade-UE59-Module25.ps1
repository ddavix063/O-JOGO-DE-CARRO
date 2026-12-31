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
    $trackCpp=$trackCpp.Replace('Markings->SetStaticMesh(Cube.Object);','Markings->SetStaticMesh(Cube.Object);
        static ConstructorHelpers::FObjectFinder<UStaticMesh> PitRoad(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_AsfaltoReta.SM_AsfaltoReta"));
        static ConstructorHelpers::FObjectFinder<UStaticMesh> PitGarage(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_Oficina.SM_Oficina"));
        PitArea->SetStaticMesh(PitRoad.Succeeded()?PitRoad.Object:Cube.Object);
        GarageBuilding->SetStaticMesh(PitGarage.Succeeded()?PitGarage.Object:Cube.Object);')
    $needle='    // Checkered start/finish stripe across the main straight.'
    $addition=@'
    // Paved link from the east city road into the circuit.
    Asphalt->AddInstance(FTransform(FRotator::ZeroRotator,FVector(-7300.0f,0.0f,-10.0f),FVector(34.0f,16.0f,0.22f)));
    // Pit apron and garage sit just outside the start/finish bend.
    PitArea->SetCollisionProfileName(TEXT("BlockAll"));
    PitArea->AddInstance(FTransform(FRotator::ZeroRotator,FVector(0.0f,-2500.0f,-10.0f),FVector(6.0f,4.5f,0.1f)));
    GarageBuilding->SetCollisionProfileName(TEXT("BlockAll"));
    GarageBuilding->AddInstance(FTransform(FRotator::ZeroRotator,FVector(0.0f,-2500.0f,-22.0f),FVector(6.0f,4.0f,2.2f)));
'@
    if(!$trackCpp.Contains($needle)){throw "Could not locate start/finish section for pit garage"}
    $trackCpp=$trackCpp.Replace($needle,$addition+$needle)
    [System.IO.File]::WriteAllText($trackCppPath,$trackCpp,$utf8)
}
$hudPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"
$hud=[System.IO.File]::ReadAllText($hudPath)
if(!$hud.Contains("CITY WORKSHOP / CIRCUIT PIT")){
    $close=$hud.LastIndexOf("}")
    if($close -lt 0){throw "Could not locate DrawHUD closing brace for pit garage hint"}
    $hudLine=$nl+'    Canvas->SetDrawColor(FColor(245,195,85));'+$nl+'    Canvas->DrawText(Font,TEXT("CITY WORKSHOP / CIRCUIT PIT: SERVICE AND TUNING"),42.0f,560.0f,0.30f,0.30f);'+$nl
    $hud=$hud.Insert($close,$hudLine)
    [System.IO.File]::WriteAllText($hudPath,$hud,$utf8)
}
Write-Host "UNDERGROUND Module 25 installed: pit apron and garage building."
