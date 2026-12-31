[CmdletBinding()]
param([string]$Version='1.0.7')
$ErrorActionPreference='Stop'
. "$PSScriptRoot\env.ps1"
$dist = Join-Path $PiliFocusProject 'dist\Windows'
$prefix = "PiliFocus-$Version-Windows-x64"
$zip = Join-Path $dist "$prefix.zip"
if ((Get-FileHash $zip).Hash -ne (Get-Content "$zip.sha256").Split(' ')[0]) {throw 'Portable build checksum mismatch'}
$compiler = "$PiliFocusSdk\inno6\ISCC.exe"
if (!(Test-Path -LiteralPath $compiler)) {throw 'Install Inno Setup 6 to .pilifocus-sdk\inno6'}
$stage = Join-Path $PiliFocusProject ('build\setup-'+[guid]::NewGuid().ToString('N'))
[IO.Compression.ZipFile]::ExtractToDirectory($zip,$stage)
$source = Join-Path $stage 'PiliFocus'
$info = (Get-Item "$source\PiliFocus.exe").VersionInfo
if ($info.IsDebug -or $info.ProductVersion.Split('+')[0] -ne $Version) {throw 'Incorrect source version'}
& $compiler /Qp "/DAppVersion=$Version" "/DOutputDir=$dist" "/DAppSource=$source" "$PiliFocusProject\windows\packaging\exe\pilifocus.iss"
if ($LASTEXITCODE) {throw 'Failed to compile setup'}
$target = Join-Path $dist "$prefix-Setup.exe"
$hash = Get-FileHash -LiteralPath $target -Algorithm SHA256
"$($hash.Hash)  $(Split-Path $target -Leaf)" | Set-Content -LiteralPath "$target.sha256" -Encoding ascii
Get-Item -LiteralPath $target | Select-Object Name,Length,LastWriteTime
