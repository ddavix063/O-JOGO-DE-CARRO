# UNDERGROUND UE 5.9 - Module 22: tiled asphalt roads and intersections
$ErrorActionPreference="Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$nl=[Environment]::NewLine
$headerPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundCityGenerator.h"
$header=[System.IO.File]::ReadAllText($headerPath)
if($header -notmatch "RoadTiles"){
    $header=$header.Replace("TObjectPtr<UInstancedStaticMeshComponent> Roads;","TObjectPtr<UInstancedStaticMeshComponent> Roads;"+$nl+'    UPROPERTY(VisibleAnywhere) TObjectPtr<UInstancedStaticMeshComponent> RoadTiles;'+$nl+'    UPROPERTY(VisibleAnywhere) TObjectPtr<UInstancedStaticMeshComponent> RoadIntersections;'+$nl+'    UPROPERTY() bool bHasRoadAssets=false;')
    [System.IO.File]::WriteAllText($headerPath,$header,$utf8)
}
$cppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundCityGenerator.cpp"
$cpp=[System.IO.File]::ReadAllText($cppPath)
if($cpp -notmatch "SM_AsfaltoReta"){
    $needle='    Roads = CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("Roads"));'+$nl+'    Roads->SetupAttachment(Ground);'
    $replacement=$needle+$nl+'    RoadTiles=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("RoadTiles")); RoadTiles->SetupAttachment(Ground);'+$nl+'    RoadIntersections=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("RoadIntersections")); RoadIntersections->SetupAttachment(Ground);'
    $cpp=$cpp.Replace($needle,$replacement)
    $needle='    static ConstructorHelpers::FObjectFinder<UStaticMesh> HouseSimple(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_CasaSimples.SM_CasaSimples"));'
    $replacement='    static ConstructorHelpers::FObjectFinder<UStaticMesh> RoadStraight(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_AsfaltoReta.SM_AsfaltoReta"));'+$nl+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> RoadCrossing(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_AsfaltoCruzamento.SM_AsfaltoCruzamento"));'+$nl+'    if(RoadStraight.Succeeded()) RoadTiles->SetStaticMesh(RoadStraight.Object);'+$nl+'    if(RoadCrossing.Succeeded()) RoadIntersections->SetStaticMesh(RoadCrossing.Object);'+$nl+'    bHasRoadAssets=RoadStraight.Succeeded() && RoadCrossing.Succeeded();'+$nl+$needle
    $cpp=$cpp.Replace($needle,$replacement)
    $cpp=$cpp.Replace('Workshop.Get(),Vegetation.Get()})','Workshop.Get(),Vegetation.Get(),RoadTiles.Get(),RoadIntersections.Get()})')
    $oldRoads=@'
    for (int32 I = 0; I <= BlocksPerSide + 1; ++I)
    {
        const float O = -Half + I * BlockSpacing;
        Roads->AddInstance(FTransform(FRotator::ZeroRotator, FVector(0,O,-5), FVector(Half/50.0f,6.5f,0.05f)));
        Roads->AddInstance(FTransform(FRotator::ZeroRotator, FVector(O,0,-5), FVector(6.5f,Half/50.0f,0.05f)));
    }
'@
    $newRoads=@'
    if(bHasRoadAssets)
    {
        for(int32 I=0;I<=BlocksPerSide+1;++I)
        {
            const float O=-Half+I*BlockSpacing;
            for(float S=-Half+BlockSpacing*0.25f;S<Half;S+=BlockSpacing*0.5f)
            {
                RoadTiles->AddInstance(FTransform(FRotator::ZeroRotator,FVector(S,O,-45.0f),FVector(6.0f)));
                RoadTiles->AddInstance(FTransform(FRotator(0.0f,90.0f,0.0f),FVector(O,S,-45.0f),FVector(6.0f)));
            }
        }
        for(int32 X=0;X<=BlocksPerSide+1;++X) for(int32 Y=0;Y<=BlocksPerSide+1;++Y)
        {
            const float OX=-Half+X*BlockSpacing;
            const float OY=-Half+Y*BlockSpacing;
            RoadIntersections->AddInstance(FTransform(FRotator::ZeroRotator,FVector(OX,OY,-45.0f),FVector(6.0f)));
        }
    }
    else
    {
        for (int32 I = 0; I <= BlocksPerSide + 1; ++I)
        {
            const float O = -Half + I * BlockSpacing;
            Roads->AddInstance(FTransform(FRotator::ZeroRotator, FVector(0,O,-5), FVector(Half/50.0f,6.5f,0.05f)));
            Roads->AddInstance(FTransform(FRotator::ZeroRotator, FVector(O,0,-5), FVector(6.5f,Half/50.0f,0.05f)));
        }
    }
'@
    if(!$cpp.Contains($oldRoads)){throw "Could not locate procedural road fallback block"}
    $cpp=$cpp.Replace($oldRoads,$newRoads)
    [System.IO.File]::WriteAllText($cppPath,$cpp,$utf8)
}
$trafficDirectorPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundTrafficDirector.cpp"
$trafficDirector=[System.IO.File]::ReadAllText($trafficDirectorPath)
$routePattern='(?s)        const int32 StreetIndex=Random\.RandRange\(0,4\);.*?        \};'
$newRoute=@'
        const int32 BlockX=Random.RandRange(0,4);
        const int32 BlockY=Random.RandRange(0,4);
        const float RoadX1=-6000.0f+BlockX*2400.0f;
        const float RoadX2=RoadX1+2400.0f;
        const float RoadY1=-6000.0f+BlockY*2400.0f;
        const float RoadY2=RoadY1+2400.0f;
        const float LaneOffset=Random.FRandRange(300.0f,420.0f);
        TArray<FVector> Route={
            FVector(RoadX1+LaneOffset,RoadY1+LaneOffset,-21),
            FVector(RoadX2-LaneOffset,RoadY1+LaneOffset,-21),
            FVector(RoadX2-LaneOffset,RoadY2-LaneOffset,-21),
            FVector(RoadX1+LaneOffset,RoadY2-LaneOffset,-21)
        };
'@
$trafficDirector=[regex]::Replace($trafficDirector,$routePattern,$newRoute,1)
if($trafficDirector -notmatch "RoadX1" -or $trafficDirector -notmatch "RoadY1"){throw "Could not install traffic road-grid route"}

[System.IO.File]::WriteAllText($trafficDirectorPath,$trafficDirector,$utf8)
$trafficVehicleHeaderPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundTrafficVehicle.h"
$trafficVehicleHeader=[System.IO.File]::ReadAllText($trafficVehicleHeaderPath)
if($trafficVehicleHeader -notmatch "bUsesCC0Car"){
    $trafficVehicleHeader=$trafficVehicleHeader.Replace("UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Body;","UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Body;"+$nl+"    UPROPERTY() bool bUsesCC0Car=false;")
    [System.IO.File]::WriteAllText($trafficVehicleHeaderPath,$trafficVehicleHeader,$utf8)
}
$trafficVehiclePath=Join-Path $root "Source/UndergroundGame/Private/UndergroundTrafficVehicle.cpp"
$trafficVehicle=[System.IO.File]::ReadAllText($trafficVehiclePath)
$trafficVehicle=$trafficVehicle.Replace('Route=Points; CruiseSpeed=FMath::Clamp(Speed,250.0f,1100.0f); TargetIndex=1;','Route=Points;'+$nl+'    const float HeightOffset=bUsesCC0Car?21.0f:63.0f;'+$nl+'    for(FVector& Point:Route) Point.Z+=HeightOffset;'+$nl+'    CruiseSpeed=FMath::Clamp(Speed,250.0f,1100.0f); TargetIndex=1;')
$trafficVehicle=$trafficVehicle.Replace('if (Car.Succeeded()) { Body->SetStaticMesh(Car.Object); Body->SetRelativeScale3D(FVector(5.0f)); }','if (Car.Succeeded()) { Body->SetStaticMesh(Car.Object); Body->SetRelativeScale3D(FVector(5.0f)); bUsesCC0Car=true; }')
$trafficVehicle=$trafficVehicle.Replace('Body->SetRelativeLocation(FVector(0.0f,0.0f,50.0f))','Body->SetRelativeLocation(FVector(0.0f,0.0f,71.0f))')
[System.IO.File]::WriteAllText($trafficVehiclePath,$trafficVehicle,$utf8)
Write-Host "UNDERGROUND Module 22 installed: CC0 asphalt road tiles, sidewalk edges and intersection meshes with graybox fallback."
