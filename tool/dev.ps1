# Local debug build. The SDK is shared, so switch targets between builds.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateSet('windows','android')][string]$Platform,
    [switch]$Run,
    [string]$Device = 'emulator-5582'
)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\env.ps1"
Push-Location $PiliFocusProject
try {
    if (!(Test-Path '.dart_tool\package_config.json') -or !(Test-Path '.flutter-plugins-dependencies')) {
        flutter.bat pub get --offline
        if ($LASTEXITCODE -and !(Test-Path '.flutter-plugins-dependencies')) {
            throw 'Cannot restore dependencies. Check the workspace Pub cache.'
        }
        & "$PSScriptRoot\windows-links.ps1"
        flutter.bat pub get --offline
        if ($LASTEXITCODE) { throw 'Package restore failed.' }
    }
    & "$PSScriptRoot\windows-links.ps1"
    & "$PSScriptRoot\prepare.ps1" $Platform
    if ($Run) {
        if ($Platform -eq 'windows') { $Device = 'windows' }
        if ($Device -eq 'emulator-5582') { & "$PSScriptRoot\emulator.ps1" }
        flutter.bat run -d $Device --debug --no-pub
    } elseif ($Platform -eq 'windows') {
        flutter.bat build windows --debug --no-pub
    } else {
        flutter.bat build apk --debug --target-platform android-arm64,android-x64 --no-pub
    }
    if ($LASTEXITCODE) { throw "Flutter exited with $LASTEXITCODE" }
} finally {
    Pop-Location
}
