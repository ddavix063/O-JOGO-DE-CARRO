# UNDERGROUND UE 5.9 - Module 17: CC0 Brazilian city and vehicle assets
$ErrorActionPreference="Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$assetRoot=Join-Path $root "Content/SourceAssets/CC0CityKit"
New-Item -ItemType Directory -Path $assetRoot -Force | Out-Null
$assets=@(
    @{Path="models/ruas/asfalto_reta.glb";Name="SM_AsfaltoReta"},
    @{Path="models/ruas/asfalto_cruzamento.glb";Name="SM_AsfaltoCruzamento"},
    @{Path="models/ruas/calcada.glb";Name="SM_Calcada"},
    @{Path="models/residencial/casa_simples.glb";Name="SM_CasaSimples"},
    @{Path="models/residencial/casa_media.glb";Name="SM_CasaMedia"},
    @{Path="models/comercial/loja_esquina.glb";Name="SM_LojaEsquina"},
    @{Path="models/comercial/posto_combustivel.glb";Name="SM_PostoCombustivel"},
    @{Path="models/industrial/oficina.glb";Name="SM_Oficina"},
    @{Path="models/veiculos/carro.glb";Name="SM_Carro"},
    @{Path="models/veiculos/carro_eletrico.glb";Name="SM_CarroEletrico"},
    @{Path="models/veiculos/taxi.glb";Name="SM_Taxi"},
    @{Path="models/veiculos/ambulancia.glb";Name="SM_Ambulancia"},
    @{Path="models/veiculos/caminhao.glb";Name="SM_Caminhao"},
    @{Path="models/veiculos/onibus.glb";Name="SM_Onibus"},
    @{Path="models/veiculos/caminhao_bombeiros.glb";Name="SM_CaminhaoBombeiros"},
    @{Path="models/veiculos/caminhao_lixo.glb";Name="SM_CaminhaoLixo"},
    @{Path="models/veiculos/caminhao_pipa.glb";Name="SM_CaminhaoPipa"},
    @{Path="models/terreno/arvores_mata.glb";Name="SM_ArvoresMata"}
)
$base="https://raw.githubusercontent.com/kayquer/kit-cidade-lowpoly/main/"
foreach($asset in $assets){
    $destination=Join-Path $assetRoot ($asset.Name+".glb")
    if(!(Test-Path $destination) -or (Get-Item $destination).Length -lt 1000){
        Invoke-WebRequest -Uri ($base+$asset.Path) -OutFile $destination
    }
    if((Get-Item $destination).Length -lt 1000){throw "CC0 asset download is incomplete: $($asset.Name)"}
}
Invoke-WebRequest -Uri ($base+"LICENSE") -OutFile (Join-Path $assetRoot "LICENSE-CC0-1.0.txt")
$python=@'
import os
import unreal

project_dir = unreal.Paths.project_dir()
source_dir = os.path.join(project_dir, "Content", "SourceAssets", "CC0CityKit")
destination = "/Game/UNDERGROUND/CC0CityKit"
assets = [
    "SM_AsfaltoReta", "SM_AsfaltoCruzamento", "SM_Calcada",
    "SM_CasaSimples", "SM_CasaMedia", "SM_LojaEsquina",
    "SM_PostoCombustivel", "SM_Oficina", "SM_Carro", "SM_CarroEletrico", "SM_Taxi",
    "SM_Ambulancia", "SM_Caminhao", "SM_Onibus", "SM_CaminhaoBombeiros",
    "SM_CaminhaoLixo", "SM_CaminhaoPipa", "SM_ArvoresMata"
]
tasks = []
for name in assets:
    filename = os.path.join(source_dir, name + ".glb")
    if not os.path.isfile(filename):
        unreal.log_warning("Missing CC0 source asset: " + filename)
        continue
    task = unreal.AssetImportTask()
    task.set_editor_property("filename", filename)
    task.set_editor_property("destination_path", destination)
    task.set_editor_property("destination_name", name)
    task.set_editor_property("automated", True)
    task.set_editor_property("replace_existing", True)
    task.set_editor_property("save", True)
    tasks.append(task)

if tasks:
    unreal.AssetToolsHelpers.get_asset_tools().import_asset_tasks(tasks)

failed = []
for task in tasks:
    imported = task.get_editor_property("imported_object_paths")
    if not imported:
        failed.append(task.get_editor_property("filename"))
    else:
        unreal.log("Imported " + str(imported))

if failed:
    for item in failed:
        unreal.log_error("Import failed: " + item)
    raise RuntimeError("Some CC0 city assets could not be imported. Check Interchange GLB support and the Output Log.")

unreal.EditorAssetLibrary.save_directory(destination, only_if_is_dirty=False, recursive=True)
unreal.log("UNDERGROUND CC0 city asset import complete.")
'@
[System.IO.File]::WriteAllText((Join-Path $root "Import-CC0Assets.py"),$python,$utf8)
$bat=@'
@echo off
setlocal
set "UECMD=C:\Program Files\Epic Games\UE_5.9\Engine\Binaries\Win64\UnrealEditor-Cmd.exe"
if not exist "%UECMD%" (
  echo UnrealEditor-Cmd.exe was not found at the default UE 5.9 path.
  echo Open UNDERGROUND.uproject in Unreal Engine 5.9, then run Import-CC0Assets.py from Tools ^> Execute Python Script.
  pause
  exit /b 1
)
"%UECMD%" "%~dp0UNDERGROUND.uproject" -ExecutePythonScript="%~dp0Import-CC0Assets.py" -unattended -nop4 -nosplash
endlocal
'@
[System.IO.File]::WriteAllText((Join-Path $root "Import-CC0Assets.bat"),$bat,$utf8)

$cityHPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundCityGenerator.h"
$cityH=[System.IO.File]::ReadAllText($cityHPath)
if($cityH -notmatch "ResidentialSimple"){
    $extra=[Environment]::NewLine+'    UPROPERTY(VisibleAnywhere) TObjectPtr<UInstancedStaticMeshComponent> ResidentialSimple;'+[Environment]::NewLine+'    UPROPERTY(VisibleAnywhere) TObjectPtr<UInstancedStaticMeshComponent> ResidentialMedium;'+[Environment]::NewLine+'    UPROPERTY(VisibleAnywhere) TObjectPtr<UInstancedStaticMeshComponent> Commercial;'+[Environment]::NewLine+'    UPROPERTY(VisibleAnywhere) TObjectPtr<UInstancedStaticMeshComponent> GasStation;'+[Environment]::NewLine+'    UPROPERTY(VisibleAnywhere) TObjectPtr<UInstancedStaticMeshComponent> Workshop;'+[Environment]::NewLine+'    UPROPERTY(VisibleAnywhere) TObjectPtr<UInstancedStaticMeshComponent> Vegetation;'+[Environment]::NewLine+'    UPROPERTY(VisibleAnywhere) TObjectPtr<UInstancedStaticMeshComponent> AsphaltStraight;'+[Environment]::NewLine+'    UPROPERTY(VisibleAnywhere) TObjectPtr<UInstancedStaticMeshComponent> AsphaltCrossings;'+[Environment]::NewLine+'    UPROPERTY(VisibleAnywhere) TObjectPtr<UInstancedStaticMeshComponent> Sidewalks;'+[Environment]::NewLine+'    UPROPERTY() bool bHasCC0CityAssets=false;'+[Environment]::NewLine+'    UPROPERTY() bool bHasCC0RoadAssets=false;'
    $cityH=$cityH.Replace("TObjectPtr<UInstancedStaticMeshComponent> Buildings;","TObjectPtr<UInstancedStaticMeshComponent> Buildings;"+$extra)
    [System.IO.File]::WriteAllText($cityHPath,$cityH,$utf8)
}
$cityCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundCityGenerator.cpp"
$cityCpp=[System.IO.File]::ReadAllText($cityCppPath)
if($cityCpp -notmatch "SM_CasaSimples"){
    $needle='    Buildings = CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("Buildings"));'+[Environment]::NewLine+'    Buildings->SetupAttachment(Ground);'
    $replacement=$needle+[Environment]::NewLine+'    ResidentialSimple=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("ResidentialSimple")); ResidentialSimple->SetupAttachment(Ground);'+[Environment]::NewLine+'    ResidentialMedium=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("ResidentialMedium")); ResidentialMedium->SetupAttachment(Ground);'+[Environment]::NewLine+'    Commercial=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("Commercial")); Commercial->SetupAttachment(Ground);'+[Environment]::NewLine+'    GasStation=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("GasStation")); GasStation->SetupAttachment(Ground);'+[Environment]::NewLine+'    Workshop=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("Workshop")); Workshop->SetupAttachment(Ground);'+[Environment]::NewLine+'    Vegetation=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("Vegetation")); Vegetation->SetupAttachment(Ground);
    AsphaltStraight=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("AsphaltStraight")); AsphaltStraight->SetupAttachment(Ground);
    AsphaltCrossings=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("AsphaltCrossings")); AsphaltCrossings->SetupAttachment(Ground);
    Sidewalks=CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("Sidewalks")); Sidewalks->SetupAttachment(Ground);'
    $cityCpp=$cityCpp.Replace($needle,$replacement)
    $needle='    if (Cube.Succeeded()) { Ground->SetStaticMesh(Cube.Object); Roads->SetStaticMesh(Cube.Object); Buildings->SetStaticMesh(Cube.Object); }'
    $replacement=$needle+[Environment]::NewLine+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> HouseSimple(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_CasaSimples.SM_CasaSimples"));'+[Environment]::NewLine+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> HouseMedium(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_CasaMedia.SM_CasaMedia"));'+[Environment]::NewLine+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> Shop(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_LojaEsquina.SM_LojaEsquina"));'+[Environment]::NewLine+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> Fuel(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_PostoCombustivel.SM_PostoCombustivel"));'+[Environment]::NewLine+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> Repair(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_Oficina.SM_Oficina"));'+[Environment]::NewLine+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> Trees(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_ArvoresMata.SM_ArvoresMata"));'+[Environment]::NewLine+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> Asphalt(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_AsfaltoReta.SM_AsfaltoReta"));'+[Environment]::NewLine+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> Crossings(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_AsfaltoCruzamento.SM_AsfaltoCruzamento"));'+[Environment]::NewLine+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> Sidewalk(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_Calcada.SM_Calcada"));'+[Environment]::NewLine+'    if(HouseSimple.Succeeded()) ResidentialSimple->SetStaticMesh(HouseSimple.Object);'+[Environment]::NewLine+'    if(HouseMedium.Succeeded()) ResidentialMedium->SetStaticMesh(HouseMedium.Object);'+[Environment]::NewLine+'    if(Shop.Succeeded()) Commercial->SetStaticMesh(Shop.Object);'+[Environment]::NewLine+'    if(Fuel.Succeeded()) GasStation->SetStaticMesh(Fuel.Object);'+[Environment]::NewLine+'    if(Repair.Succeeded()) Workshop->SetStaticMesh(Repair.Object);'+[Environment]::NewLine+'    if(Trees.Succeeded()) Vegetation->SetStaticMesh(Trees.Object);'+[Environment]::NewLine+'    if(Asphalt.Succeeded()) AsphaltStraight->SetStaticMesh(Asphalt.Object);'+[Environment]::NewLine+'    if(Crossings.Succeeded()) AsphaltCrossings->SetStaticMesh(Crossings.Object);'+[Environment]::NewLine+'    if(Sidewalk.Succeeded()) Sidewalks->SetStaticMesh(Sidewalk.Object);'+[Environment]::NewLine+'    bHasCC0RoadAssets=Asphalt.Succeeded() && Crossings.Succeeded() && Sidewalk.Succeeded();'+[Environment]::NewLine+'    bHasCC0CityAssets=HouseSimple.Succeeded() && HouseMedium.Succeeded() && Shop.Succeeded() && Fuel.Succeeded() && Repair.Succeeded();'+[Environment]::NewLine+'    for(UInstancedStaticMeshComponent* Component : {ResidentialSimple.Get(),ResidentialMedium.Get(),Commercial.Get(),GasStation.Get(),Workshop.Get(),Vegetation.Get(),AsphaltStraight.Get(),AsphaltCrossings.Get(),Sidewalks.Get()}) if(Component) Component->SetCollisionProfileName(TEXT("BlockAll"));'
    $cityCpp=$cityCpp.Replace($needle,$replacement)
    $cityCpp=$cityCpp.Replace('    FRandomStream R(20261231);','    if(!bHasCC0CityAssets) {'+[Environment]::NewLine+'    FRandomStream R(20261231);')
    $insert=@'
    }
    if(bHasCC0CityAssets)
    {
        FRandomStream CityRandom(17032026);
        for(int32 X=0;X<BlocksPerSide;++X) for(int32 Y=0;Y<BlocksPerSide;++Y)
        {
            const float CX=(X-(BlocksPerSide-1)*0.5f)*BlockSpacing+BlockSpacing*0.5f;
            const float CY=(Y-(BlocksPerSide-1)*0.5f)*BlockSpacing+BlockSpacing*0.5f;
            if(!((X==0 && Y==2)||(X==4 && Y==2)))
            {
                const FRotator HouseRotation(0.0f,CityRandom.FRandRange(0.0f,360.0f),0.0f);
                ResidentialSimple->AddInstance(FTransform(HouseRotation,FVector(CX-360.0f,CY-320.0f,0.0f),FVector(4.5f)));
                ResidentialMedium->AddInstance(FTransform(FRotator(0.0f,HouseRotation.Yaw+90.0f,0.0f),FVector(CX+420.0f,CY+300.0f,0.0f),FVector(4.5f)));
                if((X+Y)%3==0) Commercial->AddInstance(FTransform(FRotator(0.0f,HouseRotation.Yaw,0.0f),FVector(CX-700.0f,CY+800.0f,0.0f),FVector(4.5f)));
            }
        }
        GasStation->AddInstance(FTransform(FRotator(0.0f,90.0f,0.0f),FVector(-4800.0f,0.0f,0.0f),FVector(5.0f)));
        Workshop->AddInstance(FTransform(FRotator(0.0f,-90.0f,0.0f),FVector(4800.0f,0.0f,0.0f)));
        if(Vegetation->GetStaticMesh())
            for(int32 I=0;I<18;++I)
            {
                const float X=(I%2==0)?-7000.0f:7000.0f;
                const float Y=-5400.0f+(I/2)*1350.0f;
                Vegetation->AddInstance(FTransform(FRotator(0.0f,CityRandom.FRandRange(0.0f,360.0f),0.0f),FVector(X,Y,105.0f),FVector(3.5f)));
            }
    }
'@
    $last=$cityCpp.LastIndexOf("}")
    $cityCpp=$cityCpp.Insert($last,$insert+[Environment]::NewLine)
    $cityCpp=$cityCpp.Replace('for (int32 X=0; X<BlocksPerSide; ++X) for (int32 Y=0; Y<BlocksPerSide; ++Y)','for (int32 X=0; X<=BlocksPerSide; ++X) for (int32 Y=0; Y<=BlocksPerSide; ++Y)')
    $cityCpp=$cityCpp.Replace('for(int32 X=0;X<BlocksPerSide;++X) for(int32 Y=0;Y<BlocksPerSide;++Y)','for(int32 X=0;X<=BlocksPerSide;++X) for(int32 Y=0;Y<=BlocksPerSide;++Y)')
    $cityCpp=$cityCpp.Replace('(X-(BlocksPerSide-1)*0.5f)*BlockSpacing+BlockSpacing*0.5f','(X-BlocksPerSide*0.5f)*BlockSpacing')
    $cityCpp=$cityCpp.Replace('(Y-(BlocksPerSide-1)*0.5f)*BlockSpacing+BlockSpacing*0.5f','(Y-BlocksPerSide*0.5f)*BlockSpacing')
    $oldRoad=@'
    for (int32 I = 0; I <= BlocksPerSide + 1; ++I)
    {
        const float O = -Half + I * BlockSpacing;
        Roads->AddInstance(FTransform(FRotator::ZeroRotator, FVector(0,O,-5), FVector(Half/50.0f,6.5f,0.05f)));
        Roads->AddInstance(FTransform(FRotator::ZeroRotator, FVector(O,0,-5), FVector(6.5f,Half/50.0f,0.05f)));
    }
'@
    $newRoad=@'
    if(!bHasCC0RoadAssets)
    {
        for (int32 I = 0; I <= BlocksPerSide + 1; ++I)
        {
            const float O = -Half + I * BlockSpacing;
            Roads->AddInstance(FTransform(FRotator::ZeroRotator, FVector(0,O,-5), FVector(Half/50.0f,6.5f,0.05f)));
            Roads->AddInstance(FTransform(FRotator::ZeroRotator, FVector(O,0,-5), FVector(6.5f,Half/50.0f,0.05f)));
        }
    }
    else
    {
        for(int32 I=0;I<6;++I)
        {
            const float Street=-6000.0f+I*2400.0f;
            for(int32 Segment=0;Segment<5;++Segment)
            {
                const float Mid=-4800.0f+Segment*2400.0f;
                AsphaltStraight->AddInstance(FTransform(FRotator::ZeroRotator,FVector(Mid,Street,0.0f),FVector(12.0f,6.5f,0.1f)));
                AsphaltStraight->AddInstance(FTransform(FRotator(0.0f,90.0f,0.0f),FVector(Street,Mid,0.0f),FVector(12.0f,6.5f,0.1f)));
                Sidewalks->AddInstance(FTransform(FRotator::ZeroRotator,FVector(Mid,Street+850.0f,0.0f),FVector(12.0f,2.0f,0.1f)));
                Sidewalks->AddInstance(FTransform(FRotator::ZeroRotator,FVector(Mid,Street-850.0f,0.0f),FVector(12.0f,2.0f,0.1f)));
                Sidewalks->AddInstance(FTransform(FRotator(0.0f,90.0f,0.0f),FVector(Street+850.0f,Mid,0.0f),FVector(12.0f,2.0f,0.1f)));
                Sidewalks->AddInstance(FTransform(FRotator(0.0f,90.0f,0.0f),FVector(Street-850.0f,Mid,0.0f),FVector(12.0f,2.0f,0.1f)));
            }
            for(int32 J=0;J<6;++J)
            {
                const float CrossStreet=-6000.0f+J*2400.0f;
                AsphaltCrossings->AddInstance(FTransform(FRotator::ZeroRotator,FVector(Street,CrossStreet,0.0f),FVector(6.5f,6.5f,0.1f)));
            }
        }
    }
'@
    $cityCpp=$cityCpp.Replace($oldRoad,$newRoad)
    $cityCpp=$cityCpp.Replace('FVector(0,0,-70)','FVector(0,0,-45)')
    [System.IO.File]::WriteAllText($cityCppPath,$cityCpp,$utf8)
}
$vehicleHeaderPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundVehiclePawn.h"
$vehicleHeader=[System.IO.File]::ReadAllText($vehicleHeaderPath)
if($vehicleHeader -notmatch "BodyShell"){
    $vehicleHeader=$vehicleHeader.Replace("UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Cabin;","UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Cabin;"+[Environment]::NewLine+"    UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> BodyShell;"+[Environment]::NewLine+"    UPROPERTY() bool bHasCC0BodyShell=false;")
    [System.IO.File]::WriteAllText($vehicleHeaderPath,$vehicleHeader,$utf8)
}
$vehicleCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"
$vehicleCpp=[System.IO.File]::ReadAllText($vehicleCppPath)
if($vehicleCpp -notmatch "BodyShell->SetStaticMesh"){
    $begin=$vehicleCpp.IndexOf("void AUndergroundVehiclePawn::BeginPlay()")
    if($begin -lt 0){throw "Could not locate vehicle BeginPlay after constructor"}
    $close=$vehicleCpp.LastIndexOf("}",$begin)
    if($close -lt 0){throw "Could not locate vehicle constructor closing brace"}
    $body=@'
    BodyShell=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("BodyShell"));
    BodyShell->SetupAttachment(Chassis);
    static ConstructorHelpers::FObjectFinder<UStaticMesh> StarterCar(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_Carro.SM_Carro"));
    if(StarterCar.Succeeded())
    {
        bHasCC0BodyShell=true;
        BodyShell->SetStaticMesh(StarterCar.Object);
        BodyShell->SetRelativeScale3D(FVector(4.0f));
        BodyShell->SetRelativeLocation(FVector(0.0f,0.0f,-14.0f));
        BodyShell->SetCollisionEnabled(ECollisionEnabled::NoCollision);
        BodyShell->ComponentTags.Add(FName("Paintable"));
        TArray<UStaticMeshComponent*> AllMeshComponents;
        GetComponents<UStaticMeshComponent>(AllMeshComponents);
        for(UStaticMeshComponent* Part:AllMeshComponents) if(Part && Part->ComponentHasTag(FName("Glass"))) Part->SetVisibility(false,false);
        Chassis->SetVisibility(false,false);
        Cabin->SetVisibility(false,false);
        for(UStaticMeshComponent* Part:BodyDetails) if(Part) Part->SetVisibility(false,false);
        for(UStaticMeshComponent* Wheel:WheelMeshes) if(Wheel) Wheel->SetVisibility(false,false);
    }
'@
    $vehicleCpp=$vehicleCpp.Insert($close,$body+[Environment]::NewLine)
    [System.IO.File]::WriteAllText($vehicleCppPath,$vehicleCpp,$utf8)
}
$trafficCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundTrafficVehicle.cpp"
$trafficCpp=[System.IO.File]::ReadAllText($trafficCppPath)
if($trafficCpp -notmatch "SM_Carro"){
    $trafficCpp=$trafficCpp.Replace('    static ConstructorHelpers::FObjectFinder<UStaticMesh> Cube(TEXT("/Engine/BasicShapes/Cube.Cube"));','    static ConstructorHelpers::FObjectFinder<UStaticMesh> Cube(TEXT("/Engine/BasicShapes/Cube.Cube"));'+[Environment]::NewLine+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> Car(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_Carro.SM_Carro"));')
    $trafficCpp=$trafficCpp.Replace('    if (Cube.Succeeded()) { Body->SetStaticMesh(Cube.Object); Body->SetRelativeScale3D(FVector(2.0f,0.9f,0.42f)); }','    if (Car.Succeeded()) { Body->SetStaticMesh(Car.Object); Body->SetRelativeScale3D(FVector(5.0f)); }'+[Environment]::NewLine+'    else if (Cube.Succeeded()) { Body->SetStaticMesh(Cube.Object); Body->SetRelativeScale3D(FVector(2.0f,0.9f,0.42f)); Body->SetRelativeLocation(FVector(0.0f,0.0f,50.0f)); }')
    [System.IO.File]::WriteAllText($trafficCppPath,$trafficCpp,$utf8)
}
$trafficDirectorCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundTrafficDirector.cpp"
$trafficDirectorCpp=[System.IO.File]::ReadAllText($trafficDirectorCppPath)
$trafficDirectorCpp=$trafficDirectorCpp.Replace(",30)",",0)")
[System.IO.File]::WriteAllText($trafficDirectorCppPath,$trafficDirectorCpp,$utf8)
Write-Host "UNDERGROUND Module 17 installed: CC0 Brazilian city assets downloaded with Interchange import pipeline and real city/traffic mesh support."
