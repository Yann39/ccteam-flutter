<#
.SYNOPSIS
    Takes the screenshots of the documentation and of the website on an Android emulator or device, see the README.

.DESCRIPTION
    Runs integration_test/screenshots_test.dart on the demo with test_driver/screenshots.dart as driver: the app goes
    through its screens by itself, and each screen is saved as a PNG of the whole screen (status and navigation bars
    included). The status bar is put in the demo mode of Android meanwhile (12:00, full battery and wifi, no mobile
    network nor notification icon).

    The build is a debug one with SCREENSHOTS=true: no debug banner, no mark of the demo. flutter drive installs it
    over the debug app of the device (net.ccteam.dev) and uninstalls it at the end, the Play Store app (net.ccteam) is
    not touched. Each screenshot waits for the images of the screen, downloaded again on each run.

    The PNGs are then converted to JPG: in doc\ at the width of the screenshots of the README, in site\ at full size
    for the website (which resizes them itself). The screenshots of a previous run in the folder are deleted first.

.PARAMETER Device
    Serial of the device (adb devices), e.g. emulator-5554. By default the only device connected.

.PARAMETER DefinesFile
    JSON file of the --dart-define values (API_BASE_URL, DEMO_API_BASE_URL, LYCHEE_BASE_URL, LYCHEE_ROOT_ALBUM_ID,
    LYCHEE_DEMO_ROOT_ALBUM_ID), see screenshots.example.json. screenshots.json by default, ignored by git.

.PARAMETER OutputDir
    Folder of the screenshots. screenshots\<name of the emulator or model of the device> by default.

.PARAMETER DocWidth
    Width in pixels of the JPGs of doc\, 277 by default (the screenshots of the README).

.PARAMETER JpgQuality
    Quality of the JPGs, from 0 to 100, 85 by default.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tool\screenshots.ps1 -Device emulator-5554
#>
param(
    [string]$Device,
    [string]$DefinesFile = 'screenshots.json',
    [string]$OutputDir,
    [int]$DocWidth = 277,
    [int]$JpgQuality = 85
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

# adb: from the Android SDK, or the PATH
$adb = $null
foreach ($sdk in @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, (Join-Path $env:LOCALAPPDATA 'Android\Sdk'))) {
    if ($sdk -and (Test-Path (Join-Path $sdk 'platform-tools\adb.exe'))) {
        $adb = Join-Path $sdk 'platform-tools\adb.exe'
        break
    }
}
if (-not $adb) {
    $command = Get-Command adb -ErrorAction SilentlyContinue
    if (-not $command) { throw 'adb not found: set ANDROID_HOME or put adb in the PATH' }
    $adb = $command.Source
}

if (-not (Test-Path $DefinesFile)) {
    throw "$DefinesFile not found: copy screenshots.example.json to $DefinesFile and fill in the values"
}

# device: the one given, or the only one connected
if (-not $Device) {
    $devices = @(& $adb devices | Select-Object -Skip 1 | Where-Object { $_ -match '\tdevice$' } | ForEach-Object { ($_ -split '\t')[0] })
    if ($devices.Count -ne 1) {
        throw "$($devices.Count) devices connected, pick one with -Device (adb devices)"
    }
    $Device = $devices[0]
}

# output folder named after the emulator (or the model of the device)
if (-not $OutputDir) {
    $name = $null
    if ($Device -like 'emulator-*') {
        $name = (& $adb -s $Device emu avd name | Select-Object -First 1)
    }
    if (-not $name) {
        $name = (& $adb -s $Device shell getprop ro.product.model)
    }
    $OutputDir = Join-Path 'screenshots' ($name.Trim() -replace '[^\w.-]', '_')
}
New-Item -ItemType Directory -Force $OutputDir | Out-Null
# no screenshot of a previous run left among the new ones
Get-ChildItem $OutputDir -Filter *.png | Remove-Item
foreach ($folder in 'doc', 'site') {
    if (Test-Path (Join-Path $OutputDir $folder)) { Remove-Item -Recurse (Join-Path $OutputDir $folder) }
}

# saves the PNGs of $OutputDir as JPGs in $OutputDir\$folder, $width pixels wide (full size when 0)
function Convert-ToJpg([string]$folder, [int]$width) {
    Add-Type -AssemblyName System.Drawing
    $target = New-Item -ItemType Directory -Force (Join-Path $OutputDir $folder)
    $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
    $parameters = New-Object System.Drawing.Imaging.EncoderParameters 1
    $parameters.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality, [long]$JpgQuality)
    foreach ($png in Get-ChildItem $OutputDir -Filter *.png) {
        $image = [System.Drawing.Image]::FromFile($png.FullName)
        try {
            $w = if ($width -gt 0) { $width } else { $image.Width }
            $h = [int][Math]::Round($image.Height * $w / $image.Width)
            $bitmap = New-Object System.Drawing.Bitmap $w, $h
            $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
            $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
            $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
            # no light border from the pixels outside the image
            $attributes = New-Object System.Drawing.Imaging.ImageAttributes
            $attributes.SetWrapMode([System.Drawing.Drawing2D.WrapMode]::TileFlipXY)
            $graphics.DrawImage($image, (New-Object System.Drawing.Rectangle 0, 0, $w, $h), 0, 0, $image.Width, $image.Height, [System.Drawing.GraphicsUnit]::Pixel, $attributes)
            $bitmap.Save((Join-Path $target.FullName ($png.BaseName + '.jpg')), $codec, $parameters)
            $graphics.Dispose()
            $bitmap.Dispose()
        }
        finally {
            $image.Dispose()
        }
    }
}

function Send-DemoMode([string[]]$extras) {
    & $adb -s $Device shell am broadcast -a com.android.systemui.demo @extras | Out-Null
}

Write-Host "Screenshots of $Device in $OutputDir"
& $adb -s $Device shell settings put global sysui_demo_allowed 1
Send-DemoMode @('-e', 'command', 'enter')
Send-DemoMode @('-e', 'command', 'clock', '-e', 'hhmm', '1200')
Send-DemoMode @('-e', 'command', 'battery', '-e', 'level', '100', '-e', 'plugged', 'false')
Send-DemoMode @('-e', 'command', 'network', '-e', 'wifi', 'show', '-e', 'level', '4')
Send-DemoMode @('-e', 'command', 'network', '-e', 'mobile', 'hide')
Send-DemoMode @('-e', 'command', 'notifications', '-e', 'visible', 'false')

# read by the driver (adb reads ANDROID_SERIAL itself)
$env:ADB = $adb
$env:ANDROID_SERIAL = $Device
$env:SCREENSHOTS_DIR = (Resolve-Path $OutputDir).Path

try {
    flutter drive `
        --driver=test_driver/screenshots.dart `
        --target=integration_test/screenshots_test.dart `
        -d $Device `
        "--dart-define-from-file=$DefinesFile" `
        --dart-define=SCREENSHOTS=true
    $exitCode = $LASTEXITCODE
}
finally {
    Send-DemoMode @('-e', 'command', 'exit')
}

# also the screenshots taken before a failure, to check them
if (Get-ChildItem $OutputDir -Filter *.png) {
    Convert-ToJpg 'doc' $DocWidth
    Convert-ToJpg 'site' 0
    Write-Host "JPGs in $(Join-Path $OutputDir 'doc') ($DocWidth px wide) and $(Join-Path $OutputDir 'site') (full size)"
}
exit $exitCode
