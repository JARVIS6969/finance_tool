# click_tally.ps1 - visual-menu navigation for TallyPrime recon.
# Clicks one exact point of the TallyPrime window, with safety:
#   * window is activated and verified foreground
#   * WindowFromPoint must resolve to the TallyPrime process before the click is sent
#   * capture uses PrintWindow (z-order independent)
# Coordinates are in captured-window pixels (same as the PNG evidence) and are DPI-aware.
param(
  [int]$ProcessId = 760,
  [Parameter(Mandatory=$true)][int]$X,
  [Parameter(Mandatory=$true)][int]$Y,
  [Parameter(Mandatory=$true)][string]$OutFile,
  [int]$WaitMs = 1100,
  [switch]$DoubleClick,
  [switch]$RightClick
)

Add-Type -AssemblyName System.Drawing

$sig = @"
using System;
using System.Runtime.InteropServices;
public class CT {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
  [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X, Y; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT r);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr hWnd, IntPtr hdc, uint flags);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr hWnd);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int n);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr hWnd);
  [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr hWnd);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint pid);
  [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
  [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool f);
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
  [DllImport("user32.dll")] public static extern void SwitchToThisWindow(IntPtr hWnd, bool altTab);
  [DllImport("user32.dll")] public static extern IntPtr SetFocus(IntPtr hWnd);
  [DllImport("user32.dll")] public static extern IntPtr WindowFromPoint(POINT p);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint flags, int dx, int dy, uint data, UIntPtr extra);
}
"@
if (-not ("CT" -as [type])) { Add-Type -TypeDefinition $sig }
[void][CT]::SetProcessDPIAware()

$proc = Get-Process -Id $ProcessId -ErrorAction Stop
$h = $proc.MainWindowHandle
if ($h -eq [IntPtr]::Zero -or -not [CT]::IsWindow($h)) { throw "No valid main window for PID $ProcessId" }

if ([CT]::IsIconic($h)) { [void][CT]::ShowWindow($h, 9) }
for ($i=0; $i -lt 6; $i++) {
  if ([CT]::GetForegroundWindow() -eq $h) { break }
  [CT]::keybd_event(0x12,0,0,[UIntPtr]::Zero); [CT]::keybd_event(0x12,0,2,[UIntPtr]::Zero)
  $fg = [CT]::GetForegroundWindow()
  $ft = [CT]::GetWindowThreadProcessId($fg, [ref]([uint32]0))
  $ft2 = [CT]::GetWindowThreadProcessId($fg, [ref]([uint32]0))
  $ct = [CT]::GetCurrentThreadId()
  [void][CT]::AttachThreadInput($ft, $ct, $true)
  [void][CT]::BringWindowToTop($h); [void][CT]::SetForegroundWindow($h)
  [void][CT]::SwitchToThisWindow($h, $true); [void][CT]::SetFocus($h)
  [void][CT]::AttachThreadInput($ft, $ct, $false)
  Start-Sleep -Milliseconds 200
}
if ([CT]::GetForegroundWindow() -ne $h) { throw "ABORT: TallyPrime not foreground; no click sent." }

$r = New-Object CT+RECT
[void][CT]::GetWindowRect($h, [ref]$r)
$sx = $r.Left + $X
$sy = $r.Top + $Y

$pt = New-Object CT+POINT
$pt.X = $sx; $pt.Y = $sy
$under = [CT]::WindowFromPoint($pt)
$underPid = [uint32]0
[void][CT]::GetWindowThreadProcessId($under, [ref]$underPid)

if ($underPid -ne [uint32]$ProcessId) {
  throw "ABORT: point ($sx,$sy) resolves to PID $underPid, not TallyPrime ($ProcessId). No click sent."
}

[void][CT]::SetCursorPos($sx, $sy)
Start-Sleep -Milliseconds 120
if ($RightClick) {
  [CT]::mouse_event(0x0008, 0, 0, 0, [UIntPtr]::Zero)
  [CT]::mouse_event(0x0010, 0, 0, 0, [UIntPtr]::Zero)
} elseif ($DoubleClick) {
  [CT]::mouse_event(0x0002, 0, 0, 0, [UIntPtr]::Zero); [CT]::mouse_event(0x0004, 0, 0, 0, [UIntPtr]::Zero)
  Start-Sleep -Milliseconds 80
  [CT]::mouse_event(0x0002, 0, 0, 0, [UIntPtr]::Zero); [CT]::mouse_event(0x0004, 0, 0, 0, [UIntPtr]::Zero)
} else {
  [CT]::mouse_event(0x0002, 0, 0, 0, [UIntPtr]::Zero)
  [CT]::mouse_event(0x0004, 0, 0, 0, [UIntPtr]::Zero)
}

Start-Sleep -Milliseconds $WaitMs

$w = $r.Right - $r.Left; $ht = $r.Bottom - $r.Top
$bmp = New-Object System.Drawing.Bitmap $w, $ht, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$hdc = $g.GetHdc(); $ok = [CT]::PrintWindow($h, $hdc, [uint32]2); $g.ReleaseHdc($hdc); $g.Dispose()
$full = [System.IO.Path]::GetFullPath($OutFile)
$dir = [System.IO.Path]::GetDirectoryName($full)
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
$bmp.Save($full, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()

[pscustomobject]@{ Clicked = "window($X,$Y) -> screen($sx,$sy)"; TargetPid = $underPid; OutFile = $full; Size = "$w x $ht" } | Format-List | Out-String -Width 200
