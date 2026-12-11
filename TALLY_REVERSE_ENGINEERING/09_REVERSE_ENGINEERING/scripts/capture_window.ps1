# capture_window.ps1 - read-only window screenshot capture (no input sent to the app)
# Observation helper for TallyPrime black-box RE on Windows (REA native-UI tools are macOS-only).
param(
  [int]$ProcessId = 760,
  [string]$OutFile = "capture.png",
  [int]$Mode = 2           # 2 = PrintWindow with PW_RENDERFULLCONTENT, 1 = PrintWindow basic, 0 = screen copy of window rect
)

Add-Type -AssemblyName System.Drawing

$sig = @"
using System;
using System.Runtime.InteropServices;
public class Win32Cap {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr hWnd, IntPtr hdcBlt, uint nFlags);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern int GetWindowTextLength(IntPtr hWnd);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr hWnd, System.Text.StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr hWnd);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
}
"@
if (-not ("Win32Cap" -as [type])) { Add-Type -TypeDefinition $sig }
[void][Win32Cap]::SetProcessDPIAware()

$proc = Get-Process -Id $ProcessId -ErrorAction Stop
$hWnd = $proc.MainWindowHandle
if ($hWnd -eq [IntPtr]::Zero) { throw "Process $ProcessId has no main window handle." }

$r = New-Object Win32Cap+RECT
[void][Win32Cap]::GetWindowRect($hWnd, [ref]$r)
$width = $r.Right - $r.Left
$height = $r.Bottom - $r.Top
if ($width -le 0 -or $height -le 0) { throw "Window rect is empty: $width x $height" }

$bmp = New-Object System.Drawing.Bitmap $width, $height, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)

$ok = $false
if ($Mode -eq 2 -or $Mode -eq 1) {
  $hdc = $g.GetHdc()
  $flags = if ($Mode -eq 2) { [uint32]2 } else { [uint32]0 }
  $ok = [Win32Cap]::PrintWindow($hWnd, $hdc, $flags)
  $g.ReleaseHdc($hdc)
}
if (-not $ok -or $Mode -eq 0) {
  $g.CopyFromScreen($r.Left, $r.Top, 0, 0, (New-Object System.Drawing.Size $width, $height))
  $ok = $true
}
$g.Dispose()

$full = [System.IO.Path]::GetFullPath($OutFile)
$dir = [System.IO.Path]::GetDirectoryName($full)
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
$bmp.Save($full, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()

[pscustomobject]@{
  ProcessId = $ProcessId
  ProcessName = $proc.ProcessName
  WindowTitle = $proc.MainWindowTitle
  Handle = $hWnd.ToInt64()
  Left = $r.Left; Top = $r.Top; Width = $width; Height = $height
  Foreground = ([Win32Cap]::GetForegroundWindow() -eq $hWnd)
  OutFile = $full
} | Format-List | Out-String -Width 200
