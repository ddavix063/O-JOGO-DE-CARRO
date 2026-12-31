# UNDERGROUND UE 5.9 - Module 26: four-wheel raycast suspension
$ErrorActionPreference="Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$nl=[Environment]::NewLine

$headerPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundVehiclePawn.h"
$header=[System.IO.File]::ReadAllText($headerPath)
if($header -notmatch "ApplySuspensionForces"){
    $header=$header.Replace("void ApplyDrivingForces(float DeltaSeconds);","void ApplySuspensionForces();"+$nl+"    void ApplyDrivingForces(float DeltaSeconds);")
}
if($header -notmatch "GetWheelContactCount"){
    $header=$header.Replace("float GetSpeedKmh() const;","float GetSpeedKmh() const;"+$nl+"    UFUNCTION(BlueprintPure, Category=""Vehicle|Suspension"") int32 GetWheelContactCount() const { return WheelContactCount; }")
}
if($header -notmatch "WheelContactCount"){
    $header=$header.Replace("float WheelSpinAngle = 0.0f;","float WheelSpinAngle = 0.0f;"+$nl+"    UPROPERTY() int32 WheelContactCount=0;")
}
[System.IO.File]::WriteAllText($headerPath,$header,$utf8)

$cppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"
$cpp=[System.IO.File]::ReadAllText($cppPath)
$cpp=$cpp.Replace('FVector(135.0f, -92.0f, -25.0f)','FVector(135.0f, -92.0f, 8.0f)')
$cpp=$cpp.Replace('FVector(135.0f, 92.0f, -25.0f)','FVector(135.0f, 92.0f, 8.0f)')
$cpp=$cpp.Replace('FVector(-135.0f, -92.0f, -25.0f)','FVector(-135.0f, -92.0f, 8.0f)')
$cpp=$cpp.Replace('FVector(-135.0f, 92.0f, -25.0f)','FVector(-135.0f, 92.0f, 8.0f)')
if($cpp -notmatch '#include "CollisionQueryParams.h"'){
    $cpp=$cpp.Replace('#include "Components/StaticMeshComponent.h"','#include "Components/StaticMeshComponent.h"'+$nl+'#include "CollisionQueryParams.h"'+$nl+'#include "Engine/World.h"')
}
if($cpp -notmatch "AUndergroundVehiclePawn::ApplySuspensionForces"){
    $method=@'
void AUndergroundVehiclePawn::ApplySuspensionForces()
{
    if(!Chassis || !Chassis->IsSimulatingPhysics() || !GetWorld()) return;
    WheelContactCount=0;
    const FVector Up=Chassis->GetUpVector();
    FCollisionQueryParams QueryParams(SCENE_QUERY_STAT(UndergroundWheelSuspension),false,this);
    QueryParams.AddIgnoredActor(this);
    for(UStaticMeshComponent* Wheel:WheelMeshes)
    {
        if(!Wheel) continue;
        const FVector WheelMount=Wheel->GetComponentLocation();
        const FVector TraceEnd=WheelMount-Up*110.0f;
        FHitResult Hit;
        if(!GetWorld()->LineTraceSingleByChannel(Hit,WheelMount,TraceEnd,ECC_Visibility,QueryParams)) continue;
        ++WheelContactCount;
        const float Distance=FVector::Dist(WheelMount,Hit.ImpactPoint);
        const float CompressionCm=FMath::Clamp(45.0f-Distance,0.0f,45.0f);
        const FVector PointVelocity=Chassis->GetPhysicsLinearVelocityAtPoint(WheelMount);
        const float VerticalSpeedMeters=FVector::DotProduct(PointVelocity,Up)*0.01f;
        const float QuarterMass=Chassis->GetMass()*0.25f;
        const float SpringStiffness=FMath::Max(9000.0f,(QuarterMass*9.81f)/0.23f);
        const float SuspensionDamping=2.0f*FMath::Sqrt(SpringStiffness*QuarterMass)*0.65f;
        const float SpringForceNewtons=FMath::Clamp(CompressionCm*0.01f*SpringStiffness-VerticalSpeedMeters*SuspensionDamping,0.0f,10000.0f);
        const float SpringForce=SpringForceNewtons*100.0f;
        if(SpringForce>0.0f) Chassis->AddForceAtLocation(Up*SpringForce,WheelMount);
    }
}
'@
    $anchor='void AUndergroundVehiclePawn::ApplyDrivingForces(float DeltaSeconds)'
    if(!$cpp.Contains($anchor)){throw "Could not locate vehicle force method"}
    $cpp=$cpp.Replace($anchor,$method+$nl+$anchor)
}
if($cpp -notmatch 'ApplySuspensionForces\(\);'){
    $needle='    if (!Chassis || !Chassis->IsSimulatingPhysics()) return;'
    if(!$cpp.Contains($needle)){throw "Could not locate driving-force guard for suspension call"}
    $cpp=$cpp.Replace($needle,$needle+$nl+'    ApplySuspensionForces();')
}
[System.IO.File]::WriteAllText($cppPath,$cpp,$utf8)

$hudPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"
$hud=[System.IO.File]::ReadAllText($hudPath)
if(!$hud.Contains("WHEEL CONTACT")){
    $close=$hud.LastIndexOf("}")
    if($close -lt 0){throw "Could not locate DrawHUD closing brace for suspension telemetry"}
    $line='    Canvas->SetDrawColor(FColor(150,220,255));'+$nl+'    Canvas->DrawText(Font,FString::Printf(TEXT("WHEEL CONTACT  %d / 4"),Car->GetWheelContactCount()),42.0f,590.0f,0.30f,0.30f);'+$nl
    $hud=$hud.Insert($close,$line)
}
[System.IO.File]::WriteAllText($hudPath,$hud,$utf8)
Write-Host "UNDERGROUND Module 26 installed: four-wheel raycast suspension and contact telemetry."
