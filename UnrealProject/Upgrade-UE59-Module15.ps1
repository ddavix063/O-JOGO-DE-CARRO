# UNDERGROUND UE 5.9 - Module 15: detailed car body and lighting
$ErrorActionPreference="Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$nl=[Environment]::NewLine
$headerPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundVehiclePawn.h"
$header=[System.IO.File]::ReadAllText($headerPath)
if($header -notmatch "BodyDetails"){
    $header=$header.Replace("class UCameraComponent;","class UCameraComponent;"+$nl+"class UPointLightComponent;")
    $header=$header.Replace("TArray<TObjectPtr<UStaticMeshComponent>> WheelMeshes;","TArray<TObjectPtr<UStaticMeshComponent>> WheelMeshes;"+$nl+"    UPROPERTY(VisibleAnywhere, Category=""Vehicle|Visuals"") TArray<TObjectPtr<UStaticMeshComponent>> BodyDetails;"+$nl+"    UPROPERTY(VisibleAnywhere, Category=""Vehicle|Visuals"") TObjectPtr<UStaticMeshComponent> BodyShell;"+$nl+"    UPROPERTY(VisibleAnywhere, Category=""Vehicle|Visuals"") TArray<TObjectPtr<UPointLightComponent>> AccentLights;"+$nl+"    bool bHasCC0BodyShell=false;")
    [System.IO.File]::WriteAllText($headerPath,$header,$utf8)
}
$cppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"
$cpp=[System.IO.File]::ReadAllText($cppPath)
if($cpp -notmatch 'FrontHood'){
    $cpp=$cpp.Replace('#include "Components/StaticMeshComponent.h"','#include "Components/StaticMeshComponent.h"'+$nl+'#include "Components/PointLightComponent.h"')
    $needle='    Cabin->SetCollisionEnabled(ECollisionEnabled::NoCollision);'
    $details=@'
    static ConstructorHelpers::FObjectFinder<UStaticMesh> CarBody(TEXT("/Game/UNDERGROUND/CC0CityKit/SM_Carro.SM_Carro"));
    BodyShell=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("BodyShell"));
    BodyShell->SetupAttachment(Chassis);
    if(CarBody.Succeeded())
    {
        BodyShell->SetStaticMesh(CarBody.Object);
        BodyShell->SetRelativeScale3D(FVector(4.5f));
        BodyShell->SetRelativeLocation(FVector(0.0f,0.0f,-44.0f));
        BodyShell->SetCollisionEnabled(ECollisionEnabled::NoCollision);
        bHasCC0BodyShell=true;
        Chassis->SetVisibility(false,false);
        Cabin->SetVisibility(false,false);
    }
    else BodyShell->SetVisibility(false,false);
    Cabin->SetCollisionEnabled(ECollisionEnabled::NoCollision);

    auto MakeBodyDetail=[this](const TCHAR* Name,const FVector& Location,const FVector& Scale)->UStaticMeshComponent*
    {
        UStaticMeshComponent* Part=CreateDefaultSubobject<UStaticMeshComponent>(FName(Name));
        Part->SetupAttachment(Chassis);
        if(CubeMesh.Succeeded()) Part->SetStaticMesh(CubeMesh.Object);
        Part->SetRelativeLocation(Location);
        Part->SetRelativeScale3D(Scale);
        Part->SetCollisionEnabled(ECollisionEnabled::NoCollision);
        const FString PartName(Name);
        if(!PartName.Contains(TEXT("Headlight")) && !PartName.Contains(TEXT("Taillight")) && !PartName.Contains(TEXT("Grille"))) Part->ComponentTags.Add(FName("Paintable"));
        BodyDetails.Add(Part);
        return Part;
    };
    MakeBodyDetail(TEXT("FrontHood"),FVector(145,0,25),FVector(0.72f,0.94f,0.11f));
    MakeBodyDetail(TEXT("RearDeck"),FVector(-155,0,25),FVector(0.34f,0.94f,0.10f));
    MakeBodyDetail(TEXT("FrontBumper"),FVector(224,0,0),FVector(0.10f,1.02f,0.15f));
    MakeBodyDetail(TEXT("RearBumper"),FVector(-224,0,0),FVector(0.10f,1.02f,0.15f));
    MakeBodyDetail(TEXT("FrontGrille"),FVector(231,0,0),FVector(0.025f,0.34f,0.075f));
    MakeBodyDetail(TEXT("LeftSideSkirt"),FVector(0,-99,-10),FVector(1.42f,0.055f,0.075f));
    MakeBodyDetail(TEXT("RightSideSkirt"),FVector(0,99,-10),FVector(1.42f,0.055f,0.075f));
    MakeBodyDetail(TEXT("RearSpoiler"),FVector(-182,0,72),FVector(0.10f,0.84f,0.045f));
    MakeBodyDetail(TEXT("SpoilerLeftSupport"),FVector(-182,-58,58),FVector(0.045f,0.045f,0.16f));
    MakeBodyDetail(TEXT("SpoilerRightSupport"),FVector(-182,58,58),FVector(0.045f,0.045f,0.16f));
    for(int32 Side : {-1,1})
    {
        const float Y=static_cast<float>(Side);
        MakeBodyDetail(Side<0?TEXT("LeftHeadlight"):TEXT("RightHeadlight"),FVector(218,Y*70,24),FVector(0.035f,0.16f,0.055f));
        MakeBodyDetail(Side<0?TEXT("LeftTaillight"):TEXT("RightTaillight"),FVector(-222,Y*70,22),FVector(0.035f,0.15f,0.055f));
        MakeBodyDetail(Side<0?TEXT("LeftMirror"):TEXT("RightMirror"),FVector(22,Y*104,54),FVector(0.075f,0.065f,0.05f));
    }
    for(int32 Side : {-1,1})
    {
        UPointLightComponent* Headlamp=CreateDefaultSubobject<UPointLightComponent>(Side<0?TEXT("LeftHeadlamp"):TEXT("RightHeadlamp"));
        Headlamp->SetupAttachment(Chassis);
        Headlamp->SetRelativeLocation(FVector(205,Side*70,24));
        Headlamp->SetLightColor(FLinearColor(0.78f,0.88f,1.0f));
        Headlamp->SetIntensity(1800.0f);
        Headlamp->SetAttenuationRadius(1100.0f);
        AccentLights.Add(Headlamp);
        UPointLightComponent* TailLamp=CreateDefaultSubobject<UPointLightComponent>(Side<0?TEXT("LeftTailLamp"):TEXT("RightTailLamp"));
        TailLamp->SetupAttachment(Chassis);
        TailLamp->SetRelativeLocation(FVector(-220,Side*70,20));
        TailLamp->SetLightColor(FLinearColor(1.0f,0.015f,0.01f));
        TailLamp->SetIntensity(420.0f);
        TailLamp->SetAttenuationRadius(420.0f);
        AccentLights.Add(TailLamp);
    }
    if(bHasCC0BodyShell) for(UStaticMeshComponent* Part:BodyDetails) if(Part) Part->SetVisibility(false,false);
'@
    $cpp=$cpp.Replace($needle,$details)
    [System.IO.File]::WriteAllText($cppPath,$cpp,$utf8)
}
$customCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundCustomizationComponent.cpp"
$customCpp=[System.IO.File]::ReadAllText($customCppPath)
$customCpp=$customCpp.Replace('Mesh->GetFName()!=FName("Cabin")','Mesh->GetFName()!=FName("Cabin") && Mesh->GetFName()!=FName("BodyShell")')
[System.IO.File]::WriteAllText($customCppPath,$customCpp,$utf8)
Write-Host "UNDERGROUND Module 15 installed: hood, bumpers, grille, skirts, spoiler, mirrors, headlights and tail lights."
