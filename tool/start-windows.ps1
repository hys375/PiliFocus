# Start the already-built desktop client with the local proxy only for this process.
$ErrorActionPreference = 'Stop'
$folder = Join-Path $PSScriptRoot '..\build\windows\x64\runner\Debug'
$exe = (Resolve-Path (Join-Path $folder 'PiliFocus.exe')).Path
$proxy = 'http://127.0.0.1:7897'
$settings = @{
    http_proxy = $proxy
    https_proxy = $proxy
    no_proxy = '127.0.0.1,localhost,::1'
}
Start-Process -FilePath $exe -WorkingDirectory (Split-Path $exe) -Environment $settings
