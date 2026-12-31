# UNDERGROUND UE 5.9 - Module 14: collision damage and repair
$ErrorActionPreference = "Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$nl=[Environment]::NewLine
$files=@{}
$files["Source/UndergroundGame/Public/UndergroundVehicleDamageComponent.h"]=@'
#pragma once
#include "CoreMinimal.h"
#include "Components/ActorComponent.h"
#include "UndergroundVehicleDamageComponent.generated.h"
class UPrimitiveComponent;
UCLASS(ClassGroup=(Gameplay), meta=(BlueprintSpawnableComponent))
class UNDERGROUNDGAME_API UUndergroundVehicleDamageComponent : public UActorComponent
{
    GENERATED_BODY()
public:
    UUndergroundVehicleDamageComponent();
    virtual void BeginPlay() override;
    UFUNCTION(BlueprintPure, Category="Vehicle|Damage") float GetHealth() const { return 100.0f-Damage; }
    UFUNCTION(BlueprintPure, Category="Vehicle|Damage") float GetDamage() const { return Damage; }
    UFUNCTION(BlueprintPure, Category="Vehicle|Damage") float GetEngineOutputMultiplier() const;
    UFUNCTION(BlueprintCallable, Category="Vehicle|Damage") bool Repair(int32 CreditCost);
private:
    UFUNCTION() void HandleImpact(UPrimitiveComponent* HitComponent,AActor* OtherActor,UPrimitiveComponent* OtherComponent,FVector NormalImpulse,const FHitResult& Hit);
    UPROPERTY() float Damage=0.0f;
    UPROPERTY(EditAnywhere, Category="Vehicle|Damage") float ImpactThreshold=18000.0f;
    UPROPERTY(EditAnywhere, Category="Vehicle|Damage") float ImpactDamageScale=25000.0f;
    float LastImpactTime=-100.0f;
};
'@
$files["Source/UndergroundGame/Private/UndergroundVehicleDamageComponent.cpp"]=@'
#include "UndergroundVehicleDamageComponent.h"
#include "Components/PrimitiveComponent.h"
#include "Engine/World.h"
#include "Engine/GameInstance.h"
#include "UndergroundCareerSubsystem.h"
UUndergroundVehicleDamageComponent::UUndergroundVehicleDamageComponent()
{
    PrimaryComponentTick.bCanEverTick=false;
}
void UUndergroundVehicleDamageComponent::BeginPlay()
{
    Super::BeginPlay();
    if (AActor* Owner=GetOwner())
        if (UPrimitiveComponent* Body=Cast<UPrimitiveComponent>(Owner->GetRootComponent()))
        {
            Body->SetNotifyRigidBodyCollision(true);
            Body->OnComponentHit.AddDynamic(this,&UUndergroundVehicleDamageComponent::HandleImpact);
        }
}
void UUndergroundVehicleDamageComponent::HandleImpact(UPrimitiveComponent* HitComponent,AActor* OtherActor,UPrimitiveComponent* OtherComponent,FVector NormalImpulse,const FHitResult& Hit)
{
    if (!OtherActor || OtherActor==GetOwner() || !GetWorld()) return;
    const float Now=GetWorld()->GetTimeSeconds();
    if (Now-LastImpactTime<0.8f) return;
    LastImpactTime=Now;
    const float Applied=FMath::Clamp((NormalImpulse.Size()-ImpactThreshold)/ImpactDamageScale,0.0f,28.0f);
    Damage=FMath::Clamp(Damage+Applied,0.0f,100.0f);
}
float UUndergroundVehicleDamageComponent::GetEngineOutputMultiplier() const
{
    return FMath::Lerp(1.0f,0.45f,Damage/100.0f);
}
bool UUndergroundVehicleDamageComponent::Repair(int32 CreditCost)
{
    if (Damage<=0.0f || CreditCost<0 || !GetWorld() || !GetWorld()->GetGameInstance()) return false;
    UUndergroundCareerSubsystem* Career=GetWorld()->GetGameInstance()->GetSubsystem<UUndergroundCareerSubsystem>();
    if (!Career || !Career->TrySpendCredits(CreditCost)) return false;
    Damage=0.0f;
    return true;
}
'@
foreach($entry in $files.GetEnumerator()){
    $path=Join-Path $root $entry.Key
    $dir=Split-Path $path -Parent
    if(!(Test-Path $dir)){New-Item -ItemType Directory -Path $dir -Force|Out-Null}
    [System.IO.File]::WriteAllText($path,$entry.Value,$utf8)
}
$headerPath=Join-Path $root "Source/UndergroundGame/Public/UndergroundVehiclePawn.h"
$header=[System.IO.File]::ReadAllText($headerPath)
if($header -notmatch "UndergroundVehicleDamageComponent"){
    $header=$header.Replace("class UUndergroundWantedComponent;","class UUndergroundWantedComponent;"+$nl+"class UUndergroundVehicleDamageComponent;")
    $header=$header.Replace("void ResetVehicle();","void ResetVehicle();"+$nl+"    void RepairVehicle();"+$nl+"    float GetVehicleHealth() const;")
    $header=$header.Replace("TObjectPtr<UUndergroundWantedComponent> Wanted;","TObjectPtr<UUndergroundWantedComponent> Wanted;"+$nl+"    UPROPERTY(VisibleAnywhere, Category=""Vehicle|Damage"") TObjectPtr<UUndergroundVehicleDamageComponent> DamageSystem;")
    [System.IO.File]::WriteAllText($headerPath,$header,$utf8)
}
$cppPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"
$cpp=[System.IO.File]::ReadAllText($cppPath)
if($cpp -notmatch 'UndergroundVehicleDamageComponent.h'){
    $cpp=$cpp.Replace('#include "UndergroundWantedComponent.h"','#include "UndergroundWantedComponent.h"'+$nl+'#include "UndergroundVehicleDamageComponent.h"')
}
if($cpp -notmatch 'CreateDefaultSubobject<UUndergroundVehicleDamageComponent>'){
    $cpp=$cpp.Replace('Wanted = CreateDefaultSubobject<UUndergroundWantedComponent>(TEXT("Wanted"));','Wanted = CreateDefaultSubobject<UUndergroundWantedComponent>(TEXT("Wanted"));'+$nl+'    DamageSystem = CreateDefaultSubobject<UUndergroundVehicleDamageComponent>(TEXT("DamageSystem"));')
}
$cpp=$cpp.Replace('Input->BindAction(TEXT("ResetCar"), IE_Pressed, this, &AUndergroundVehiclePawn::ResetVehicle);','Input->BindAction(TEXT("ResetCar"), IE_Pressed, this, &AUndergroundVehiclePawn::ResetVehicle);'+$nl+'    Input->BindAction(TEXT("RepairCar"), IE_Pressed, this, &AUndergroundVehiclePawn::RepairVehicle);')
$oldDrive='    const float NitroMultiplier=bNitroActive?NitroForceMultiplier:1.0f;'+$nl+'    Chassis->AddForce(Forward * DriveForce * Limiter * NitroMultiplier);'
$newDrive='    const float NitroMultiplier=bNitroActive?NitroForceMultiplier:1.0f;'+$nl+'    Chassis->AddForce(Forward * DriveForce * Limiter * NitroMultiplier * (DamageSystem ? DamageSystem->GetEngineOutputMultiplier() : 1.0f));'
$cpp=$cpp.Replace($oldDrive,$newDrive)
$cpp=$cpp.Replace('Chassis->AddForce(Forward * ThrottleInput * EngineForce * Limiter);','Chassis->AddForce(Forward * ThrottleInput * EngineForce * Limiter * (DamageSystem ? DamageSystem->GetEngineOutputMultiplier() : 1.0f));')
$cpp=$cpp.Replace('Forward * DriveForce * Limiter * NitroMultiplier);','Forward * DriveForce * Limiter * NitroMultiplier * (DamageSystem ? DamageSystem->GetEngineOutputMultiplier() : 1.0f));')
if($cpp -notmatch 'DamageSystem->GetEngineOutputMultiplier'){
    $cpp=$cpp.Replace('DriveForce * Limiter * NitroMultiplier','DriveForce * Limiter * NitroMultiplier * (DamageSystem ? DamageSystem->GetEngineOutputMultiplier() : 1.0f)')
    $cpp=$cpp.Replace('DriveForce * Limiter);','DriveForce * Limiter * (DamageSystem ? DamageSystem->GetEngineOutputMultiplier() : 1.0f));')
}
if($cpp -notmatch 'void AUndergroundVehiclePawn::RepairVehicle\\('){
    $cpp += $nl+'void AUndergroundVehiclePawn::RepairVehicle() { if (DamageSystem) DamageSystem->Repair(1000); }'+$nl+'float AUndergroundVehiclePawn::GetVehicleHealth() const { return DamageSystem ? DamageSystem->GetHealth() : 100.0f; }'+$nl
}
[System.IO.File]::WriteAllText($cppPath,$cpp,$utf8)
if($cpp -notmatch "DamageSystem->GetEngineOutputMultiplier" -or $cpp -notmatch "DamageSystem->Repair") { throw "Vehicle damage component wiring failed. Power=$($cpp -match 'DamageSystem->GetEngineOutputMultiplier'); Repair=$($cpp -match 'DamageSystem->Repair')" }
$inputPath=Join-Path $root "Config/DefaultInput.ini"
$input=[System.IO.File]::ReadAllText($inputPath)
if($input -notmatch 'ActionName="RepairCar"'){$input+=$nl+'+ActionMappings=(ActionName="RepairCar",Key=H)'}
[System.IO.File]::WriteAllText($inputPath,$input,$utf8)
$hudPath=Join-Path $root "Source/UndergroundGame/Private/UndergroundHUD.cpp"
$hud=[System.IO.File]::ReadAllText($hudPath)
if($hud -notmatch 'VEHICLE CONDITION'){
    $hud=$hud.Replace('#include "UndergroundVehiclePawn.h"','#include "UndergroundVehiclePawn.h"'+$nl+'#include "UndergroundVehicleDamageComponent.h"')
    $needle='Canvas->DrawText(Font,FString::Printf(TEXT("DELIVERY  %s  |  %0.0f M"),Stage,Distance),42.0f,350.0f,0.34f,0.34f);'
    $hud=$hud.Replace($needle,$needle+$nl+'        Canvas->SetDrawColor(FColor(235,170,95));'+$nl+'        Canvas->DrawText(Font,FString::Printf(TEXT("VEHICLE CONDITION  %0.0f%%  |  REPAIR [H] $1,000"),Car->GetVehicleHealth()),42.0f,380.0f,0.32f,0.32f);')
    [System.IO.File]::WriteAllText($hudPath,$hud,$utf8)
}
Write-Host "UNDERGROUND Module 14 installed: impact damage, engine power loss and paid repair."
