# UNDERGROUND UE 5.9 - Module 30: native XInput-compatible gamepad controls
$ErrorActionPreference="Stop"
$root=Join-Path (Get-Location) "UnrealProject"
$utf8=New-Object System.Text.UTF8Encoding($false)
$nl=[Environment]::NewLine
$inputPath=Join-Path $root "Config/DefaultInput.ini"
$input=[System.IO.File]::ReadAllText($inputPath)
$maps=@(
'+AxisMappings=(AxisName="Throttle",Scale=1.000000,Key=Gamepad_RightTriggerAxis)',
'+AxisMappings=(AxisName="Throttle",Scale=-1.000000,Key=Gamepad_LeftTriggerAxis)',
'+AxisMappings=(AxisName="Steer",Scale=-1.000000,Key=Gamepad_LeftX)',
'+AxisMappings=(AxisName="Brake",Scale=1.000000,Key=Gamepad_RightShoulder)',
'+AxisMappings=(AxisName="Handbrake",Scale=1.000000,Key=Gamepad_FaceButton_Right)',
'+ActionMappings=(ActionName="Nitro",Key=Gamepad_FaceButton_Top)',
'+ActionMappings=(ActionName="ResetCar",Key=Gamepad_Special_Right)'
)
foreach($map in $maps){
    if($input -notmatch [regex]::Escape($map)){
        $input+=$nl+$map
    }
}
[System.IO.File]::WriteAllText($inputPath,$input,$utf8)
Write-Host "UNDERGROUND Module 30 installed: gamepad triggers, left-stick steering, brake, handbrake, nitro and reset."
