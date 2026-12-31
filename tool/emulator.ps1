[CmdletBinding()]
param([switch]$Headless)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\env.ps1"
$serial = 'emulator-5582'
$name = 'PiliFocus_API37'
if (!(Test-Path "$env:ANDROID_AVD_HOME\$name.ini")) { throw "Missing virtual device $name" }
$device = adb.exe devices | Select-String "^$serial\s"
if ($device) {
    $current = adb.exe -s $serial emu avd name
    if ($current -notcontains $name) { throw "Another virtual device is using $serial" }
} else {
    $options = @('-avd', $name, '-port', '5582', '-memory', '2048', '-no-snapshot', '-gpu', 'swiftshader')
    $style = 'Normal'
    if ($Headless) {
        $options += @('-no-window','-no-audio')
        $style = 'Hidden'
    }
    $process = Start-Process -FilePath "$env:ANDROID_HOME\emulator\emulator.exe" -ArgumentList $options -WindowStyle $style -PassThru
}
for ($i=0; $i -lt 90; $i++) {
    if ($process -and $process.HasExited) { throw 'The emulator exited during startup.' }
    if ((adb.exe devices | Select-String "^$serial\s+device") -and
        (adb.exe -s $serial shell getprop sys.boot_completed) -eq '1') {
        Write-Host "$name ready on $serial"
        return
    }
    Start-Sleep -Seconds 2
}
throw "Timed out waiting for $name"
