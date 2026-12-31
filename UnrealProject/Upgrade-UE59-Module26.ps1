# UNDERGROUND UE 5.9 - Module 26: four-wheel raycast suspension
$ErrorActionPreference="Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$nl=[Environment]::NewLine
$headerPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundVehiclePawn.h"
$header=[System.IO.File]::ReadAllText($headerPath)
if($header -notmatch "ApplySuspensionForces"){
    $header=$header.Replace("void ApplyDrivingForces(float DeltaSeconds);","void ApplySuspensionForces();"+$nl+"    void ApplyDrivingForces(float DeltaSeconds);")
    $header=$header.Replace("float GetSpeedKmh() const;","float GetSpeedKmh() const;"+$nl+"    int32 GetWheelContactCount() const { return WheelContactCount; }")
    $header=$header.Replace("float WheelSpinAngle = 0.0f;","float WheelSpinAngle = 0.0f;"+$nl+"    int32 WheelContactCount=0;")
    [System.IO.File]::WriteAllText($headerPath,$header,$utf8)
}
$cppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"
$cpp=[System.IO.File]::ReadAllText($cppPath)
if($cpp -notmatch "AUndergroundVehiclePawn::ApplySuspensionForces"){
    $method=@'
void AUndergroundVehiclePawn::ApplySuspensionForces()
{
    if(!Chassis || !Chassis->IsSimulatingPhysics() || !GetWorld()) return;
    const FVector WheelMounts[4]={
        FVector(135.0f,-92.0f,-25.0f),FVector(135.0f,92.0f,-25.0f),
        FVector(-135.0f,-92.0f,-25.0f),FVector(-135.0f,92.0f,-25.0f)
    };
    constexpr float RestLength=35.0f;
    constexpr float MaxLength=65.0f;
    constexpr float SpringStiffness=20000.0f;
    constexpr float SuspensionDamping=2400.0f;
    const FVector Up=FVector::UpVector;
    FCollisionQueryParams QueryParams(FName(TEXT("UndergroundWheelSuspension")),false);
    QueryParams.AddIgnoredActor(this);
    WheelContactCount=0;
    for(int32 I=0;I<4;++I)
    {
        const FVector WorldMount=Chassis->GetComponentTransform().TransformPosition(WheelMounts[I]);
        const FVector TraceEnd=WorldMount-Up*MaxLength;
        FHitResult Hit;
        if(!GetWorld()->LineTraceSingleByChannel(Hit,WorldMount,TraceEnd,ECC_Visibility,QueryParams)) continue;
        ++WheelContactCount;
        const float Compression=FMath::Clamp(RestLength-Hit.Distance,0.0f,RestLength);
        const float VerticalVelocity=FVector::DotProduct(Chassis->GetPhysicsLinearVelocityAtPoint(WorldMount),Up);
        const float SpringForce=FMath::Max(0.0f,SpringStiffness*Compression-SuspensionDamping*VerticalVelocity);
        if(SpringForce>0.0f) Chassis->AddForceAtLocation(Up*SpringForce,WorldMount);
    }
}
'@
    $needle='void AUndergroundVehiclePawn::ApplyDrivingForces(float DeltaSeconds)'
    if(!$cpp.Contains($needle)){throw "Could not locate vehicle force method"}
    $cpp=$cpp.Replace($needle,$method+$nl+$needle)
    $cpp=$cpp.Replace('    if (!Chassis || !Chassis->IsSimulatingPhysics()) return;','    if (!Chassis || !Chassis->IsSimulatingPhysics()) return;'+$nl+'    ApplySuspensionForces();')
    [System.IO.File]::WriteAllText($cppPath,$cpp,$utf8)
}
$hudPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"
$hud=[System.IO.File]::ReadAllText($hudPath)
if(!$hud.Contains("WHEEL CONTACT")){
    $close=$hud.LastIndexOf("}")
    if($close -lt 0){throw "Could not locate DrawHUD closing brace for suspension telemetry"}
    $line=$nl+'    Canvas->SetDrawColor(FColor(150,220,255));'+$nl+'    Canvas->DrawText(Font,FString::Printf(TEXT("WHEEL CONTACT  %d/4"),Car->GetWheelContactCount()),42.0f,590.0f,0.30f,0.30f);'+$nl
    $hud=$hud.Insert($close,$line)
    [System.IO.File]::WriteAllText($hudPath,$hud,$utf8)
}
Write-Host "UNDERGROUND Module 26 installed: independent four-wheel spring/damper forces and contact telemetry."
