# Takes store screenshots from a phone connected by USB, at 1920 x 1080.
# Start the game on the phone first, then run from the project folder:
#   powershell -ExecutionPolicy Bypass -File tool\screenshots.ps1
# The size of the screen is changed for the pictures and put back afterwards.

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)

$sdk = $env:ANDROID_HOME
if (-not $sdk) { $sdk = 'E:\Android\Sdk' }
$adb = Join-Path $sdk 'platform-tools\adb.exe'
if (-not (Test-Path $adb)) { Write-Host "adb was not found at $adb. Set ANDROID_HOME." -ForegroundColor Red; exit 1 }

$folder = 'store\screenshots'
New-Item -ItemType Directory -Force $folder | Out-Null

# Nothing here gives away an answer or an ending.
$pictures = @(
    @('01_menu', 'The main menu'),
    @('02_vestibule', 'The Vestibule, with nothing open'),
    @('03_reading_room', 'The Great Reading Room'),
    @('04_conversation', 'The first conversation with Mr. Lisle'),
    @('05_journal', 'The journal, open at a clue'),
    @('06_puzzle', 'The clock, before it is solved'),
    @('07_bindery', 'The Bindery'),
    @('08_study', 'The Study')
)

try {
    & $adb shell wm size 1080x1920
    foreach ($picture in $pictures) {
        $answer = Read-Host "Show: $($picture[1]). Enter takes the picture, s skips, q stops"
        if ($answer -eq 'q') { break }
        if ($answer -eq 's') { continue }
        & $adb shell screencap -p /sdcard/vesperium_shot.png
        & $adb pull /sdcard/vesperium_shot.png "$folder\$($picture[0]).png"
    }
} finally {
    & $adb shell wm size reset
    & $adb shell rm -f /sdcard/vesperium_shot.png
}

Add-Type -AssemblyName System.Drawing
foreach ($file in Get-ChildItem $folder -Filter '*.png') {
    $image = [System.Drawing.Image]::FromFile($file.FullName)
    try {
        $good = $image.Width -eq 1920 -and $image.Height -eq 1080
        $note = if ($good) { 'good' } else { 'WRONG SIZE, take it again in landscape' }
        Write-Host "$($file.Name): $($image.Width) x $($image.Height), $note"
        # Google Play accepts pictures without transparency only.
        $flat = New-Object System.Drawing.Bitmap $image.Width, $image.Height, ([System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
        $pen = [System.Drawing.Graphics]::FromImage($flat)
        $pen.DrawImage($image, 0, 0, $image.Width, $image.Height)
        $pen.Dispose()
    } finally { $image.Dispose() }
    $flat.Save($file.FullName, [System.Drawing.Imaging.ImageFormat]::Png)
    $flat.Dispose()
}
