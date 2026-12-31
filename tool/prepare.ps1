# Apply the upstream CI fixes to the workspace SDK and local Pub cache only.
[CmdletBinding()]
param([ValidateSet('android','windows')][string]$Platform='android')
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\env.ps1"
function Set-PiliFocusPatch([string]$Target, [string]$Name, [bool]$Enabled = $true) {
    $patchFile = Join-Path $PiliFocusProject "lib\scripts\$Name.patch"
    $temp = Join-Path $PiliFocusSdk "prepare-$PID.patch"
    [IO.File]::WriteAllText($temp, [IO.File]::ReadAllText($patchFile).Replace("`r`n","`n"),[Text.UTF8Encoding]::new($false))
    $argsApply = @('apply','--ignore-space-change','--whitespace=nowarn')
    $dir = @()
    $other = @('-R')
    if (!$Enabled) { $dir = @('-R'); $other = @() }
    git -C $Target @argsApply @dir --check $temp 2>$null
    if ($LASTEXITCODE -eq 0) {
        git -C $Target @argsApply @dir $temp
        if ($LASTEXITCODE) { throw "Failed to apply $Name" }
        Write-Host "Patched $Name ($Enabled)"
    } else {
        git -C $Target @argsApply @other --check $temp
        if ($LASTEXITCODE) { throw "Patch incompatible with $Target - $Name" }
    }
}
$previousCeiling = $env:GIT_CEILING_DIRECTORIES
try {
    $env:GIT_CEILING_DIRECTORIES = $PiliFocusSdk
    if ((git -C $env:FLUTTER_ROOT rev-parse HEAD) -ne 'fd84ba6db81a704a5cc59ea539c3ecc244c930b3') {
        throw 'PiliFocus requires a private copy of Flutter 3.50.4 in .pilifocus-sdk'
    }
    $common = @('modal_barrier','text_selection','mouse_cursor','image_anim','layout_builder',
        'navigation_drawer','popup_menu','fab','null_safety_for_selectable_region','selectable_region',
        'editable_text','text_field','scroll_position','scrollable','scrollable_gesture',
        'draggable_scrollable_sheet','scaffold','text','text_painter','sliver','double_tap_gesture',
        'media_query','hero','sliver_list','sliver_persistent_header')
    foreach ($name in $common) { Set-PiliFocusPatch $env:FLUTTER_ROOT $name }
    foreach ($name in @('bottom_sheet_android','scroll_view','navigator')) {
        Set-PiliFocusPatch $env:FLUTTER_ROOT $name ($Platform -eq 'android')
    }
    $ui = "$env:PUB_CACHE\hosted\pub.dev\material_ui-1.14.0"
    foreach ($name in @('modal_barrier_material','navigation_drawer','popup_menu','fab','text_field',
                        'scaffold','tabs','hero_controller','app_bar','flexible_space_bar')) {
        Set-PiliFocusPatch $ui "material/$name"
    }
    Set-PiliFocusPatch $ui 'material/bottom_sheet_android' ($Platform -eq 'android')
    Set-PiliFocusPatch "$env:PUB_CACHE\hosted\pub.dev\cupertino_ui-1.1.8" 'cupertino/nav_bar'
    Write-Host "Flutter patches ready for $Platform"
} finally {
    $env:GIT_CEILING_DIRECTORIES = $previousCeiling
}
