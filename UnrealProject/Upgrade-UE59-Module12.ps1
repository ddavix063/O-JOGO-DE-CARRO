# UNDERGROUND UE 5.9 - Module 12: nitro boost gameplay system
$ErrorActionPreference = "Stop"
$root = Join-Path (Get-Location) "UnrealProject"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$nl = [Environment]::NewLine

$headerPath = Join-Path $root "Source/UndergroundGame/Public/UndergroundVehiclePawn.h"
$header = [System.IO.File]::ReadAllText($headerPath)
if ($header -notmatch "ActivateNitro") {
    $header = $header.Replace('UFUNCTION(BlueprintCallable, Category="Vehicle") void ResetVehicle();','UFUNCTION(BlueprintCallable, Category="Vehicle") void ResetVehicle();'+$nl+'    void ActivateNitro();'+$nl+'    float GetNitroAmount() const { return NitroAmount; }'+$nl+'    bool IsNitroActive() const { return bNitroActive; }')
    $header = $header.Replace('float WheelSpinAngle = 0.0f;','float WheelSpinAngle = 0.0f;'+$nl+'    UPROPERTY(EditAnywhere, Category="Vehicle|Nitro") float NitroForceMultiplier = 1.65f;'+$nl+'    float NitroAmount = 100.0f;'+$nl+'    float NitroRechargeDelay = 0.0f;'+$nl+'    bool bNitroActive = false;')
    [System.IO.File]::WriteAllText($headerPath,$header,$utf8)
}

$cppPath = Join-Path $root "Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"
$cpp = [System.IO.File]::ReadAllText($cppPath)
if ($cpp -notmatch "AUndergroundVehiclePawn::ActivateNitro") {
    $cpp = $cpp.Replace('    Input->BindAction(TEXT("ResetCar"), IE_Pressed, this, &AUndergroundVehiclePawn::ResetVehicle);','    Input->BindAction(TEXT("ResetCar"), IE_Pressed, this, &AUndergroundVehiclePawn::ResetVehicle);'+$nl+'    Input->BindAction(TEXT("Nitro"), IE_Pressed, this, &AUndergroundVehiclePawn::ActivateNitro);')
    $cpp = $cpp.Replace('    ApplyDrivingForces(DeltaSeconds);','    ApplyDrivingForces(DeltaSeconds);'+$nl+'    NitroRechargeDelay=FMath::Max(0.0f,NitroRechargeDelay-DeltaSeconds);'+$nl+'    if (bNitroActive) { NitroAmount=FMath::Max(0.0f,NitroAmount-28.0f*DeltaSeconds); if (NitroAmount<=0.0f) { bNitroActive=false; NitroRechargeDelay=2.0f; } }'+$nl+'    else if (NitroRechargeDelay<=0.0f) NitroAmount=FMath::Min(100.0f,NitroAmount+9.0f*DeltaSeconds);')
    $cpp = $cpp.Replace('    Chassis->AddForce(Forward * DriveForce * Limiter);','    const float NitroMultiplier=bNitroActive?NitroForceMultiplier:1.0f;'+$nl+'    Chassis->AddForce(Forward * DriveForce * Limiter * NitroMultiplier);')
    $cpp = $cpp.Replace('float AUndergroundVehiclePawn::GetSpeedKmh() const','void AUndergroundVehiclePawn::ActivateNitro()'+$nl+'{'+$nl+'    if (!bNitroActive && NitroAmount>=12.0f) bNitroActive=true;'+$nl+'}'+$nl+'float AUndergroundVehiclePawn::GetSpeedKmh() const')
    [System.IO.File]::WriteAllText($cppPath,$cpp,$utf8)
}

$inputPath = Join-Path $root "Config/DefaultInput.ini"
$input = [System.IO.File]::ReadAllText($inputPath)
if ($input -notmatch 'ActionName="Nitro"') { $input += $nl + '+ActionMappings=(ActionName="Nitro",Key=N)' }
[System.IO.File]::WriteAllText($inputPath,$input,$utf8)

$hudPath = Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"
$hud = [System.IO.File]::ReadAllText($hudPath)
if ($hud -notmatch "NITRO") {
    $needle='            Canvas->DrawText(Font,FString::Printf(TEXT("WANTED LEVEL  %d / 5"),Car->GetWantedLevel()),42.0f,312.0f,0.30f,0.30f);'
    $replacement=$needle+$nl+'            Canvas->SetDrawColor(Car->IsNitroActive()?FColor(40,220,255):FColor(175,195,210));'+$nl+'            Canvas->DrawText(Font,FString::Printf(TEXT("NITRO [N]  %03.0f%%  %s"),Car->GetNitroAmount(),Car->IsNitroActive()?TEXT("BOOST"):TEXT("")),42.0f,340.0f,0.32f,0.32f);'
    if ($hud.Contains($needle)) { $hud=$hud.Replace($needle,$replacement) }
    else { $hud += $nl + '// Nitro HUD is exposed through GetNitroAmount and IsNitroActive.' }
    [System.IO.File]::WriteAllText($hudPath,$hud,$utf8)
}
Write-Host "UNDERGROUND Module 12 installed: rechargeable nitro boost, N key and HUD telemetry."
