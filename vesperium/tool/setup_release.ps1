# Asks for what only you know, and makes your signing key. Run once:
#   powershell -ExecutionPolicy Bypass -File tool\setup_release.ps1
# Nothing is sent anywhere. The key and its password stay on this computer.

param([string]$KeyFolder = 'E:\Keys')

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
$utf8 = New-Object System.Text.UTF8Encoding $false

function Read-File($path) { [IO.File]::ReadAllText((Resolve-Path $path).Path, $utf8) }
function Write-File($path, $text) { [IO.File]::WriteAllText((Join-Path (Get-Location).Path $path), $text, $utf8) }
function Stop-Setup($message) { Write-Host "STOPPED: $message" -ForegroundColor Red; exit 1 }

function Read-Answer($question, $pattern, $hint) {
    while ($true) {
        $answer = (Read-Host $question).Trim()
        if ($answer -match $pattern) { return $answer }
        Write-Host "  $hint" -ForegroundColor Yellow
    }
}

# 1. Name and contact, shown in the credits and the privacy policy.
$aboutFile = 'lib/presentation/credits/about.dart'
$about = Read-File $aboutFile
if ($about -match "creator = ''|contact = ''") {
    Write-Host 'These two will be public, in the game and on the website.'
    $creator = Read-Answer 'Your name, or the name of your studio' '^[\p{L}\p{N} ._-]{2,40}$' 'Use letters, numbers, spaces, dots and dashes.'
    $contact = Read-Answer 'Public email address' '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$' 'That is not an email address.'
    $about = $about.Replace("creator = ''", "creator = '$creator'").Replace("contact = ''", "contact = '$contact'")
    $date = (Get-Date).ToString('d MMMM yyyy', [Globalization.CultureInfo]::InvariantCulture)
    foreach ($file in 'docs/PRIVACY_POLICY.md', 'site/privacy.html') {
        $text = (Read-File $file).Replace('[YOUR NAME]', $creator).Replace('[YOUR EMAIL]', $contact).Replace('[DATE]', $date)
        Write-File $file $text
    }
    Write-File $aboutFile $about
    Write-Host 'Name and contact are filled in.' -ForegroundColor Green
} else {
    Write-Host 'Name and contact were filled in before.'
}

# 2. The signing key.
if (Test-Path 'android/key.properties') {
    Write-Host 'The signing key was set up before. Nothing was changed.'
    exit 0
}
$keytool = $null
$java = flutter doctor -v | Select-String 'Java binary at: (.+)$' | Select-Object -First 1
$places = @()
if ($java) { $places += Join-Path (Split-Path $java.Matches[0].Groups[1].Value.Trim() -Parent) 'keytool.exe' }
if ($env:JAVA_HOME) { $places += Join-Path $env:JAVA_HOME 'bin\keytool.exe' }
foreach ($place in $places) { if (Test-Path $place) { $keytool = $place; break } }
if (-not $keytool) {
    $found = Get-Command keytool -ErrorAction SilentlyContinue
    if ($found) { $keytool = $found.Source }
}
if (-not $keytool) { Stop-Setup 'keytool was not found. Run flutter doctor -v and look for "Java binary at".' }

$key = Join-Path $KeyFolder 'vesperium-upload.jks'
if (Test-Path $key) { Stop-Setup "$key exists already, and is not replaced. See docs\RELEASE_CHECKLIST.md, part 3." }
New-Item -ItemType Directory -Force $KeyFolder | Out-Null

function Read-Password($question) {
    $secret = Read-Host $question -AsSecureString
    (New-Object System.Net.NetworkCredential '', $secret).Password
}
Write-Host ''
Write-Host 'Choose a password for your signing key. Without the key and its password'
Write-Host 'you can never update the app for those who installed it.'
while ($true) {
    $password = Read-Password 'New password'
    if ($password -notmatch '^[A-Za-z0-9._-]{10,}$') {
        Write-Host '  At least 10 letters, numbers, dots or dashes.' -ForegroundColor Yellow
        continue
    }
    if ($password -ceq (Read-Password 'The same again')) { break }
    Write-Host '  The two are not the same.' -ForegroundColor Yellow
}

$env:VESPERIUM_KEY = $password
try {
    & $keytool -genkeypair -keystore $key -storetype JKS -keyalg RSA -keysize 4096 -validity 10000 `
        -alias upload -dname 'CN=Vesperium' -storepass:env VESPERIUM_KEY -keypass:env VESPERIUM_KEY
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $key)) { Stop-Setup 'The key was not made.' }
} finally {
    Remove-Item Env:\VESPERIUM_KEY
}
$path = $key.Replace('\', '\\')
Write-File 'android/key.properties' "storeFile=$path`nkeyAlias=upload`nstorePassword=$password`nkeyPassword=$password`n"

Write-Host ''
Write-Host 'DONE' -ForegroundColor Green
Write-Host "  Your key: $key"
Write-Host '  Copy it to two other safe places now, and write the password down.'
Write-Host '  Next: powershell -ExecutionPolicy Bypass -File tool\build_release.ps1'
