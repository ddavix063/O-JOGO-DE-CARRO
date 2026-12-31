# UNDERGROUND UE 5.9 - Module 28: dealership, vehicle ownership and resale
$ErrorActionPreference="Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$nl=[Environment]::NewLine

$careerHPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundCareerSubsystem.h"
$careerH=[System.IO.File]::ReadAllText($careerHPath)
if($careerH -notmatch "GetSelectedVehicleId"){
    $careerH=$careerH.Replace("UFUNCTION(BlueprintCallable, Category=""Career"") void SelectVehicle(FName VehicleId);","UFUNCTION(BlueprintCallable, Category=""Career"") void SelectVehicle(FName VehicleId);"+$nl+"    UFUNCTION(BlueprintPure, Category=""Garage"") FName GetSelectedVehicleId() const;"+$nl+"    UFUNCTION(BlueprintCallable, Category=""Garage"") bool SellVehicle(FName VehicleId,int32 SalePrice);")
    [System.IO.File]::WriteAllText($careerHPath,$careerH,$utf8)
}
$careerCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundCareerSubsystem.cpp"
$careerCpp=[System.IO.File]::ReadAllText($careerCppPath)
if($careerCpp -notmatch "UUndergroundCareerSubsystem::SellVehicle"){
    $anchor="void UUndergroundCareerSubsystem::SaveProfile()"
    $methods=@'
FName UUndergroundCareerSubsystem::GetSelectedVehicleId() const
{
    return Profile?Profile->SelectedVehicle:FName("starter_coupe");
}
bool UUndergroundCareerSubsystem::SellVehicle(FName VehicleId,int32 SalePrice)
{
    if(!Profile || VehicleId.IsNone() || VehicleId==FName("starter_coupe") || SalePrice<=0 || !OwnsVehicle(VehicleId)) return false;
    Profile->OwnedVehicles.Remove(VehicleId);
    if(Profile->SelectedVehicle==VehicleId) Profile->SelectedVehicle=FName("starter_coupe");
    Profile->Credits+=SalePrice;
    SaveProfile();
    return true;
}
'@
    $idx=$careerCpp.IndexOf($anchor)
    if($idx -lt 0){throw "Could not locate career save method for vehicle resale"}
    $careerCpp=$careerCpp.Insert($idx,$methods+$nl)
    [System.IO.File]::WriteAllText($careerCppPath,$careerCpp,$utf8)
}

$careerHPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundCareerSubsystem.h"
$careerH=[System.IO.File]::ReadAllText($careerHPath)
if($careerH -notmatch "GetSelectedVehicleId"){
    $careerH=$careerH.Replace('UFUNCTION(BlueprintCallable, Category="Career") void SelectVehicle(FName VehicleId);','UFUNCTION(BlueprintCallable, Category="Career") void SelectVehicle(FName VehicleId);'+$nl+'    UFUNCTION(BlueprintPure, Category="Career") FName GetSelectedVehicleId() const;'+$nl+'    UFUNCTION(BlueprintCallable, Category="Career") bool SellVehicle(FName VehicleId, int32 Price);')
    [System.IO.File]::WriteAllText($careerHPath,$careerH,$utf8)
}
$careerCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundCareerSubsystem.cpp"
$careerCpp=[System.IO.File]::ReadAllText($careerCppPath)
if($careerCpp -notmatch "UUndergroundCareerSubsystem::SellVehicle"){
    $anchor='void UUndergroundCareerSubsystem::SaveProfile()'
    $idx=$careerCpp.IndexOf($anchor)
    if($idx -lt 0){throw "Could not locate career save method for dealership integration"}
    $methods=@'
FName UUndergroundCareerSubsystem::GetSelectedVehicleId() const
{
    return Profile ? Profile->SelectedVehicle : FName("starter_coupe");
}
bool UUndergroundCareerSubsystem::SellVehicle(FName VehicleId,int32 Price)
{
    if(!Profile || VehicleId==FName("starter_coupe") || !OwnsVehicle(VehicleId) || Price<0) return false;
    Profile->OwnedVehicles.Remove(VehicleId);
    if(Profile->SelectedVehicle==VehicleId) Profile->SelectedVehicle=FName("starter_coupe");
    AddCredits(Price);
    SaveProfile();
    return true;
}
'@
    $careerCpp=$careerCpp.Insert($idx,$methods+$nl)
    [System.IO.File]::WriteAllText($careerCppPath,$careerCpp,$utf8)
}

$vehicleHPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundVehiclePawn.h"
$vehicleH=[System.IO.File]::ReadAllText($vehicleHPath)
if($vehicleH -notmatch 'class UStaticMesh;'){
    $vehicleH=$vehicleH.Replace("class UStaticMeshComponent;","class UStaticMeshComponent;"+$nl+"class UStaticMesh;")
}
if($vehicleH -notmatch 'StandardVehicleMesh;'){
    $vehicleH=$vehicleH.Replace("TObjectPtr<UStaticMeshComponent> BodyShell;","TObjectPtr<UStaticMeshComponent> BodyShell;"+$nl+"    UPROPERTY() TObjectPtr<UStaticMesh> StandardVehicleMesh;"+$nl+"    UPROPERTY() TObjectPtr<UStaticMesh> ElectricVehicleMesh;"+$nl+"    UPROPERTY() TObjectPtr<UStaticMesh> TaxiVehicleMesh;"+$nl+"    UPROPERTY() TObjectPtr<UStaticMesh> TruckVehicleMesh;")
}
if($vehicleH -notmatch 'VehiclePowerMultiplier='){
    $vehicleH=$vehicleH.Replace("TObjectPtr<UStaticMesh> TruckVehicleMesh;","TObjectPtr<UStaticMesh> TruckVehicleMesh;"+$nl+"    UPROPERTY(EditAnywhere, Category=""Vehicle|Performance"") float VehiclePowerMultiplier=1.0f;")
}
if($vehicleH -notmatch 'CurrentVehicleId='){
    $vehicleH=$vehicleH.Replace("VehiclePowerMultiplier=1.0f;","VehiclePowerMultiplier=1.0f;"+$nl+"    UPROPERTY() FName CurrentVehicleId=FName(""starter_coupe"");")
}
if($vehicleH -notmatch 'void PurchaseNextVehicle\(\);'){
    $vehicleH=$vehicleH.Replace("void BuyWheelPackage();","void BuyWheelPackage();"+$nl+"    void PurchaseNextVehicle();"+$nl+"    void CycleOwnedVehicle();"+$nl+"    void SellSelectedVehicle();"+$nl+"    FString GetVehicleModelName() const;")
}
if($vehicleH -notmatch 'void ApplyVehicleModel'){
    $vehicleH=$vehicleH.Replace("void ApplyDrivingForces(float DeltaSeconds);","void ApplyDrivingForces(float DeltaSeconds);"+$nl+"    void ApplyVehicleModel(FName VehicleId);")
}
[System.IO.File]::WriteAllText($vehicleHPath,$vehicleH,$utf8)

$vehicleCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"
$vehicleCpp=[System.IO.File]::ReadAllText($vehicleCppPath)
if($vehicleCpp -notmatch "ElectricVehicleMesh")
{
    $standardFinderName='StarterCar'
    $starterFinderIndex=$vehicleCpp.IndexOf('static ConstructorHelpers::FObjectFinder<UStaticMesh> StarterCar(')
    if($starterFinderIndex -lt 0){
        $standardFinderName='CarBody'
        $starterFinderIndex=$vehicleCpp.IndexOf('static ConstructorHelpers::FObjectFinder<UStaticMesh> CarBody(')
    }
    if($starterFinderIndex -lt 0){throw "Could not locate starter car asset finder"}
    if($vehicleCpp -notmatch "ElectricVehicleMesh"){
        $finderLineEnd=$vehicleCpp.IndexOf($nl,$starterFinderIndex)
        if($finderLineEnd -lt 0){throw "Could not locate end of starter car finder line"}
        $extraFinders=$nl+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> ElectricCar(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_CarroEletrico.SM_CarroEletrico"));'+$nl+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> TaxiCar(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_Taxi.SM_Taxi"));'+$nl+'    static ConstructorHelpers::FObjectFinder<UStaticMesh> UtilityTruck(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_Caminhao.SM_Caminhao"));'+$nl+'    if(ElectricCar.Succeeded()) ElectricVehicleMesh=ElectricCar.Object;'+$nl+'    if(TaxiCar.Succeeded()) TaxiVehicleMesh=TaxiCar.Object;'+$nl+'    if(UtilityTruck.Succeeded()) TruckVehicleMesh=UtilityTruck.Object;'
        $vehicleCpp=$vehicleCpp.Insert($finderLineEnd,$extraFinders)
    }
    if($vehicleCpp -notmatch "StandardVehicleMesh="){
        $vehicleCpp=$vehicleCpp.Replace('        bHasCC0BodyShell=true;','        bHasCC0BodyShell=true;'+$nl+'        StandardVehicleMesh='+$standardFinderName+'.Object;')
    }
}
$oldBegin='void AUndergroundVehiclePawn::BeginPlay() { Super::BeginPlay(); Chassis->WakeAllRigidBodies(); }'
$newBegin='void AUndergroundVehiclePawn::BeginPlay() { Super::BeginPlay(); Chassis->WakeAllRigidBodies(); if(UGameInstance* GI=GetWorld()?GetWorld()->GetGameInstance():nullptr) if(UUndergroundCareerSubsystem* Career=GI->GetSubsystem<UUndergroundCareerSubsystem>()) ApplyVehicleModel(Career->GetSelectedVehicleId()); }'
if($vehicleCpp.Contains($oldBegin)){$vehicleCpp=$vehicleCpp.Replace($oldBegin,$newBegin)}
if($vehicleCpp -notmatch "AUndergroundVehiclePawn::PurchaseNextVehicle")
{
    if($vehicleCpp -notmatch '#include "UndergroundCareerSubsystem.h"'){
        $vehicleCpp=$vehicleCpp.Replace('#include "UndergroundVehiclePawn.h"','#include "UndergroundVehiclePawn.h"'+$nl+'#include "UndergroundCareerSubsystem.h"'+$nl+'#include "Engine/GameInstance.h"')
    }
    $methods=@'
void AUndergroundVehiclePawn::ApplyVehicleModel(FName VehicleId)
{
    if(!BodyShell) return;
    UStaticMesh* SelectedMesh=nullptr;
    float Scale=4.0f;
    if(VehicleId==FName("starter_coupe")){SelectedMesh=StandardVehicleMesh;VehiclePowerMultiplier=1.0f;MaximumSpeedKmh=210.0f;LateralGrip=4.8f;SteeringTorque=210000000.0f;Chassis->SetMassOverrideInKg(NAME_None,1250.0f,true);}
    else if(VehicleId==FName("electric_coupe")){SelectedMesh=ElectricVehicleMesh;VehiclePowerMultiplier=1.12f;MaximumSpeedKmh=230.0f;LateralGrip=5.0f;SteeringTorque=215000000.0f;Chassis->SetMassOverrideInKg(NAME_None,1500.0f,true);}
    else if(VehicleId==FName("taxi_sport")){SelectedMesh=TaxiVehicleMesh;VehiclePowerMultiplier=0.95f;MaximumSpeedKmh=185.0f;LateralGrip=4.5f;SteeringTorque=200000000.0f;Chassis->SetMassOverrideInKg(NAME_None,1350.0f,true);}
    else if(VehicleId==FName("utility_truck")){SelectedMesh=TruckVehicleMesh;Scale=3.8f;VehiclePowerMultiplier=1.30f;MaximumSpeedKmh=155.0f;LateralGrip=3.5f;SteeringTorque=170000000.0f;Chassis->SetMassOverrideInKg(NAME_None,2350.0f,true);}
    if(SelectedMesh)
    {
        BodyShell->SetStaticMesh(SelectedMesh);
        BodyShell->SetRelativeScale3D(FVector(Scale));
        BodyShell->SetRelativeLocation(FVector(0.0f,0.0f,-14.0f));
        CurrentVehicleId=VehicleId;
    }
}
FString AUndergroundVehiclePawn::GetVehicleModelName() const
{
    if(CurrentVehicleId==FName("electric_coupe")) return TEXT("ELECTRIC COUPE");
    if(CurrentVehicleId==FName("taxi_sport")) return TEXT("TAXI SPORT");
    if(CurrentVehicleId==FName("utility_truck")) return TEXT("UTILITY TRUCK");
    return TEXT("CITY COUPE");
}
void AUndergroundVehiclePawn::PurchaseNextVehicle()
{
    if(!IsNearWorkshop() || !BodyShell || !GetWorld()) return;
    UUndergroundCareerSubsystem* Career=GetWorld()->GetGameInstance()->GetSubsystem<UUndergroundCareerSubsystem>();
    if(!Career) return;
    const FName ElectricId("electric_coupe"), TaxiId("taxi_sport"), TruckId("utility_truck");
    if(!Career->OwnsVehicle(ElectricId) && ElectricVehicleMesh)
    {
        if(Career->PurchaseVehicle(ElectricId,18000)){Career->SelectVehicle(ElectricId);ApplyVehicleModel(ElectricId);}
        return;
    }
    if(!Career->OwnsVehicle(TaxiId) && TaxiVehicleMesh)
    {
        if(Career->PurchaseVehicle(TaxiId,22000)){Career->SelectVehicle(TaxiId);ApplyVehicleModel(TaxiId);}
        return;
    }
    if(!Career->OwnsVehicle(TruckId) && TruckVehicleMesh)
    {
        if(Career->PurchaseVehicle(TruckId,28000)){Career->SelectVehicle(TruckId);ApplyVehicleModel(TruckId);}
        return;
    }
}
void AUndergroundVehiclePawn::CycleOwnedVehicle()
{
    if(!IsNearWorkshop() || !GetWorld()) return;
    UUndergroundCareerSubsystem* Career=GetWorld()->GetGameInstance()->GetSubsystem<UUndergroundCareerSubsystem>();
    if(!Career) return;
    TArray<FName> Catalog={FName("starter_coupe"),FName("electric_coupe"),FName("taxi_sport"),FName("utility_truck")};
    const int32 CurrentIndex=FMath::Max(0,Catalog.IndexOfByKey(Career->GetSelectedVehicleId()));
    for(int32 Step=1;Step<=Catalog.Num();++Step)
    {
        const FName Candidate=Catalog[(CurrentIndex+Step)%Catalog.Num()];
        if(Career->OwnsVehicle(Candidate)){Career->SelectVehicle(Candidate);ApplyVehicleModel(Candidate);return;}
    }
}
void AUndergroundVehiclePawn::SellSelectedVehicle()
{
    if(!IsNearWorkshop() || !GetWorld()) return;
    UUndergroundCareerSubsystem* Career=GetWorld()->GetGameInstance()->GetSubsystem<UUndergroundCareerSubsystem>();
    if(!Career) return;
    const FName Selected=Career->GetSelectedVehicleId();
    int32 SalePrice=0;
    if(Selected==FName("electric_coupe")) SalePrice=12600;
    else if(Selected==FName("taxi_sport")) SalePrice=15400;
    else if(Selected==FName("utility_truck")) SalePrice=19600;
    if(SalePrice>0 && Career->SellVehicle(Selected,SalePrice)) ApplyVehicleModel(FName("starter_coupe"));
}
'@
    $anchor='void AUndergroundVehiclePawn::BuyEngineUpgrade()'
    $idx=$vehicleCpp.IndexOf($anchor)
    if($idx -lt 0){throw "Could not locate vehicle upgrade methods for dealership"}
    $vehicleCpp=$vehicleCpp.Insert($idx,$methods+$nl)
}
if($vehicleCpp -notmatch 'TEXT\("BuyVehicle"\)'){
    $vehicleCpp=$vehicleCpp.Replace('Input->BindAction(TEXT("WheelPackage"), IE_Pressed, this, &AUndergroundVehiclePawn::BuyWheelPackage);','Input->BindAction(TEXT("WheelPackage"), IE_Pressed, this, &AUndergroundVehiclePawn::BuyWheelPackage);'+$nl+'    Input->BindAction(TEXT("BuyVehicle"), IE_Pressed, this, &AUndergroundVehiclePawn::PurchaseNextVehicle);'+$nl+'    Input->BindAction(TEXT("CycleVehicle"), IE_Pressed, this, &AUndergroundVehiclePawn::CycleOwnedVehicle);'+$nl+'    Input->BindAction(TEXT("SellVehicle"), IE_Pressed, this, &AUndergroundVehiclePawn::SellSelectedVehicle);')
}
$vehicleCpp=$vehicleCpp.Replace('Chassis->AddForce(Forward * DriveForce * Limiter * NitroMultiplier * DamageMultiplier * FuelMultiplier);','Chassis->AddForce(Forward * DriveForce * VehiclePowerMultiplier * Limiter * NitroMultiplier * DamageMultiplier * FuelMultiplier);')
[System.IO.File]::WriteAllText($vehicleCppPath,$vehicleCpp,$utf8)

$inputPath=Join-Path $root "Config/DefaultInput.ini"
$input=[System.IO.File]::ReadAllText($inputPath)
if($input -notmatch "ActionName=""BuyVehicle"""){
    $input+=$nl+'[/Script/Engine.InputSettings]'+$nl+'+ActionMappings=(ActionName="BuyVehicle",Key=B)'+$nl+'+ActionMappings=(ActionName="CycleVehicle",Key=M)'+$nl+'+ActionMappings=(ActionName="SellVehicle",Key=V)'+$nl
    [System.IO.File]::WriteAllText($inputPath,$input,$utf8)
}

$hudPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"
$hud=[System.IO.File]::ReadAllText($hudPath)
if(!$hud.Contains("DEALER: B BUY"))
{
    $close=$hud.LastIndexOf("}")
    if($close -lt 0){throw "Could not locate HUD closing brace for dealership controls"}
    $line='    Canvas->SetDrawColor(FColor(255,215,140));'+$nl+'    Canvas->DrawText(Font,FString::Printf(TEXT("VEHICLE  %s  |  DEALER: B BUY / M SWITCH / V SELL"),*Car->GetVehicleModelName()),42.0f,630.0f,0.30f,0.30f);'+$nl
    $hud=$hud.Insert($close,$line)
    [System.IO.File]::WriteAllText($hudPath,$hud,$utf8)
}
Write-Host "UNDERGROUND Module 28 installed: persistent vehicle purchases, selection and resale at workshops and pit garage."
