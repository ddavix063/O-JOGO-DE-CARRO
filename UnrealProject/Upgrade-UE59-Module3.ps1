# UNDERGROUND UE 5.9 - Module 3 telemetry upgrade
$ErrorActionPreference = "Stop"
$root = Join-Path (Get-Location) "UnrealProject"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$nl = [Environment]::NewLine

$headerPath = Join-Path $root "Source/UndergroundGame/Public/UndergroundVehiclePawn.h"
$header = [System.IO.File]::ReadAllText($headerPath)
$header = $header.Replace("float GetSpeedKmh() const;", "float GetSpeedKmh() const;"+$nl+"    float GetEngineRPM() const;"+$nl+"    int32 GetCurrentGear() const;")
[System.IO.File]::WriteAllText($headerPath,$header,$utf8)

$cppPath = Join-Path $root "Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"
$cpp = [System.IO.File]::ReadAllText($cppPath)
$needle = "float AUndergroundVehiclePawn::GetSpeedKmh() const"
$insert = "float AUndergroundVehiclePawn::GetEngineRPM() const { return Engine ? Engine->GetRPM() : 0.0f; }"+$nl+"int32 AUndergroundVehiclePawn::GetCurrentGear() const { return Engine ? Engine->GetGear() : 1; }"+$nl
if ($cpp -notmatch "GetEngineRPM") { $cpp = $cpp.Replace($needle,$insert+$needle) }
[System.IO.File]::WriteAllText($cppPath,$cpp,$utf8)

$hudCpp = @'
#include "UndergroundHUD.h"
#include "UndergroundVehiclePawn.h"
#include "Engine/Canvas.h"
#include "GameFramework/PlayerController.h"
#include "Engine/Font.h"
#include "Engine/Engine.h"
void AUndergroundHUD::DrawHUD()
{
    Super::DrawHUD();
    const AUndergroundVehiclePawn* Car=Cast<AUndergroundVehiclePawn>(GetOwningPlayerController() ? GetOwningPlayerController()->GetPawn() : nullptr);
    if (!Car || !Canvas || !GEngine) return;
    UFont* Font=GEngine->GetLargeFont();
    if (!Font) return;
    const float RPM=Car->GetEngineRPM();
    const float RPMFill=FMath::Clamp(RPM/6800.0f,0.0f,1.0f);
    Canvas->SetDrawColor(FColor(235,245,255));
    Canvas->DrawText(Font,FString::Printf(TEXT("%03.0f KM/H"),Car->GetSpeedKmh()),42.0f,38.0f,0.75f,0.75f);
    const FString Gear=Car->GetCurrentGear()<0?TEXT("R"):FString::FromInt(Car->GetCurrentGear());
    Canvas->DrawText(Font,FString::Printf(TEXT("GEAR %s    RPM %04.0f"),*Gear,RPM),42.0f,88.0f,0.48f,0.48f);
    Canvas->SetDrawColor(FColor(30,45,58,220));
    Canvas->DrawRect(FVector2D(42.0f,126.0f),240.0f,9.0f);
    Canvas->SetDrawColor(FColor(35,205,245,235));
    Canvas->DrawRect(FVector2D(42.0f,126.0f),240.0f*RPMFill,9.0f);
    Canvas->SetDrawColor(FColor(190,205,220));
    Canvas->DrawText(Font,TEXT("UNDERGROUND  |  W/S GAS  A/D STEER  SPACE BRAKE  SHIFT HANDBRAKE  R RESET"),42.0f,148.0f,0.28f,0.28f);
}
'@
[System.IO.File]::WriteAllText((Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"),$hudCpp,$utf8)
Write-Host "UNDERGROUND Module 3 installed: live speed, gear, RPM and rev bar."
