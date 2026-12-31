[CmdletBinding()]
param([Parameter(Mandatory)][ValidateSet('windows','android')][string]$Platform,[string]$Version='1.0.7')
$ErrorActionPreference='Stop'
. "$PSScriptRoot\env.ps1"
$folder = if ($Platform -eq 'android') { 'Android' } else { 'Windows' }
$dist = Join-Path $PiliFocusProject "dist\$folder"
$null = New-Item -Path $dist -ItemType Directory -Force
$prefix = "PiliFocus-$Version"
if ($Platform -eq 'android') {
    $source = "$PiliFocusProject\build\app\outputs\flutter-apk\app-release.apk"
    $target = Join-Path $dist "$prefix-Android.apk"
    $tools = "$env:ANDROID_HOME\build-tools\37.0.0"
    $report = & "$tools\apksigner.bat" verify --verbose --print-certs $source
    if ($LASTEXITCODE -or !($report -match 'certificate DN: CN=PiliFocus, OU=Android, O=PiliFocus')) { throw 'Unexpected APK signature.' }
    $report | Select-String 'certificate DN:|Verified using v2|Verified using v3'
    $info = & "$tools\aapt.exe" dump badging $source
    if ($LASTEXITCODE -or !($info -match "^package: name='org.pilifocus.client'") -or ($info -match 'application-debuggable') -or !($info -match "versionName='$Version'")) { throw 'Invalid app ID, version or release flags.' }
    $info | Select-String '^package:|^application-label:|^native-code:'
    Copy-Item -LiteralPath $source -Destination $target
} else {
    $source = "$PiliFocusProject\build\windows\x64\runner\Release"
    $target = Join-Path $dist "$prefix-Windows-x64.zip"
    foreach ($name in 'PiliFocus.exe','flutter_windows.dll','data\app.so','data\icudtl.dat','data\flutter_assets') {
        if (!(Test-Path -LiteralPath "$source\$name")) { throw "Missing $name" }
    }
    $stage = Join-Path "$PiliFocusProject\build" ("package-"+[guid]::NewGuid().ToString('N'))
    $app = Join-Path $stage 'PiliFocus'
    $null = New-Item -Path $app -ItemType Directory -Force
    # This ANGLE bundle contains an unused zlib.dll linked against the debug CRT.
    # Fail if a future plugin actually requires it instead of silently omitting it.
    $vs = Join-Path $PiliFocusSdk 'vs2026\VC'
    $crt = Get-ChildItem "$vs\Redist\MSVC\*\x64\Microsoft.VC*.CRT" -Directory | Sort-Object FullName -Descending | Select-Object -First 1
    $dump = Get-ChildItem "$vs\Tools\MSVC\*\bin\Hostx64\x64\dumpbin.exe" | Sort-Object FullName -Descending | Select-Object -First 1
    if (!$crt -or !$dump) { throw 'Visual C++ x64 runtime or dumpbin missing.' }
    Get-ChildItem -LiteralPath $source | Where-Object { $_.Name -ne 'zlib.dll' -and $_.Extension -notin '.pdb','.lib','.exp','.ilk','.log' } | Copy-Item -Recurse -Destination $app
    foreach ($dll in 'msvcp140.dll','vcruntime140.dll','vcruntime140_1.dll') {
        Copy-Item -LiteralPath (Join-Path $crt.FullName $dll) -Destination $app
    }
    $binaries = Get-ChildItem -LiteralPath $app -File | Where-Object { $_.Extension -in '.exe','.dll' }
    $deps = & $dump.FullName /dependents $binaries.FullName
    if ($LASTEXITCODE -or ($deps -match '^\s+(zlib|ucrtbased|vcruntime\d+(_\d+)?d|msvcp\d+d)\.dll\s*$')) {
        throw 'Unexpected zlib or debug runtime dependency.'
    }
    Copy-Item -LiteralPath "$PiliFocusProject\LICENSE" -Destination "$app\LICENSE.txt"
    @(
        '@echo off',
        'setlocal',
        'set "http_proxy=http://127.0.0.1:7897"',
        'set "https_proxy=http://127.0.0.1:7897"',
        'set "no_proxy=127.0.0.1,localhost,::1"',
        'start "" /D "%~dp0" "%~dp0PiliFocus.exe"',
        'endlocal'
    ) | Set-Content -LiteralPath "$app\Start-LocalProxy.cmd" -Encoding ascii
    @(
        "PiliFocus $Version · Windows x64",
        '',
        '请先解压完整文件夹。直接打开 PiliFocus.exe 可使用系统的正常网络环境。',
        '如需使用本地代理，可运行 Start-LocalProxy.cmd，仅为此进程设置本地代理 127.0.0.1 端口 7897。',
        '请仅在使用此本机代理时运行该脚本。它不会更改系统代理或 hosts。',
        '',
        '在「我的 → 设置 → 专注设置」里管理搜索建议、直播、弹幕和消息，在「UP 主空间设置」中管理栏目。',
        '充电使用内置网页，请先登录当前账号。',
        '本项目基于 PiliPlus，保留原项目 GPL 许可证。'
    ) | Set-Content -LiteralPath "$app\使用说明.txt" -Encoding utf8BOM
    $zip = "$stage.zip"
    [IO.Compression.ZipFile]::CreateFromDirectory($stage,$zip,[IO.Compression.CompressionLevel]::Optimal,$false)
    Copy-Item -LiteralPath $zip -Destination $target
}
$hash = Get-FileHash -LiteralPath $target -Algorithm SHA256
"$($hash.Hash)  $(Split-Path $target -Leaf)" | Set-Content -LiteralPath "$target.sha256" -Encoding ascii
Get-Item -LiteralPath $target | Select-Object Name, Length, LastWriteTime
