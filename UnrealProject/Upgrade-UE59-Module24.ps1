# UNDERGROUND UE 5.9 - Module 24: glass, body kits and wheel packages
$ErrorActionPreference="Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$nl=[Environment]::NewLine
$vehicleHPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundVehiclePawn.h"
$vehicleH=[System.IO.File]::ReadAllText($vehicleHPath)
if($vehicleH -notmatch "ApplyBodyKitLevel"){
    $vehicleH=$vehicleH.Replace("void SwapEnginePreset();","void SwapEnginePreset();"+$nl+"    void BuyBodyKit();"+$nl+"    void BuyWheelPackage();"+$nl+"    void ApplyBodyKitLevel(int32 Level);"+$nl+"    void ApplyWheelPackageLevel(int32 Level);")
    [System.IO.File]::WriteAllText($vehicleHPath,$vehicleH,$utf8)
}
$vehicleCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"
$vehicleCpp=[System.IO.File]::ReadAllText($vehicleCppPath)
if($vehicleCpp -notmatch 'TEXT\("BodyKit"\)'){
    $vehicleCpp=$vehicleCpp.Replace('Input->BindAction(TEXT("EngineSwap"), IE_Pressed, this, &AUndergroundVehiclePawn::SwapEnginePreset);','Input->BindAction(TEXT("EngineSwap"), IE_Pressed, this, &AUndergroundVehiclePawn::SwapEnginePreset);'+$nl+'    Input->BindAction(TEXT("BodyKit"), IE_Pressed, this, &AUndergroundVehiclePawn::BuyBodyKit);'+$nl+'    Input->BindAction(TEXT("WheelPackage"), IE_Pressed, this, &AUndergroundVehiclePawn::BuyWheelPackage);')
}
if($vehicleCpp -notmatch 'TEXT\("FrontWindshield"\)'){
    $needle='    Cabin->SetCollisionEnabled(ECollisionEnabled::NoCollision);'
    $glass=@'
    Cabin->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    if(!bHasCC0BodyShell)\n    {\n    auto MakeGlass=[this](const TCHAR* Name,const FVector& Location,const FVector& Scale,const FRotator& Rotation)
    {
        UStaticMeshComponent* Glass=CreateDefaultSubobject<UStaticMeshComponent>(FName(Name));
        Glass->SetupAttachment(Chassis);
        if(CubeMesh.Succeeded()) Glass->SetStaticMesh(CubeMesh.Object);
        Glass->SetRelativeLocation(Location);
        Glass->SetRelativeRotation(Rotation);
        Glass->SetRelativeScale3D(Scale);
        Glass->SetCollisionEnabled(ECollisionEnabled::NoCollision);
        UMaterialInstanceDynamic* GlassMat=UMaterialInstanceDynamic::Create(UMaterial::GetDefaultMaterial(MD_Surface),this);
        if(GlassMat){GlassMat->SetVectorParameterValue(FName("BaseColor"),FLinearColor(0.035f,0.12f,0.18f));Glass->SetMaterial(0,GlassMat);}
        Glass->ComponentTags.Add(FName("Glass"));
    };
    MakeGlass(TEXT("FrontWindshield"),FVector(45,0,64),FVector(0.025f,0.70f,0.30f),FRotator(0,0,0));
    MakeGlass(TEXT("RearWindow"),FVector(-85,0,64),FVector(0.025f,0.68f,0.27f),FRotator(0,0,0));
    MakeGlass(TEXT("LeftSideWindow"),FVector(-12,-83,63),FVector(0.46f,0.018f,0.26f),FRotator(0,0,0));
    MakeGlass(TEXT("RightSideWindow"),FVector(-12,83,63),FVector(0.46f,0.018f,0.26f),FRotator(0,0,0));\n    }
    }
'@
    $vehicleCpp=$vehicleCpp.Replace($needle,$glass)
}
if($vehicleCpp -notmatch 'void AUndergroundVehiclePawn::BuyBodyKit'){
    $methods=@'
void AUndergroundVehiclePawn::BuyBodyKit()
{
    if(Customization && IsNearWorkshop()) Customization->PurchaseBodyKit(3500);
}
void AUndergroundVehiclePawn::BuyWheelPackage()
{
    if(Customization && IsNearWorkshop()) Customization->PurchaseWheelPackage(2800);
}
void AUndergroundVehiclePawn::ApplyBodyKitLevel(int32 Level)
{
    for(UStaticMeshComponent* Part : BodyDetails)
    {
        if(!Part) continue;
        const FString N=Part->GetName();
        const bool bKitPart=N.Contains(TEXT("Bumper"))||N.Contains(TEXT("SideSkirt"))||N.Contains(TEXT("Spoiler"));
        if(bHasCC0BodyShell){Part->SetVisibility(bKitPart && Level>0,false);continue;}
        if(bKitPart) Part->SetVisibility(Level>0,true);
        FVector S=Part->GetRelativeScale3D();
        if(N.Contains(TEXT("Bumper"))) S.X=0.10f+0.025f*Level;
        if(N.Contains(TEXT("SideSkirt"))) S.Z=0.075f+0.012f*Level;
        if(N.Contains(TEXT("Spoiler"))) S.Z=0.045f+0.012f*Level;
        Part->SetRelativeScale3D(S);
        const bool IsKitPart=N.Contains(TEXT("Bumper"))||N.Contains(TEXT("SideSkirt"))||N.Contains(TEXT("Spoiler"));
        if(IsKitPart) Part->SetVisibility(Level>0,false);
        if(N.Contains(TEXT("SpoilerSupport"))) Part->SetVisibility(Level>0,false);
    }
}
void AUndergroundVehiclePawn::ApplyWheelPackageLevel(int32 Level)
{
    const float Scale=1.0f+0.08f*Level;
    for(UStaticMeshComponent* Wheel : WheelMeshes)
    {
        if(!Wheel) continue;
        Wheel->SetVisibility(Level>0,true);
        Wheel->SetRelativeScale3D(FVector(0.36f*Scale,0.18f,0.36f*Scale));
        Wheel->SetVisibility(Level>0,false);
        UMaterialInstanceDynamic* Mat=Wheel->CreateAndSetMaterialInstanceDynamic(0);
        if(Mat) Mat->SetVectorParameterValue(FName("BaseColor"),Level==0?FLinearColor(0.08f,0.08f,0.09f):FLinearColor(0.32f,0.34f,0.37f));
    }
}
'@
    $vehicleCpp += $nl+$methods+$nl
}
if($vehicleCpp -notmatch '#include "Materials/MaterialInstanceDynamic.h"'){
    $vehicleCpp=$vehicleCpp.Replace('#include "Components/StaticMeshComponent.h"','#include "Components/StaticMeshComponent.h"'+$nl+'#include "Materials/MaterialInstanceDynamic.h"'+$nl+'#include "Materials/Material.h"')
}
[System.IO.File]::WriteAllText($vehicleCppPath,$vehicleCpp,$utf8)
$customHPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundCustomizationComponent.h"
$customH=[System.IO.File]::ReadAllText($customHPath)
if($customH -notmatch "PurchaseBodyKit"){
    $customH=$customH.Replace("bool PurchaseTireUpgrade(int32 Cost);","bool PurchaseTireUpgrade(int32 Cost);"+$nl+"    UFUNCTION(BlueprintCallable, Category=""Customization"") bool PurchaseBodyKit(int32 Cost);"+$nl+"    UFUNCTION(BlueprintCallable, Category=""Customization"") bool PurchaseWheelPackage(int32 Cost);"+$nl+"    UFUNCTION(BlueprintPure, Category=""Customization"") int32 GetBodyKitLevel() const { return BodyKitLevel; }"+$nl+"    UFUNCTION(BlueprintPure, Category=""Customization"") int32 GetWheelPackageLevel() const { return WheelPackageLevel; }")
    $customH=$customH.Replace("int32 TireLevel=0;","int32 TireLevel=0;"+$nl+"    UPROPERTY() int32 BodyKitLevel=0;"+$nl+"    UPROPERTY() int32 WheelPackageLevel=0;")
    [System.IO.File]::WriteAllText($customHPath,$customH,$utf8)
}
$customCppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundCustomizationComponent.cpp"
$customCpp=[System.IO.File]::ReadAllText($customCppPath)
if($customCpp -notmatch "PurchaseBodyKit"){
    $customCpp += $nl+@'
bool UUndergroundCustomizationComponent::PurchaseBodyKit(int32 Cost)
{
    UUndergroundCareerSubsystem* Career=GetCareerForCustomization(this);
    AUndergroundVehiclePawn* Car=Cast<AUndergroundVehiclePawn>(GetOwner());
    if(!Career||!Car||BodyKitLevel>=3||!Career->TrySpendCredits(Cost)) return false;
    ++BodyKitLevel;Car->ApplyBodyKitLevel(BodyKitLevel);return true;
}
bool UUndergroundCustomizationComponent::PurchaseWheelPackage(int32 Cost)
{
    UUndergroundCareerSubsystem* Career=GetCareerForCustomization(this);
    AUndergroundVehiclePawn* Car=Cast<AUndergroundVehiclePawn>(GetOwner());
    if(!Career||!Car||WheelPackageLevel>=3||!Career->TrySpendCredits(Cost)) return false;
    ++WheelPackageLevel;Car->ApplyWheelPackageLevel(WheelPackageLevel);return true;
}
'@
    [System.IO.File]::WriteAllText($customCppPath,$customCpp,$utf8)
}
$inputPath=Join-Path $root "Config/DefaultInput.ini"
$input=[System.IO.File]::ReadAllText($inputPath)
if($input -notmatch 'ActionName="BodyKit"'){$input+=$nl+'+ActionMappings=(ActionName="BodyKit",Key=Four)'}
if($input -notmatch 'ActionName="WheelPackage"'){$input+=$nl+'+ActionMappings=(ActionName="WheelPackage",Key=Five)'}
[System.IO.File]::WriteAllText($inputPath,$input,$utf8)
$hudPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"
$hud=[System.IO.File]::ReadAllText($hudPath)
if(!$hud.Contains("BODY KIT [4]")){
    $close=$hud.LastIndexOf("}")
    if($close -lt 0){throw "Could not locate DrawHUD closing brace for body-kit controls"}
    $hudLine=$nl+'    Canvas->SetDrawColor(FColor(120,205,255));'+$nl+'    Canvas->DrawText(Font,TEXT("BODY KIT [4] $3,500  |  WHEEL PACKAGE [5] $2,800"),42.0f,530.0f,0.30f,0.30f);'+$nl
    $hud=$hud.Insert($close,$hudLine)
    [System.IO.File]::WriteAllText($hudPath,$hud,$utf8)
}
Write-Host "UNDERGROUND Module 24 installed: tinted windows, three body-kit levels and three wheel packages."
