# Compile the Android vector into matching desktop and legacy launcher resources.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationCore
$project = (Resolve-Path "$PSScriptRoot\..").Path
$res = "$project\android\app\src\main\res"
[xml]$source = Get-Content -Raw "$res\drawable\ic_launcher_foreground.xml"
$path = $source.vector.path.GetAttribute('pathData','http://schemas.android.com/apk/res/android')
$geometry = [Windows.Media.Geometry]::Parse("F0 $path")
$blue = [Windows.Media.BrushConverter]::new().ConvertFromString('#1967D2')
function Export-FocusMark([int]$size, [string]$target, [bool]$square = $false) {
    $drawing = [Windows.Media.DrawingVisual]::new()
    $context = $drawing.RenderOpen()
    $radius = if ($square) {0} else {0.225 * $size}
    $context.DrawRoundedRectangle($blue, $null, [Windows.Rect]::new(0,0,$size,$size),$radius,$radius)
    $scale = $size * 0.58 / $geometry.Bounds.Height
    $context.PushTransform([Windows.Media.TranslateTransform]::new($size / 2, $size / 2))
    $context.PushTransform([Windows.Media.ScaleTransform]::new($scale,$scale))
    $context.PushTransform([Windows.Media.TranslateTransform]::new(-54,-54))
    $context.DrawGeometry([Windows.Media.Brushes]::White,$null,$geometry)
    $context.Pop()
    $context.Pop()
    $context.Pop()
    $context.Close()
    $bitmap = [Windows.Media.Imaging.RenderTargetBitmap]::new($size,$size,96,96,[Windows.Media.PixelFormats]::Pbgra32)
    $bitmap.Render($drawing)
    $encoder = [Windows.Media.Imaging.PngBitmapEncoder]::new()
    $encoder.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
    $stream = [IO.MemoryStream]::new()
    $encoder.Save($stream)
    $bytes = $stream.ToArray()
    $stream.Dispose()
    if ($target) { [IO.File]::WriteAllBytes($target,$bytes) } else { return ,$bytes }
}
$assets = "$project\assets\images\logo"
Export-FocusMark 512 "$assets\logo.png"
Export-FocusMark 512 "$assets\logo_2.png"
Export-FocusMark 256 "$assets\desktop\logo_large.png"
Export-FocusMark 512 "$project\android\app\src\main\ic_launcher-playstore.png" $true
foreach ($item in @{mdpi=48;hdpi=72;xhdpi=96;xxhdpi=144;xxxhdpi=192}.GetEnumerator()) {
    Export-FocusMark $item.Value "$res\mipmap-$($item.Key)\ic_launcher.png"
}
$sizes = 16,20,24,32,40,48,64,128,256
$buffer = [IO.MemoryStream]::new()
$writer = [IO.BinaryWriter]::new($buffer)
$writer.Write([uint16]0)
$writer.Write([uint16]1)
$writer.Write([uint16]$sizes.Count)
$offset = 6 + 16 * $sizes.Count
$images = foreach ($n in $sizes) {
    [byte[]]$data = Export-FocusMark $n ''
    $writer.Write([byte]($n % 256))
    $writer.Write([byte]($n % 256))
    $writer.Write([uint16]0)
    $writer.Write([uint16]1)
    $writer.Write([uint16]32)
    $writer.Write([uint32]$data.Length)
    $writer.Write([uint32]$offset)
    $offset += $data.Length
    ,$data
}
foreach ($bytes in $images) { $writer.Write([byte[]]$bytes) }
$writer.Flush()
[IO.File]::WriteAllBytes("$project\windows\runner\resources\app_icon.ico",$buffer.ToArray())
[IO.File]::WriteAllBytes("$assets\ico\app_icon.ico",$buffer.ToArray())
$writer.Dispose()
$buffer.Dispose()
