# UNDERGROUND UE 5.9 - Module 20: repeatable delivery contracts
$ErrorActionPreference="Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$nl=[Environment]::NewLine

$missionHPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundDeliveryMission.h"
$missionH=[System.IO.File]::ReadAllText($missionHPath)
if($missionH -notmatch "StartNextDelivery"){
    $missionH=$missionH.Replace("float GetDistanceToObjective() const;","float GetDistanceToObjective() const;"+$nl+"    void StartNextDelivery();")
    [System.IO.File]::WriteAllText($missionHPath,$missionH,$utf8)
}
$missionCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundDeliveryMission.cpp"
$missionCpp=[System.IO.File]::ReadAllText($missionCppPath)
if($missionCpp -notmatch "AUndergroundDeliveryMission::StartNextDelivery"){
    $method=@'
void AUndergroundDeliveryMission::StartNextDelivery()
{
    if(State!=EUndergroundDeliveryState::Delivered) return;
    FRandomStream RouteRandom(FMath::Rand());
    const auto MakeRoadObjective=[&RouteRandom]() -> FVector
    {
        const int32 StreetIndex=RouteRandom.RandRange(0,5);
        const float StreetCenter=-6000.0f+StreetIndex*2400.0f;
        const float Along=RouteRandom.FRandRange(-5400.0f,5400.0f);
        const float Lane=RouteRandom.FRandRange(-350.0f,350.0f);
        return RouteRandom.RandRange(0,1)==0?FVector(Along,StreetCenter+Lane,100.0f):FVector(StreetCenter+Lane,Along,100.0f);
    };
    PickupLocation=MakeRoadObjective();
    DropoffLocation=PickupLocation;
    for(int32 Attempt=0;Attempt<16 && FVector::Dist2D(PickupLocation,DropoffLocation)<2600.0f;++Attempt)
        DropoffLocation=MakeRoadObjective();
    State=EUndergroundDeliveryState::WaitingForPickup;
    UpdateObjectiveVisuals();
    SetActorTickEnabled(true);
}
'@
    $missionCpp=$missionCpp.Replace('void AUndergroundDeliveryMission::UpdateObjectiveVisuals()',$method+$nl+'void AUndergroundDeliveryMission::UpdateObjectiveVisuals()')
    $missionCpp=$missionCpp.Replace('    PickupMarker->SetVisibility(State==EUndergroundDeliveryState::WaitingForPickup,true);','    PickupMarker->SetRelativeLocation(PickupLocation);'+$nl+'    DropoffMarker->SetRelativeLocation(DropoffLocation);'+$nl+'    PickupMarker->SetVisibility(State==EUndergroundDeliveryState::WaitingForPickup,true);')
    [System.IO.File]::WriteAllText($missionCppPath,$missionCpp,$utf8)
}
$vehicleHPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundVehiclePawn.h"
$vehicleH=[System.IO.File]::ReadAllText($vehicleHPath)
if($vehicleH -notmatch "AcceptNextDelivery"){$vehicleH=$vehicleH.Replace("void RefuelAtStation();","void RefuelAtStation();"+$nl+"    void AcceptNextDelivery();")}
[System.IO.File]::WriteAllText($vehicleHPath,$vehicleH,$utf8)
$vehicleCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"
$vehicleCpp=[System.IO.File]::ReadAllText($vehicleCppPath)
if($vehicleCpp -notmatch '#include "UndergroundDeliveryMission.h"'){
    $vehicleCpp=$vehicleCpp.Replace('#include "UndergroundVehiclePawn.h"','#include "UndergroundVehiclePawn.h"'+$nl+'#include "UndergroundDeliveryMission.h"'+$nl+'#include "EngineUtils.h"')
}
if($vehicleCpp -notmatch 'ActionName="DeliveryAccept"'){
    $vehicleCpp=$vehicleCpp.Replace('Input->BindAction(TEXT("RefuelCar"), IE_Pressed, this, &AUndergroundVehiclePawn::RefuelAtStation);','Input->BindAction(TEXT("RefuelCar"), IE_Pressed, this, &AUndergroundVehiclePawn::RefuelAtStation);'+$nl+'    Input->BindAction(TEXT("DeliveryAccept"), IE_Pressed, this, &AUndergroundVehiclePawn::AcceptNextDelivery);')
}
if($vehicleCpp -notmatch "void AUndergroundVehiclePawn::AcceptNextDelivery"){
    $method=@'
void AUndergroundVehiclePawn::AcceptNextDelivery()
{
    if(!GetWorld()) return;
    for(TActorIterator<AUndergroundDeliveryMission> It(GetWorld());It;++It)
    {
        if(It->GetDeliveryState()==EUndergroundDeliveryState::Delivered) It->StartNextDelivery();
        break;
    }
}
'@
    $vehicleCpp += $nl+$method+$nl
}
[System.IO.File]::WriteAllText($vehicleCppPath,$vehicleCpp,$utf8)
$inputPath=Join-Path $root "Config/DefaultInput.ini"
$input=[System.IO.File]::ReadAllText($inputPath)
if($input -notmatch 'ActionName="DeliveryAccept"'){$input+=$nl+'+ActionMappings=(ActionName="DeliveryAccept",Key=E)'}
[System.IO.File]::WriteAllText($inputPath,$input,$utf8)
$hudPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"
$hud=[System.IO.File]::ReadAllText($hudPath)
if($hud -notmatch "NEXT DELIVERY \[E\]"){
    $needle='        Canvas->DrawText(Font,FString::Printf(TEXT("DELIVERY  %s  |  %0.0f M"),Stage,Distance),42.0f,380.0f,0.34f,0.34f);'
    $line='        if(State==EUndergroundDeliveryState::Delivered) Canvas->DrawText(Font,TEXT("NEXT DELIVERY [E]"),42.0f,500.0f,0.32f,0.32f);'
    if($hud.Contains($needle)){$hud=$hud.Replace($needle,$needle+$nl+$line)}
    [System.IO.File]::WriteAllText($hudPath,$hud,$utf8)
}
Write-Host "UNDERGROUND Module 20 installed: repeatable random delivery contracts with an in-game accept key."
