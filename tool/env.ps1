# Dot-source from PowerShell to activate the workspace toolchain for this session.
$PiliFocusProject = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$PiliFocusSdk = (Resolve-Path (Join-Path $PiliFocusProject '..\.pilifocus-sdk')).Path
$env:FLUTTER_ROOT = "$PiliFocusSdk\flutter"
$env:JAVA_HOME = "$PiliFocusSdk\jdk"
$env:ANDROID_HOME = "$PiliFocusSdk\android-sdk"
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
$env:ANDROID_USER_HOME = "$PiliFocusSdk\android-user"
$env:ANDROID_AVD_HOME = "$env:ANDROID_USER_HOME\avd"
$env:PUB_CACHE = "$PiliFocusSdk\pub-cache"
$env:GRADLE_USER_HOME = "$PiliFocusSdk\gradle-user"
$env:FLUTTER_SUPPRESS_ANALYTICS = 'true'
$tools = @("$PiliFocusSdk\bin", "$env:FLUTTER_ROOT\bin", "$env:JAVA_HOME\bin", "$env:ANDROID_HOME\platform-tools",
           "$env:ANDROID_HOME\emulator", "$env:ANDROID_HOME\cmdline-tools\latest\bin")
$env:Path = ($tools + @($env:Path -split ';' | Where-Object { $_ -and $_ -notin $tools })) -join ';'
# Pub spawns git for plugin checkouts. Some Java paths exceed MAX_PATH.
if ($env:PILIFOCUS_GIT_LONGPATHS -ne '1') {
    $index = [int]$env:GIT_CONFIG_COUNT
    [Environment]::SetEnvironmentVariable("GIT_CONFIG_KEY_$index", 'core.longpaths', 'Process')
    [Environment]::SetEnvironmentVariable("GIT_CONFIG_VALUE_$index", 'true', 'Process')
    $env:GIT_CONFIG_COUNT = [string]($index + 1)
    $env:PILIFOCUS_GIT_LONGPATHS = '1'
}
