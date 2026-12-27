# Checks the project and builds the signed files: vesperium.apk for the
# website, and vesperium.aab for Google Play.
# Run from the project folder:
#   powershell -ExecutionPolicy Bypass -File tool\build_release.ps1

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)

function Stop-Release($message) {
    Write-Host ''
    Write-Host "STOPPED: $message" -ForegroundColor Red
    exit 1
}

function Invoke-Step($name, $command) {
    Write-Host ''
    Write-Host "== $name" -ForegroundColor Cyan
    & $command
    if ($LASTEXITCODE -ne 0) { Stop-Release "$name failed." }
}

# 1. What only the publisher can fill in.
$problems = @()
$about = Get-Content 'lib\presentation\credits\about.dart' -Raw
if ($about -match "creator = ''") { $problems += 'The creator is missing in lib\presentation\credits\about.dart' }
if ($about -match "contact = ''") { $problems += 'The contact is missing in lib\presentation\credits\about.dart' }
foreach ($file in 'docs\PRIVACY_POLICY.md', 'site\privacy.html') {
    if ((Get-Content $file -Raw) -match '\[(DATE|YOUR NAME|YOUR EMAIL)\]') { $problems += "There are blanks in $file" }
}
if (-not (Test-Path 'android\key.properties')) {
    $problems += 'There is no android\key.properties. See docs\RELEASE_CHECKLIST.md, part 3'
}
if ($problems.Count -gt 0) {
    $problems | ForEach-Object { Write-Host " - $_" -ForegroundColor Yellow }
    Stop-Release 'Run tool\setup_release.ps1 first.'
}

# 2. The code.
Invoke-Step 'Packages' { flutter pub get }
Invoke-Step 'Analysis' { flutter analyze }
Invoke-Step 'Tests' { flutter test }

# 3. Both files, with their debug symbols kept beside them.
Invoke-Step 'Bundle' { flutter build appbundle --release --split-debug-info=build\symbols }
$bundle = 'build\app\outputs\bundle\release\app-release.aab'
if (-not (Test-Path $bundle)) { Stop-Release 'The bundle was not made.' }
Invoke-Step 'App file' { flutter build apk --release --split-debug-info=build\symbols }
$apk = 'build\app\outputs\flutter-apk\app-release.apk'
if (-not (Test-Path $apk)) { Stop-Release 'The app file was not made.' }

# 4. Permissions of the finished app.
$manifests = @(Get-ChildItem 'build\app\intermediates' -Recurse -Filter 'AndroidManifest.xml' |
    Where-Object { $_.FullName -match 'merged_manifest' -and $_.FullName -match '[\\/]release[\\/]' })
if ($manifests.Count -eq 0) { Stop-Release 'The merged manifest was not found, so permissions could not be checked.' }
$permissions = @($manifests | Select-String -Pattern '<uses-permission[^>]*android:name="([^"]+)"' |
    ForEach-Object { $_.Matches[0].Groups[1].Value } | Sort-Object -Unique)
$unexpected = @($permissions | Where-Object { $_ -notmatch 'DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION$' })
if ($unexpected.Count -gt 0) { Stop-Release "The app asks for permissions: $($unexpected -join ', ')" }

# 5. The signature.
$keytool = $null
$places = @("$env:JAVA_HOME\bin\keytool.exe", "$env:ProgramFiles\Android\Android Studio\jbr\bin\keytool.exe")
$java = flutter doctor -v | Select-String 'Java binary at: (.+)$' | Select-Object -First 1
if ($java) { $places += Join-Path (Split-Path $java.Matches[0].Groups[1].Value.Trim() -Parent) 'keytool.exe' }
foreach ($place in $places) { if (Test-Path $place) { $keytool = $place; break } }
if (-not $keytool) {
    $found = Get-Command keytool -ErrorAction SilentlyContinue
    if ($found) { $keytool = $found.Source }
}
if ($keytool) {
    $certificate = (& $keytool -printcert -jarfile $bundle) -join "`n"
    if ($certificate -notmatch 'Owner:') { Stop-Release 'The bundle is not signed.' }
    if ($certificate -match 'CN=Android Debug') { Stop-Release 'The bundle is signed with the debug key.' }
    $signed = 'signed with your upload key'
} else {
    $signed = 'NOT CHECKED: keytool was not found'
}

# An APK carries a newer kind of signature, which only apksigner can read.
$sdk = $env:ANDROID_HOME
if (-not $sdk) { $sdk = 'E:\Android\Sdk' }
$signer = $null
if (Test-Path "$sdk\build-tools") {
    $signer = Get-ChildItem "$sdk\build-tools" -Recurse -Filter 'apksigner.bat' | Sort-Object FullName | Select-Object -Last 1
}
if ($signer) {
    $certificate = (& $signer.FullName verify --print-certs $apk) -join "`n"
    if ($LASTEXITCODE -ne 0) { Stop-Release 'The signature of the app file is not valid.' }
    if ($certificate -match 'CN=Android Debug') { Stop-Release 'The app file is signed with the debug key.' }
} else {
    $signed = "$signed. The APK was NOT CHECKED: apksigner was not found"
}

# 6. Put both in one folder, under the names that the website expects.
New-Item -ItemType Directory -Force 'release' | Out-Null
Copy-Item $bundle 'release\vesperium.aab' -Force
Copy-Item $apk 'release\vesperium.apk' -Force
$hash = (Get-FileHash 'release\vesperium.apk' -Algorithm SHA256).Hash

$version = (Select-String -Path 'pubspec.yaml' -Pattern '^version: (.+)$').Matches[0].Groups[1].Value
$size = [math]::Round((Get-Item $apk).Length / 1MB, 1)
Write-Host ''
Write-Host 'READY' -ForegroundColor Green
Write-Host "  Version:     $version"
Write-Host "  Website:     release\vesperium.apk ($size MB)"
Write-Host "  Google Play: release\vesperium.aab"
Write-Host "  SHA-256:     $hash"
Write-Host "  Permissions: none"
Write-Host "  Signature:   $signed"
