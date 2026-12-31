# UNDERGROUND UE 5.9 - Module 16: automatic night lighting
$ErrorActionPreference="Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$nl=[Environment]::NewLine
$cppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundDayNightCycle.cpp"
$cpp=[System.IO.File]::ReadAllText($cppPath)
if($cpp -notmatch "VehicleLights"){
    $cpp=$cpp.Replace('#include "Components/SkyLightComponent.h"','#include "Components/SkyLightComponent.h"'+$nl+'#include "Components/PointLightComponent.h"'+$nl+'#include "GameFramework/PlayerController.h"'+$nl+'#include "GameFramework/Pawn.h"'+$nl+'#include "Engine/World.h"')
    $needle='    SkyLight->SetIntensity(FMath::Lerp(0.18f,1.15f,Daylight));'
    $addition=@'
    SkyLight->SetIntensity(FMath::Lerp(0.18f,1.15f,Daylight));
    const bool bNight=TimeOfDayHours<6.5f || TimeOfDayHours>18.5f;
    if(GetWorld())
    {
        APlayerController* PC=GetWorld()->GetFirstPlayerController();
        APawn* Player=PC?PC->GetPawn():nullptr;
        if(Player)
        {
            TArray<UPointLightComponent*> VehicleLights;
            Player->GetComponents<UPointLightComponent>(VehicleLights);
            for(UPointLightComponent* Light:VehicleLights) if(Light) Light->SetVisibility(bNight);
        }
    }
'@
    $cpp=$cpp.Replace($needle,$addition)
    [System.IO.File]::WriteAllText($cppPath,$cpp,$utf8)
}
Write-Host "UNDERGROUND Module 16 installed: vehicle headlights and tail lights switch on automatically at night."
