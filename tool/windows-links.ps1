# Flutter can use NTFS junctions for its generated Windows plugin directories.
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\env.ps1"
$plugins = Get-Content -Raw "$PiliFocusProject\.flutter-plugins-dependencies" | ConvertFrom-Json

$folder = "$PiliFocusProject\windows\flutter\ephemeral\.plugin_symlinks"
New-Item -ItemType Directory -Force -Path $folder | Out-Null
foreach ($plugin in $plugins.plugins.windows) {
    if ($plugin.name -notmatch '^[A-Za-z0-9_]+$') { throw 'Invalid plugin name' }
    $target = (Resolve-Path -LiteralPath $plugin.path).Path.TrimEnd('\')
    if (!$target.StartsWith("$env:PUB_CACHE\", [StringComparison]::OrdinalIgnoreCase)) {
        throw "Unexpected plugin path $target"
    }
    $link = Join-Path $folder $plugin.name
    if (!(Test-Path -LiteralPath $link)) {
        New-Item -Path $link -ItemType Junction -Target $target | Out-Null
    }
    if ((Get-Item -LiteralPath $link -Force).Target.TrimEnd('\') -ne $target) {
        throw "Stale plugin path $link"
    }
}
Write-Host "Verified $($plugins.plugins.windows.Count) windows plugin links."
