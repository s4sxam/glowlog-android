# Recreate the Android resources from the 108-unit foreground (PowerShell 7, Windows).
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$res = (Resolve-Path "$PSScriptRoot/../android/app/src/main/res").Path
function Write-GlowVector([string]$name, [string]$ink, [int]$dp) {
    @"
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="${dp}dp" android:height="${dp}dp"
    android:viewportWidth="108" android:viewportHeight="108">
    <path android:fillColor="$ink"
        android:pathData="M68,30C68,44 62,56 48,57C40,57 36,52 37,46C39,36 53,31 68,30Z"/>
    <path android:pathData="M36,68Q54,57 72,68" android:fillColor="@android:color/transparent"
        android:strokeWidth="6" android:strokeLineCap="round" android:strokeColor="$ink"/>
</vector>
"@ | Set-Content "$res/drawable/$name.xml" -Encoding utf8
}
Write-GlowVector ic_foreground '#FFFFFF' 108
Write-GlowVector ic_monochrome '#FFFFFF' 108
Write-GlowVector splash_mark '@color/brand' 288
foreach ($v in 26,33) {
    $mono = if ($v -eq 33) { '    <monochrome android:drawable="@drawable/ic_monochrome"/>' }
    foreach ($name in 'ic_launcher','ic_launcher_round') {
        @"
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/launcher"/>
    <foreground android:drawable="@drawable/ic_foreground"/>
$mono
</adaptive-icon>
"@ | Set-Content "$res/mipmap-anydpi-v$v/$name.xml" -Encoding utf8
    }
}
foreach ($folder in 'drawable','drawable-v21') {
    @'
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:drawable="@color/window"/>
    <item android:gravity="center" android:width="288dp" android:height="288dp"
        android:drawable="@drawable/splash_mark"/>
</layer-list>
'@ | Set-Content "$res/$folder/launch_background.xml" -Encoding utf8
}
# Legacy tiles are already masked. Frame the 66-unit safe area in the visible tile.
$leaf = [Drawing.Drawing2D.GraphicsPath]::new()
$leaf.AddBezier(68,30,68,44,62,56,48,57)
$leaf.AddBezier(48,57,40,57,36,52,37,46)
$leaf.AddBezier(37,46,39,36,53,31,68,30)
$leaf.CloseFigure()
$pen = [Drawing.Pen]::new([Drawing.Color]::White,6)
$pen.StartCap = $pen.EndCap = [Drawing.Drawing2D.LineCap]::Round
$sage = [Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml('#246B50'))
foreach ($round in $false,$true) {
    $master = [Drawing.Bitmap]::new(1056,1056)
    $canvas = [Drawing.Graphics]::FromImage($master)
    $canvas.SmoothingMode = 'AntiAlias'
    $canvas.ScaleTransform(16,16)
    if ($round) {
        $canvas.FillEllipse($sage,1,1,64,64)
        $name = 'ic_launcher_round'
    } else {
        $tile = [Drawing.Drawing2D.GraphicsPath]::new()
        $tile.AddArc(1,1,28,28,180,90)
        $tile.AddArc(37,1,28,28,270,90)
        $tile.AddArc(37,37,28,28,0,90)
        $tile.AddArc(1,37,28,28,90,90)
        $tile.CloseFigure()
        $canvas.FillPath($sage,$tile)
        $tile.Dispose()
        $name = 'ic_launcher'
    }
    $canvas.TranslateTransform(-21,-21)
    $canvas.FillPath([Drawing.Brushes]::White,$leaf)
    # Cubic equivalent of M36 68 Q54 57 72 68.
    $canvas.DrawBezier($pen,[single]36,68,48,[single](182/3),60,[single](182/3),72,68)
    $canvas.Dispose()
    foreach ($entry in @{mdpi=48;hdpi=72;xhdpi=96;xxhdpi=144;xxxhdpi=192}.GetEnumerator()) {
        $n = $entry.Value
        $bitmap = [Drawing.Bitmap]::new($n,$n)
        $graphics = [Drawing.Graphics]::FromImage($bitmap)
        $graphics.PixelOffsetMode = 'HighQuality'
        $graphics.InterpolationMode = 'HighQualityBicubic'
        $graphics.DrawImage($master,0,0,$n,$n)
        $bitmap.Save("$res/mipmap-$($entry.Key)/$name.png",[Drawing.Imaging.ImageFormat]::Png)
        $graphics.Dispose()
        $bitmap.Dispose()
    }
    $master.Dispose()
}
$leaf.Dispose()
$pen.Dispose()
$sage.Dispose()
