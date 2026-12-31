# UNDERGROUND UE 5.9 - Module 11: direct gameplay controls for upgrades, paint and police heat
$ErrorActionPreference = "Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$nl=[Environment]::NewLine
$headerPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundVehiclePawn.h"
$header=[System.IO.File]::ReadAllText($headerPath)
if ($header -notmatch "BuyEngineUpgrade") {
    $header=$header.Replace("UFUNCTION(BlueprintCallable, Category=""Vehicle"") void ResetVehicle();","UFUNCTION(BlueprintCallable, Category=""Vehicle"") void ResetVehicle();"+$nl+"    void BuyEngineUpgrade();"+$nl+"    void BuyTireUpgrade();"+$nl+"    void RaiseWantedHeat();"+$nl+"    void CyclePaintColor();"+$nl+"    int32 GetWantedLevel() const;"+$nl+"    int32 GetEngineUpgradeLevel() const;"+$nl+"    int32 GetTireUpgradeLevel() const;")
    [System.IO.File]::WriteAllText($headerPath,$header,$utf8)
}
$cppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"
$cpp=[System.IO.File]::ReadAllText($cppPath)
if ($cpp -notmatch "BuyEngineUpgrade") {
    $cpp=$cpp.Replace('    Input->BindAction(TEXT("ResetCar"), IE_Pressed, this, &AUndergroundVehiclePawn::ResetVehicle);','    Input->BindAction(TEXT("ResetCar"), IE_Pressed, this, &AUndergroundVehiclePawn::ResetVehicle);'+$nl+'    Input->BindAction(TEXT("EngineUpgrade"), IE_Pressed, this, &AUndergroundVehiclePawn::BuyEngineUpgrade);'+$nl+'    Input->BindAction(TEXT("TireUpgrade"), IE_Pressed, this, &AUndergroundVehiclePawn::BuyTireUpgrade);'+$nl+'    Input->BindAction(TEXT("RaiseHeat"), IE_Pressed, this, &AUndergroundVehiclePawn::RaiseWantedHeat);'+$nl+'    Input->BindAction(TEXT("CyclePaint"), IE_Pressed, this, &AUndergroundVehiclePawn::CyclePaintColor);')
    $methods=@'
void AUndergroundVehiclePawn::BuyEngineUpgrade()
{
    if (Customization) Customization->PurchaseEngineUpgrade(2500);
}
void AUndergroundVehiclePawn::BuyTireUpgrade()
{
    if (Customization) Customization->PurchaseTireUpgrade(2000);
}
void AUndergroundVehiclePawn::RaiseWantedHeat()
{
    if (Wanted) Wanted->AddHeat(35.0f);
}
void AUndergroundVehiclePawn::CyclePaintColor()
{
    if (!Customization) return;
    static const FLinearColor Colors[]={FLinearColor(0.04f,0.62f,0.92f),FLinearColor(0.88f,0.08f,0.06f),FLinearColor(0.12f,0.78f,0.32f),FLinearColor(0.08f,0.08f,0.10f),FLinearColor(0.92f,0.72f,0.12f)};
    static int32 ColorIndex=0;
    ColorIndex=(ColorIndex+1)%UE_ARRAY_COUNT(Colors);
    Customization->SetPaintColor(Colors[ColorIndex]);
}
int32 AUndergroundVehiclePawn::GetWantedLevel() const { return Wanted?Wanted->GetWantedLevel():0; }
int32 AUndergroundVehiclePawn::GetEngineUpgradeLevel() const { return Customization?Customization->GetEngineLevel():0; }
int32 AUndergroundVehiclePawn::GetTireUpgradeLevel() const { return Customization?Customization->GetTireLevel():0; }
'@
    $cpp=$cpp.Replace("float AUndergroundVehiclePawn::GetSpeedKmh() const",$methods+$nl+"float AUndergroundVehiclePawn::GetSpeedKmh() const")
    [System.IO.File]::WriteAllText($cppPath,$cpp,$utf8)
}
$inputPath=Join-Path $root "Config/DefaultInput.ini"
$input=[System.IO.File]::ReadAllText($inputPath)
$maps=@(
'+ActionMappings=(ActionName="EngineUpgrade",Key=One)',
'+ActionMappings=(ActionName="TireUpgrade",Key=Two)',
'+ActionMappings=(ActionName="RaiseHeat",Key=P)',
'+ActionMappings=(ActionName="CyclePaint",Key=C)'
)
foreach ($map in $maps) { if ($input -notmatch [regex]::Escape($map)) { $input+=$nl+$map } }
[System.IO.File]::WriteAllText($inputPath,$input,$utf8)
$hudPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"
$hud=[System.IO.File]::ReadAllText($hudPath)
if ($hud -notmatch "ENGINE UPGRADE") {
    $needle='            Canvas->DrawText(Font,FString::Printf(TEXT("CREDITS  $%d   LEVEL %d   REP %d"),Career->GetCredits(),Career->GetLevel(),Career->GetReputation()),42.0f,252.0f,0.34f,0.34f);'
    $replacement=$needle+$nl+'            Canvas->SetDrawColor(FColor(190,205,220));'+$nl+'            Canvas->DrawText(Font,FString::Printf(TEXT("ENGINE UPGRADE %d/5  [1]   TIRES %d/5  [2]   PAINT [C]   POLICE HEAT [P]"),Car->GetEngineUpgradeLevel(),Car->GetTireUpgradeLevel()),42.0f,284.0f,0.30f,0.30f);'+$nl+'            Canvas->DrawText(Font,FString::Printf(TEXT("WANTED LEVEL  %d / 5"),Car->GetWantedLevel()),42.0f,312.0f,0.30f,0.30f);'
    $hud=$hud.Replace($needle,$replacement)
    [System.IO.File]::WriteAllText($hudPath,$hud,$utf8)
}
Write-Host "UNDERGROUND Module 11 installed: in-game engine/tire upgrades, paint cycling and police heat controls."
