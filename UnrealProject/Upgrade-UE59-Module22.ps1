# UNDERGROUND UE 5.9 - Module 22: traffic follows imported city roads
$ErrorActionPreference="Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)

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
        const float LaneOffset=Random.FRandRange(280.0f,340.0f);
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

$trafficVehiclePath=Join-Path $root "Source/UndergroundGame/Private/UndergroundTrafficVehicle.cpp"
$trafficVehicle=[System.IO.File]::ReadAllText($trafficVehiclePath)
$trafficVehicle=$trafficVehicle.Replace('if (Car.Succeeded()) { Body->SetStaticMesh(Car.Object); Body->SetRelativeScale3D(FVector(5.0f)); }','if (Car.Succeeded()) { Body->SetStaticMesh(Car.Object); Body->SetRelativeScale3D(FVector(5.0f)); Body->SetRelativeLocation(FVector(0.0f,0.0f,21.0f)); }')
$trafficVehicle=$trafficVehicle.Replace('Body->SetRelativeLocation(FVector(0.0f,0.0f,50.0f))','Body->SetRelativeLocation(FVector(0.0f,0.0f,42.0f))')
[System.IO.File]::WriteAllText($trafficVehiclePath,$trafficVehicle,$utf8)
Write-Host "UNDERGROUND Module 22 installed: traffic follows block-level road loops and sits on the imported asphalt."
