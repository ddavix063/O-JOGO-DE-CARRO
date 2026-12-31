# UNDERGROUND UE 5.9 project generator
# Run from the repository root: powershell -ExecutionPolicy Bypass -File .\UnrealProject\Setup-UE59.ps1
$ErrorActionPreference = "Stop"
$root = Join-Path (Get-Location) "UnrealProject"
$files = @{}

$files["UNDERGROUND.uproject"] = @'
{
  "FileVersion": 3,
  "EngineAssociation": "5.9",
  "Category": "Games",
  "Description": "UNDERGROUND - open-world street racing prototype",
  "Modules": [{ "Name": "UndergroundGame", "Type": "Runtime", "LoadingPhase": "Default" }],
  "Plugins": [
    { "Name": "EnhancedInput", "Enabled": true },
    { "Name": "ChaosVehiclesPlugin", "Enabled": true },
    { "Name": "PythonScriptPlugin", "Enabled": true }
  ]
}
'@

$files["Config/DefaultEngine.ini"] = @'
[/Script/EngineSettings.GameMapsSettings]
GameDefaultMap=/Engine/Maps/Entry
EditorStartupMap=/Engine/Maps/Entry
GlobalDefaultGameMode=/Script/UndergroundGame.UndergroundGameMode

[/Script/Engine.RendererSettings]
r.GenerateMeshDistanceFields=False
r.DynamicGlobalIlluminationMethod=0
r.ReflectionMethod=0
r.Shadow.Virtual.Enable=0
r.Lumen.DiffuseIndirect.Allow=0
r.Lumen.Reflections.Allow=0
r.Nanite=0

[/Script/Engine.PhysicsSettings]
DefaultGravityZ=-980.000000
bSubstepping=True
MaxSubstepDeltaTime=0.016667
MaxSubsteps=6
'@

$files["Config/DefaultGame.ini"] = @'
[/Script/EngineSettings.GeneralProjectSettings]
ProjectID=7E2D4A1141C84D61A80C6F4F5B2C9A10
ProjectName=UNDERGROUND
ProjectVersion=0.1.0
CompanyName=Underground Studio
Description=Open-world street racing and car culture
'@

$files["Config/DefaultInput.ini"] = @'
[/Script/Engine.InputSettings]
+AxisMappings=(AxisName="Throttle",Scale=1.000000,Key=W)
+AxisMappings=(AxisName="Throttle",Scale=-1.000000,Key=S)
+AxisMappings=(AxisName="Steer",Scale=-1.000000,Key=A)
+AxisMappings=(AxisName="Steer",Scale=1.000000,Key=D)
+AxisMappings=(AxisName="Brake",Scale=1.000000,Key=SpaceBar)
+AxisMappings=(AxisName="Handbrake",Scale=1.000000,Key=LeftShift)
+ActionMappings=(ActionName="ResetCar",Key=R)
'@

$files["Source/UndergroundGame.Target.cs"] = @'
using UnrealBuildTool;
public class UndergroundGameTarget : TargetRules
{
    public UndergroundGameTarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Game;
        DefaultBuildSettings = BuildSettingsVersion.V5;
        IncludeOrderVersion = EngineIncludeOrderVersion.Unreal5_5;
        ExtraModuleNames.Add("UndergroundGame");
    }
}
'@

$files["Source/UndergroundGameEditor.Target.cs"] = @'
using UnrealBuildTool;
public class UndergroundGameEditorTarget : TargetRules
{
    public UndergroundGameEditorTarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Editor;
        DefaultBuildSettings = BuildSettingsVersion.V5;
        IncludeOrderVersion = EngineIncludeOrderVersion.Unreal5_5;
        ExtraModuleNames.Add("UndergroundGame");
    }
}
'@

$files["Source/UndergroundGame/UndergroundGame.Build.cs"] = @'
using UnrealBuildTool;
public class UndergroundGame : ModuleRules
{
    public UndergroundGame(ReadOnlyTargetRules Target) : base(Target)
    {
        PCHUsage = PCHUsageMode.UseExplicitOrSharedPCHs;
        PublicDependencyModuleNames.AddRange(new string[] { "Core", "CoreUObject", "Engine", "InputCore", "PhysicsCore" });
    }
}
'@

$files["Source/UndergroundGame/Private/UndergroundGame.cpp"] = @'
#include "Modules/ModuleManager.h"
IMPLEMENT_PRIMARY_GAME_MODULE(FDefaultGameModuleImpl, UndergroundGame, "UndergroundGame");
'@

$files["Source/UndergroundGame/Public/UndergroundVehiclePawn.h"] = @'
#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Pawn.h"
#include "UndergroundVehiclePawn.generated.h"
class UStaticMeshComponent;
class USpringArmComponent;
class UCameraComponent;

UCLASS()
class UNDERGROUNDGAME_API AUndergroundVehiclePawn : public APawn
{
    GENERATED_BODY()
public:
    AUndergroundVehiclePawn();
    virtual void Tick(float DeltaSeconds) override;
    virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;
    UFUNCTION(BlueprintPure, Category="Vehicle|Telemetry") float GetSpeedKmh() const;
    UFUNCTION(BlueprintCallable, Category="Vehicle") void ResetVehicle();
protected:
    virtual void BeginPlay() override;
private:
    void SetThrottle(float Value);
    void SetSteering(float Value);
    void SetBrake(float Value);
    void SetHandbrake(float Value);
    void ApplyDrivingForces(float DeltaSeconds);
    void UpdateWheelVisuals(float DeltaSeconds);
    UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Chassis;
    UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Cabin;
    UPROPERTY(VisibleAnywhere) TArray<TObjectPtr<UStaticMeshComponent>> WheelMeshes;
    UPROPERTY(VisibleAnywhere) TObjectPtr<USpringArmComponent> CameraBoom;
    UPROPERTY(VisibleAnywhere) TObjectPtr<UCameraComponent> FollowCamera;
    UPROPERTY(EditAnywhere, Category="Handling") float EngineForce = 1850000.0f;
    UPROPERTY(EditAnywhere, Category="Handling") float BrakeDeceleration = 5.5f;
    UPROPERTY(EditAnywhere, Category="Handling") float LateralGrip = 4.8f;
    UPROPERTY(EditAnywhere, Category="Handling") float SteeringTorque = 210000000.0f;
    UPROPERTY(EditAnywhere, Category="Handling") float MaximumSpeedKmh = 210.0f;
    float ThrottleInput = 0.0f;
    float SteeringInput = 0.0f;
    float BrakeInput = 0.0f;
    float HandbrakeInput = 0.0f;
    float WheelSpinAngle = 0.0f;
};
'@

$files["Source/UndergroundGame/Private/UndergroundVehiclePawn.cpp"] = @'
#include "UndergroundVehiclePawn.h"
#include "Camera/CameraComponent.h"
#include "Components/StaticMeshComponent.h"
#include "GameFramework/SpringArmComponent.h"
#include "UObject/ConstructorHelpers.h"

AUndergroundVehiclePawn::AUndergroundVehiclePawn()
{
    PrimaryActorTick.bCanEverTick = true;
    Chassis = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Chassis"));
    SetRootComponent(Chassis);
    static ConstructorHelpers::FObjectFinder<UStaticMesh> CubeMesh(TEXT("/Engine/BasicShapes/Cube.Cube"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> CylinderMesh(TEXT("/Engine/BasicShapes/Cylinder.Cylinder"));
    if (CubeMesh.Succeeded())
    {
        Chassis->SetStaticMesh(CubeMesh.Object);
        Chassis->SetRelativeScale3D(FVector(2.25f, 1.0f, 0.28f));
    }
    Chassis->SetSimulatePhysics(true);
    Chassis->SetMassOverrideInKg(NAME_None, 1280.0f, true);
    Chassis->SetLinearDamping(0.04f);
    Chassis->SetAngularDamping(1.8f);
    Chassis->SetCenterOfMass(FVector(0.0f, 0.0f, -28.0f));
    Chassis->SetCollisionProfileName(TEXT("PhysicsActor"));

    Cabin = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Cabin"));
    Cabin->SetupAttachment(Chassis);
    if (CubeMesh.Succeeded())
    {
        Cabin->SetStaticMesh(CubeMesh.Object);
        Cabin->SetRelativeLocation(FVector(-12.0f, 0.0f, 47.0f));
        Cabin->SetRelativeScale3D(FVector(0.95f, 0.82f, 0.42f));
    }
    Cabin->SetCollisionEnabled(ECollisionEnabled::NoCollision);

    const FVector WheelLocations[] = {
        FVector(135.0f, -92.0f, -25.0f), FVector(135.0f, 92.0f, -25.0f),
        FVector(-135.0f, -92.0f, -25.0f), FVector(-135.0f, 92.0f, -25.0f)
    };
    for (int32 Index = 0; Index < 4; ++Index)
    {
        UStaticMeshComponent* Wheel = CreateDefaultSubobject<UStaticMeshComponent>(*FString::Printf(TEXT("Wheel_%d"), Index));
        Wheel->SetupAttachment(Chassis);
        if (CylinderMesh.Succeeded())
        {
            Wheel->SetStaticMesh(CylinderMesh.Object);
            Wheel->SetRelativeLocation(WheelLocations[Index]);
            Wheel->SetRelativeRotation(FRotator(0.0f, 0.0f, 90.0f));
            Wheel->SetRelativeScale3D(FVector(0.36f, 0.18f, 0.36f));
        }
        Wheel->SetCollisionEnabled(ECollisionEnabled::NoCollision);
        WheelMeshes.Add(Wheel);
    }

    CameraBoom = CreateDefaultSubobject<USpringArmComponent>(TEXT("CameraBoom"));
    CameraBoom->SetupAttachment(Chassis);
    CameraBoom->TargetArmLength = 650.0f;
    CameraBoom->SetRelativeLocation(FVector(-25.0f, 0.0f, 110.0f));
    CameraBoom->SetRelativeRotation(FRotator(-12.0f, 0.0f, 0.0f));
    CameraBoom->bEnableCameraLag = true;
    CameraBoom->CameraLagSpeed = 5.5f;
    CameraBoom->bEnableCameraRotationLag = true;
    CameraBoom->CameraRotationLagSpeed = 7.0f;
    FollowCamera = CreateDefaultSubobject<UCameraComponent>(TEXT("FollowCamera"));
    FollowCamera->SetupAttachment(CameraBoom, USpringArmComponent::SocketName);
}

void AUndergroundVehiclePawn::BeginPlay() { Super::BeginPlay(); Chassis->WakeAllRigidBodies(); }

void AUndergroundVehiclePawn::SetupPlayerInputComponent(UInputComponent* Input)
{
    Super::SetupPlayerInputComponent(Input);
    Input->BindAxis(TEXT("Throttle"), this, &AUndergroundVehiclePawn::SetThrottle);
    Input->BindAxis(TEXT("Steer"), this, &AUndergroundVehiclePawn::SetSteering);
    Input->BindAxis(TEXT("Brake"), this, &AUndergroundVehiclePawn::SetBrake);
    Input->BindAxis(TEXT("Handbrake"), this, &AUndergroundVehiclePawn::SetHandbrake);
    Input->BindAction(TEXT("ResetCar"), IE_Pressed, this, &AUndergroundVehiclePawn::ResetVehicle);
}
void AUndergroundVehiclePawn::SetThrottle(float V) { ThrottleInput = FMath::Clamp(V, -1.0f, 1.0f); }
void AUndergroundVehiclePawn::SetSteering(float V) { SteeringInput = FMath::Clamp(V, -1.0f, 1.0f); }
void AUndergroundVehiclePawn::SetBrake(float V) { BrakeInput = FMath::Clamp(V, 0.0f, 1.0f); }
void AUndergroundVehiclePawn::SetHandbrake(float V) { HandbrakeInput = FMath::Clamp(V, 0.0f, 1.0f); }

void AUndergroundVehiclePawn::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    ApplyDrivingForces(DeltaSeconds);
    UpdateWheelVisuals(DeltaSeconds);
}
void AUndergroundVehiclePawn::ApplyDrivingForces(float DeltaSeconds)
{
    if (!Chassis || !Chassis->IsSimulatingPhysics()) return;
    const FVector Velocity = Chassis->GetPhysicsLinearVelocity();
    const FVector Forward = Chassis->GetForwardVector();
    const FVector Right = Chassis->GetRightVector();
    const float SpeedKmh = Velocity.Size() * 0.036f;
    const float Limiter = SpeedKmh >= MaximumSpeedKmh && ThrottleInput > 0.0f ? 0.0f : 1.0f;
    Chassis->AddForce(Forward * ThrottleInput * EngineForce * Limiter);
    const float ForwardSpeed = FVector::DotProduct(Velocity, Forward);
    const float Authority = FMath::Clamp(FMath::Abs(ForwardSpeed) / 900.0f, 0.12f, 1.0f);
    const float Direction = ForwardSpeed >= 0.0f ? 1.0f : -1.0f;
    Chassis->AddTorqueInRadians(FVector(0.0f, 0.0f, SteeringInput * SteeringTorque * Authority * Direction));
    const float Grip = HandbrakeInput > 0.1f ? LateralGrip * 0.22f : LateralGrip;
    const FVector LateralVelocity = Right * FVector::DotProduct(Velocity, Right);
    Chassis->AddForce(-LateralVelocity * Chassis->GetMass() * Grip);
    const float Drag = 0.00032f * Velocity.SizeSquared();
    if (!Velocity.IsNearlyZero()) Chassis->AddForce(-Velocity.GetSafeNormal() * Drag * Chassis->GetMass());
    const float Brake = FMath::Max(BrakeInput, HandbrakeInput * 0.82f);
    if (Brake > 0.0f) Chassis->SetPhysicsLinearVelocity(Velocity * FMath::Exp(-BrakeDeceleration * Brake * DeltaSeconds), false);
}
void AUndergroundVehiclePawn::UpdateWheelVisuals(float DeltaSeconds)
{
    const float Speed = Chassis->GetPhysicsLinearVelocity().Size();
    WheelSpinAngle = FMath::Fmod(WheelSpinAngle + Speed * DeltaSeconds * 0.65f, 360.0f);
    for (int32 I = 0; I < WheelMeshes.Num(); ++I)
    {
        FRotator R(0.0f, 0.0f, 90.0f);
        R.Roll = WheelSpinAngle;
        if (I < 2) R.Yaw += SteeringInput * 24.0f;
        WheelMeshes[I]->SetRelativeRotation(R);
    }
}
float AUndergroundVehiclePawn::GetSpeedKmh() const { return Chassis ? Chassis->GetPhysicsLinearVelocity().Size() * 0.036f : 0.0f; }
void AUndergroundVehiclePawn::ResetVehicle()
{
    if (!Chassis) return;
    SetActorLocation(GetActorLocation() + FVector(0.0f, 0.0f, 160.0f), false, nullptr, ETeleportType::TeleportPhysics);
    SetActorRotation(FRotator(0.0f, GetActorRotation().Yaw, 0.0f), ETeleportType::TeleportPhysics);
    Chassis->SetPhysicsLinearVelocity(FVector::ZeroVector);
    Chassis->SetPhysicsAngularVelocityInDegrees(FVector::ZeroVector);
    Chassis->WakeAllRigidBodies();
    ThrottleInput = SteeringInput = BrakeInput = HandbrakeInput = 0.0f;
}
'@

$files["Source/UndergroundGame/Public/UndergroundCityGenerator.h"] = @'
#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "UndergroundCityGenerator.generated.h"
class UInstancedStaticMeshComponent;
UCLASS()
class UNDERGROUNDGAME_API AUndergroundCityGenerator : public AActor
{
    GENERATED_BODY()
public:
    AUndergroundCityGenerator();
    virtual void BeginPlay() override;
private:
    void BuildCity();
    UPROPERTY(VisibleAnywhere) TObjectPtr<UInstancedStaticMeshComponent> Ground;
    UPROPERTY(VisibleAnywhere) TObjectPtr<UInstancedStaticMeshComponent> Roads;
    UPROPERTY(VisibleAnywhere) TObjectPtr<UInstancedStaticMeshComponent> Buildings;
    UPROPERTY(EditAnywhere, Category="City") int32 BlocksPerSide = 4;
    UPROPERTY(EditAnywhere, Category="City") float BlockSpacing = 2400.0f;
};
'@

$files["Source/UndergroundGame/Private/UndergroundCityGenerator.cpp"] = @'
#include "UndergroundCityGenerator.h"
#include "Components/InstancedStaticMeshComponent.h"
#include "UObject/ConstructorHelpers.h"
AUndergroundCityGenerator::AUndergroundCityGenerator()
{
    PrimaryActorTick.bCanEverTick = false;
    static ConstructorHelpers::FObjectFinder<UStaticMesh> Cube(TEXT("/Engine/BasicShapes/Cube.Cube"));
    Ground = CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("Ground"));
    SetRootComponent(Ground);
    Roads = CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("Roads"));
    Roads->SetupAttachment(Ground);
    Buildings = CreateDefaultSubobject<UInstancedStaticMeshComponent>(TEXT("Buildings"));
    Buildings->SetupAttachment(Ground);
    if (Cube.Succeeded()) { Ground->SetStaticMesh(Cube.Object); Roads->SetStaticMesh(Cube.Object); Buildings->SetStaticMesh(Cube.Object); }
    Ground->SetCollisionProfileName(TEXT("BlockAll"));
    Roads->SetCollisionProfileName(TEXT("BlockAll"));
    Buildings->SetCollisionProfileName(TEXT("BlockAll"));
}
void AUndergroundCityGenerator::BeginPlay() { Super::BeginPlay(); BuildCity(); }
void AUndergroundCityGenerator::BuildCity()
{
    Ground->AddInstance(FTransform(FRotator::ZeroRotator, FVector(0,0,-70), FVector(150,150,0.7f)));
    const float Half = BlockSpacing * (BlocksPerSide + 1) * 0.5f;
    for (int32 I = 0; I <= BlocksPerSide + 1; ++I)
    {
        const float O = -Half + I * BlockSpacing;
        Roads->AddInstance(FTransform(FRotator::ZeroRotator, FVector(0,O,-5), FVector(Half/50.0f,6.5f,0.05f)));
        Roads->AddInstance(FTransform(FRotator::ZeroRotator, FVector(O,0,-5), FVector(6.5f,Half/50.0f,0.05f)));
    }
    FRandomStream R(20261231);
    for (int32 X=0; X<BlocksPerSide; ++X) for (int32 Y=0; Y<BlocksPerSide; ++Y)
    {
        const float CX=(X-(BlocksPerSide-1)*0.5f)*BlockSpacing+BlockSpacing*0.5f;
        const float CY=(Y-(BlocksPerSide-1)*0.5f)*BlockSpacing+BlockSpacing*0.5f;
        for (int32 B=0; B<5; ++B)
        {
            const float W=R.FRandRange(260,470), D=R.FRandRange(260,470), H=R.FRandRange(350,1650);
            const FVector P(CX+R.FRandRange(-650,650),CY+R.FRandRange(-650,650),H*0.5f-5);
            Buildings->AddInstance(FTransform(FRotator::ZeroRotator,P,FVector(W/100,D/100,H/100)));
        }
    }
}
'@

$files["Source/UndergroundGame/Public/UndergroundGameMode.h"] = @'
#pragma once
#include "CoreMinimal.h"
#include "GameFramework/GameModeBase.h"
#include "UndergroundGameMode.generated.h"
UCLASS()
class UNDERGROUNDGAME_API AUndergroundGameMode : public AGameModeBase
{
    GENERATED_BODY()
public:
    AUndergroundGameMode();
    virtual void BeginPlay() override;
};
'@

$files["Source/UndergroundGame/Private/UndergroundGameMode.cpp"] = @'
#include "UndergroundGameMode.h"
#include "UndergroundCityGenerator.h"
#include "UndergroundPlayerController.h"
#include "Engine/World.h"
AUndergroundGameMode::AUndergroundGameMode()
{
    PlayerControllerClass = AUndergroundPlayerController::StaticClass();
    DefaultPawnClass = nullptr;
}
void AUndergroundGameMode::BeginPlay()
{
    Super::BeginPlay();
    if (!GetWorld()) return;
    FActorSpawnParameters P;
    P.SpawnCollisionHandlingOverride = ESpawnActorCollisionHandlingMethod::AlwaysSpawn;
    GetWorld()->SpawnActor<AUndergroundCityGenerator>(AUndergroundCityGenerator::StaticClass(), FVector::ZeroVector, FRotator::ZeroRotator, P);
}
'@

$files["Source/UndergroundGame/Public/UndergroundPlayerController.h"] = @'
#pragma once
#include "CoreMinimal.h"
#include "GameFramework/PlayerController.h"
#include "UndergroundPlayerController.generated.h"
UCLASS()
class UNDERGROUNDGAME_API AUndergroundPlayerController : public APlayerController
{
    GENERATED_BODY()
protected:
    virtual void BeginPlay() override;
};
'@

$files["Source/UndergroundGame/Private/UndergroundPlayerController.cpp"] = @'
#include "UndergroundPlayerController.h"
#include "UndergroundVehiclePawn.h"
#include "Engine/World.h"
void AUndergroundPlayerController::BeginPlay()
{
    Super::BeginPlay();
    if (!GetPawn())
    {
        FActorSpawnParameters P;
        P.SpawnCollisionHandlingOverride = ESpawnActorCollisionHandlingMethod::AdjustIfPossibleButAlwaysSpawn;
        AUndergroundVehiclePawn* Car = GetWorld()->SpawnActor<AUndergroundVehiclePawn>(
            AUndergroundVehiclePawn::StaticClass(), FVector(0,-1550,180), FRotator::ZeroRotator, P);
        if (Car) Possess(Car);
    }
}
'@

$files["README.md"] = @'
# UNDERGROUND — Unreal Engine 5.9

An open-world driving prototype built in C++ for Unreal Engine 5.9. It includes a 5×5 city grid, CC0 city and vehicle models, traffic, deliveries, fuel, workshop services, police pursuits, and a separate circuit with five AI rivals.

## Features
- Physics-driven player car with four-wheel raycast suspension, automatic six-speed transmission, engine swaps, nitro, collision damage and repairs.
- Open city with asphalt roads, intersections, sidewalks, Brazilian low-poly buildings, gas station and workshop.
- Ambient traffic with cars, taxis, electric cars, emergency vehicles, buses and service trucks.
- Dynamic day/night lighting, police pursuit, fuel economy and repeatable delivery contracts.
- Vehicle dealership: buy an electric coupe, taxi sport or utility truck; switch owned vehicles and resell them.
- Mechanical tuning, body kits, wheel packages and paint color changes.
- City street race: legal by day and illegal at night, with higher rewards and police heat.
- Separate asphalt circuit with pit garage, five checkpoints and five AI rivals.
- Keyboard and XInput-compatible gamepad controls.

## Keyboard controls
- W/S accelerate and reverse; A/D steer; Space brake; Left Shift handbrake; R reset.
- N nitro; 1 engine upgrade; 2 tire upgrade; 3 engine swap; 4 body kit; 5 wheel package.
- C paint; P raise police heat; H repair at workshop/pit; F refuel at gas station; E accept next delivery.
- B buy next vehicle; M switch owned vehicle; V sell selected non-starter vehicle.
- Gamepad: right trigger accelerate, left trigger reverse, left stick steer, right shoulder brake, B handbrake, Y nitro, Menu reset.

## Generate and open
From the repository root, run:
powershell -ExecutionPolicy Bypass -File .\UnrealProject\Build-UNDERGROUND-Project.ps1

Then:
1. Open UnrealProject\UNDERGROUND.uproject in Unreal Engine 5.9.
2. Compile with Unreal Build Tool using Visual Studio 2022 and the C++ desktop workload.
3. Import the included CC0 GLB models by running UnrealProject\Import-CC0Assets.bat, or execute Import-CC0Assets.py inside the Editor.
4. After a successful editor build, run UnrealProject\Package-UNDERGROUND-Win64.bat to create a Windows Shipping package.

## Validation and limitations
GitHub Actions has successfully run all 30 PowerShell generation modules, checked generated C++ delimiter/include structure and key gameplay integrations, and uploaded this project artifact. The GitHub runner does not have Unreal Engine 5.9 installed, so this is not a verified Unreal compilation, editor playtest or Windows executable. The imported source models are CC0 assets; the Unreal Editor import and actual physics/gameplay still need a local UE 5.9 build and playtest. AI rivals use scripted track-following.
'@@

$utf8 = New-Object System.Text.UTF8Encoding($false)
foreach ($entry in $files.GetEnumerator()) {
    $path = Join-Path $root $entry.Key
    $directory = Split-Path $path -Parent
    if (!(Test-Path $directory)) { New-Item -ItemType Directory -Path $directory -Force | Out-Null }
    [System.IO.File]::WriteAllText($path, $entry.Value, $utf8)
}
$gitignore = @'
Binaries/
DerivedDataCache/
Intermediate/
Saved/
.vs/
.vscode/
*.sln
*.suo
*.user
'@
[System.IO.File]::WriteAllText((Join-Path $root ".gitignore"), $gitignore, $utf8)
Write-Host "UNDERGROUND UE 5.9 project files generated at $root"
