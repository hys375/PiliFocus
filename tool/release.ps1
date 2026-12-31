[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateSet('windows','android')][string]$Platform,
    [switch]$CreateSigningKey,
    [string]$Version = '1.0.8',
    [int]$BuildNumber = 9
)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\env.ps1"
Push-Location $PiliFocusProject
try {
    $keyDir = Join-Path $HOME '.pilifocus-signing'
    $properties = Join-Path $keyDir 'key.properties'
    $key = Join-Path $keyDir 'pilifocus.p12'
    if ($Platform -eq 'android') {
        if ($CreateSigningKey -and !(Test-Path $keyDir)) {
            $null = New-Item -Type Directory -Path $keyDir
            $acl = Get-Acl -LiteralPath $keyDir
            $acl.SetAccessRuleProtection($true, $false)
            $acl.SetAccessRule([System.Security.AccessControl.FileSystemAccessRule]::new(
                [System.Security.Principal.WindowsIdentity]::GetCurrent().User, 'FullControl',
                'ContainerInherit, ObjectInherit','None','Allow'))
            Set-Acl -LiteralPath $keyDir -AclObject $acl
            try {
                $env:PILIFOCUS_RELEASE_STORE = [Convert]::ToHexString([Security.Cryptography.RandomNumberGenerator]::GetBytes(32))
                keytool.exe -genkeypair -alias pilifocus -keystore $key -storetype PKCS12 -keyalg RSA -keysize 3072 -validity 10950 -storepass:env PILIFOCUS_RELEASE_STORE -dname 'CN=PiliFocus, OU=Android, O=PiliFocus' -noprompt
                if ($LASTEXITCODE) { throw 'Could not create the release key' }
                @("storeFile=$($key.Replace('\','/'))","storePassword=$env:PILIFOCUS_RELEASE_STORE",'keyAlias=pilifocus',"keyPassword=$env:PILIFOCUS_RELEASE_STORE") | Set-Content -LiteralPath $properties -Encoding utf8NoBOM
            } finally {
                $env:PILIFOCUS_RELEASE_STORE = $null
            }
        }
        if (!(Test-Path $key) -or !(Test-Path $properties)) {
            throw 'Release key required. Restore the original signing directory before building an update.'
        }
    }
    & "$PSScriptRoot\windows-links.ps1"
    & "$PSScriptRoot\prepare.ps1" $Platform
    $timestamp = [DateTimeOffset]::Now.ToUnixTimeSeconds()
    $base = (git rev-parse HEAD).Trim()
    $options = @('--release','--no-pub',"--build-name=$Version","--build-number=$BuildNumber",
        "--dart-define=pili.name=$Version","--dart-define=pili.code=$BuildNumber",
        "--dart-define=pili.hash=$base","--dart-define=pili.time=$timestamp")
    if ($Platform -eq 'windows') {
        flutter.bat build windows @options
    } else {
        flutter.bat build apk --target-platform android-arm64,android-arm,android-x64 @options
    }
    if ($LASTEXITCODE) { throw "Release failed ($LASTEXITCODE)." }
} finally {
    Pop-Location
}
