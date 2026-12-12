# ocr_screen.ps1 - OCR a PNG using the built-in Windows.Media.Ocr engine (no extra installs).
# Usage: powershell -File ocr_screen.ps1 -Path shot.png [-Lang en-US] [-Scale 2]
param(
  [Parameter(Mandatory=$true)][string]$Path,
  [string]$Lang = "en-US",
  [int]$Scale = 2
)

Add-Type -AssemblyName System.Runtime.WindowsRuntime
Add-Type -AssemblyName System.Drawing

# Windows PowerShell 5.1 needs explicit WinRT type activation.
[void][Windows.Storage.StorageFile, Windows.Storage, ContentType = WindowsRuntime]
[void][Windows.Storage.FileAccessMode, Windows.Storage, ContentType = WindowsRuntime]
[void][Windows.Graphics.Imaging.BitmapDecoder, Windows.Graphics.Imaging, ContentType = WindowsRuntime]
[void][Windows.Graphics.Imaging.SoftwareBitmap, Windows.Graphics.Imaging, ContentType = WindowsRuntime]
[void][Windows.Globalization.Language, Windows.Globalization, ContentType = WindowsRuntime]
[void][Windows.Media.Ocr.OcrEngine, Windows.Foundation, ContentType = WindowsRuntime]

$asTaskGeneric = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
  $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and
  $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
})[0]

function Await($WinRtTask, $ResultType) {
  $asTask = $asTaskGeneric.MakeGenericMethod($ResultType)
  $netTask = $asTask.Invoke($null, @($WinRtTask))
  $netTask.Wait(-1) | Out-Null
  $netTask.Result
}

# Upscale for better recognition of the small Tally font.
$img = [System.Drawing.Image]::FromFile((Resolve-Path $Path))
$w = [int]($img.Width * $Scale); $h = [int]($img.Height * $Scale)
$bmp = New-Object System.Drawing.Bitmap $w, $h
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.DrawImage($img, 0, 0, $w, $h)
$g.Dispose(); $img.Dispose()
$tmp = [System.IO.Path]::GetTempFileName() + ".png"
$bmp.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()

$file = Await ([Windows.Storage.StorageFile]::GetFileFromPathAsync($tmp)) ([Windows.Storage.StorageFile])
$stream = Await ($file.OpenAsync([Windows.Storage.FileAccessMode]::Read)) ([Windows.Storage.Streams.IRandomAccessStream])
$decoder = Await ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($stream)) ([Windows.Graphics.Imaging.BitmapDecoder])
$softwareBitmap = Await ($decoder.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])

$language = New-Object Windows.Globalization.Language $Lang
$engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromLanguage($language)
if ($null -eq $engine) { $engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages() }
if ($null -eq $engine) { throw "No OCR engine available." }

$result = Await ($engine.RecognizeAsync($softwareBitmap)) ([Windows.Media.Ocr.OcrResult])

# Emit lines with bounding boxes so callers can map text back to click coordinates.
foreach ($line in $result.Lines) {
  $xs = @($line.Words | ForEach-Object { $_.BoundingRect.X })
  $ys = @($line.Words | ForEach-Object { $_.BoundingRect.Y })
  $ws = @($line.Words | ForEach-Object { $_.BoundingRect.Width })
  $hs = @($line.Words | ForEach-Object { $_.BoundingRect.Height })
  $x = [int](($xs | Measure-Object -Minimum).Minimum / $Scale)
  $y = [int](($ys | Measure-Object -Minimum).Minimum / $Scale)
  $ww = [int](($ws | Measure-Object -Maximum).Maximum / $Scale)
  $hh = [int](($hs | Measure-Object -Maximum).Maximum / $Scale)
  "{0,5},{1,5},{2,4},{3,4}  {4}" -f $x, $y, $ww, $hh, $line.Text
}

Remove-Item $tmp -Force -ErrorAction SilentlyContinue
