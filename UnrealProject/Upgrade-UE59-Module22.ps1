# UNDERGROUND UE 5.9 - Module 22: traffic follows imported city roads
$ErrorActionPreference="Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$nl=[Environment]::NewLine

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

$trafficVehicleHeaderPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundTrafficVehicle.h"
$trafficVehicleHeader=[System.IO.File]::ReadAllText($trafficVehicleHeaderPath)
if($trafficVehicleHeader -notmatch "bUsesCC0Car"){
    $trafficVehicleHeader=$trafficVehicleHeader.Replace("UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Body;","UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Body;"+$nl+"    UPROPERTY() bool bUsesCC0Car=false;"+$nl+"    UPROPERTY() float VehicleSpeedMultiplier=1.0f;")
    [System.IO.File]::WriteAllText($trafficVehicleHeaderPath,$trafficVehicleHeader,$utf8)
}
$trafficVehiclePath=Join-Path $root "Source/UndergroundGame/Private/UndergroundTrafficVehicle.cpp"
$trafficVehicle=[System.IO.File]::ReadAllText($trafficVehiclePath)
$carFinder='static ConstructorHelpers::FObjectFinder<UStaticMesh> Car(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_Carro.SM_Carro"));'
$allFinders=$carFinder+$nl+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> ElectricCar(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_CarroEletrico.SM_CarroEletrico"));'+$nl+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> Taxi(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_Taxi.SM_Taxi"));'+$nl+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> Ambulance(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_Ambulancia.SM_Ambulancia"));'+$nl+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> Truck(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_Caminhao.SM_Caminhao"));'+$nl+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> Bus(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_Onibus.SM_Onibus"));'+$nl+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> FireTruck(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_CaminhaoBombeiros.SM_CaminhaoBombeiros"));'+$nl+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> GarbageTruck(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_CaminhaoLixo.SM_CaminhaoLixo"));'+$nl+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> WaterTruck(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_CaminhaoPipa.SM_CaminhaoPipa"));'
if(!$trafficVehicle.Contains($carFinder)){throw "Base CC0 car finder not found in traffic vehicle"}
$trafficVehicle=$trafficVehicle.Replace($carFinder,$allFinders)
$oldCar='if (Car.Succeeded()) { Body->SetStaticMesh(Car.Object); Body->SetRelativeScale3D(FVector(5.0f)); }'
$newCar=@'
if (Car.Succeeded()) {
        UStaticMesh* SelectedMesh=Car.Object;
        float SelectedScale=5.0f;
        const int32 Variant=FMath::RandRange(0,99);
        if(Variant>=60 && Variant<70 && ElectricCar.Succeeded()){SelectedMesh=ElectricCar.Object;SelectedScale=5.0f;VehicleSpeedMultiplier=1.05f;}
        else if(Variant>=70 && Variant<80 && Taxi.Succeeded()){SelectedMesh=Taxi.Object;SelectedScale=5.0f;VehicleSpeedMultiplier=0.95f;}
        else if(Variant>=80 && Variant<85 && Ambulance.Succeeded()){SelectedMesh=Ambulance.Object;SelectedScale=4.2f;VehicleSpeedMultiplier=0.90f;}
        else if(Variant>=85 && Variant<90 && Truck.Succeeded()){SelectedMesh=Truck.Object;SelectedScale=4.0f;VehicleSpeedMultiplier=0.78f;}
        else if(Variant>=90 && Variant<93 && Bus.Succeeded()){SelectedMesh=Bus.Object;SelectedScale=3.0f;VehicleSpeedMultiplier=0.70f;}
        else if(Variant>=93 && Variant<96 && FireTruck.Succeeded()){SelectedMesh=FireTruck.Object;SelectedScale=4.0f;VehicleSpeedMultiplier=0.82f;}
        else if(Variant>=96 && Variant<99 && GarbageTruck.Succeeded()){SelectedMesh=GarbageTruck.Object;SelectedScale=4.0f;VehicleSpeedMultiplier=0.72f;}
        else if(Variant>=99 && WaterTruck.Succeeded()){SelectedMesh=WaterTruck.Object;SelectedScale=4.0f;VehicleSpeedMultiplier=0.72f;}
        Body->SetStaticMesh(SelectedMesh);
        Body->SetRelativeScale3D(FVector(SelectedScale));
        bUsesCC0Car=true;
    }
'@
if(!$trafficVehicle.Contains($oldCar)){throw "Base traffic car setup block not found"}
$trafficVehicle=$trafficVehicle.Replace($oldCar,$newCar)
$trafficVehicle=$trafficVehicle.Replace('Body->SetRelativeLocation(FVector(0.0f,0.0f,50.0f))','Body->SetRelativeLocation(FVector::ZeroVector)')
$trafficVehicle=$trafficVehicle.Replace('Route=Points; CruiseSpeed=FMath::Clamp(Speed,250.0f,1100.0f); TargetIndex=1;','Route=Points;'+$nl+'    const float HeightOffset=bUsesCC0Car?21.0f:42.0f;'+$nl+'    for(FVector& Point:Route) Point.Z+=HeightOffset;'+$nl+'    CruiseSpeed=FMath::Clamp(Speed*VehicleSpeedMultiplier,250.0f,1100.0f); TargetIndex=1;')
[System.IO.File]::WriteAllText($trafficVehiclePath,$trafficVehicle,$utf8)
Write-Host "UNDERGROUND Module 22 installed: traffic follows block-level road loops and sits on the imported asphalt."
