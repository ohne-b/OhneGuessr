param([Parameter(Mandatory)][string]$OutputDirectory)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
$logo = [Drawing.Image]::FromFile((Join-Path $PSScriptRoot '../../appicon.png'))
try {
    # Twice the wizard's nominal size keeps the logo sharp on scaled displays.
    foreach ($image in @(
        @{ Name = 'welcome.bmp'; Width = 328; Height = 628; Logo = 192; Color = '#f1f2f3' },
        @{ Name = 'header.bmp'; Width = 300; Height = 114; Logo = 68; Color = '#ffffff' }
    )) {
        $bitmap = [Drawing.Bitmap]::new($image.Width, $image.Height, [Drawing.Imaging.PixelFormat]::Format24bppRgb)
        $graphics = [Drawing.Graphics]::FromImage($bitmap)
        try {
            $graphics.Clear([Drawing.ColorTranslator]::FromHtml($image.Color))
            $graphics.InterpolationMode = [Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $graphics.PixelOffsetMode = [Drawing.Drawing2D.PixelOffsetMode]::HighQuality
            $graphics.DrawImage($logo, [int](($image.Width - $image.Logo) / 2), [int](($image.Height - $image.Logo) / 2), $image.Logo, $image.Logo)
            $bitmap.Save((Join-Path $OutputDirectory $image.Name), [Drawing.Imaging.ImageFormat]::Bmp)
        } finally {
            $graphics.Dispose()
            $bitmap.Dispose()
        }
    }
} finally {
    $logo.Dispose()
}
