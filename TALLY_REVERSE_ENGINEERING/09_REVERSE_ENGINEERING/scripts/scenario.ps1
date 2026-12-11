# scenario.ps1 - run a small, reviewed navigation plan against TallyPrime and capture each step.
# Plan file: JSON array of steps:
#   {"name":"10_gateway","action":"key","keys":"{ESC}"}
#   {"name":"11_coa","action":"click","x":1122,"y":381}
# Safety:
#   * Each click is validated with WindowFromPoint (must resolve to TallyPrime's PID).
#   * ENTER is refused unless the step sets "confirm":true, so no dialog can be accepted by accident.
#   * Capture is PrintWindow-based (works even when TallyPrime is behind another window).
param(
  [int]$ProcessId = 760,
  [Parameter(Mandatory=$true)][string]$PlanFile,
  [string]$OutDir = "D:\Project\Tally\REATally\TALLY_REVERSE_ENGINEERING\09_REVERSE_ENGINEERING\Screenshots",
  [int]$DefaultWaitMs = 1100
)

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$sig = @"
using System;
using System.Runtime.InteropServices;
public class SC {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
  [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X, Y; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint f);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
  [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool f);
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
  [DllImport("user32.dll")] public static extern void SwitchToThisWindow(IntPtr h, bool t);
  [DllImport("user32.dll")] public static extern IntPtr SetFocus(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr WindowFromPoint(POINT p);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, int dx, int dy, uint d, UIntPtr e);
}
"@
if (-not ("SC" -as [type])) { Add-Type -TypeDefinition $sig }
[void][SC]::SetProcessDPIAware()

$proc = Get-Process -Id $ProcessId -ErrorAction Stop
$h = $proc.MainWindowHandle
if ($h -eq [IntPtr]::Zero -or -not [SC]::IsWindow($h)) { throw "No valid main window for PID $ProcessId" }
if ($proc.MainWindowTitle -notmatch 'Tally') { throw "Main window title '$($proc.MainWindowTitle)' is not TallyPrime." }

function Activate {
  if ([SC]::IsIconic($h)) { [void][SC]::ShowWindow($h, 9) }
  for ($i=0; $i -lt 6; $i++) {
    if ([SC]::GetForegroundWindow() -eq $h) { return $true }
    [SC]::keybd_event(0x12,0,0,[UIntPtr]::Zero); [SC]::keybd_event(0x12,0,2,[UIntPtr]::Zero)
    $fg = [SC]::GetForegroundWindow()
    $ft = [uint32]0; [void][SC]::GetWindowThreadProcessId($fg, [ref]$ft)
    $ct = [SC]::GetCurrentThreadId()
    [void][SC]::AttachThreadInput($ft, $ct, $true)
    [void][SC]::BringWindowToTop($h); [void][SC]::SetForegroundWindow($h)
    [void][SC]::SwitchToThisWindow($h, $true); [void][SC]::SetFocus($h)
    [void][SC]::AttachThreadInput($ft, $ct, $false)
    Start-Sleep -Milliseconds 200
  }
  return ([SC]::GetForegroundWindow() -eq $h)
}

function Capture([string]$name) {
  $r = New-Object SC+RECT
  [void][SC]::GetWindowRect($h, [ref]$r)
  $w = $r.Right - $r.Left; $ht = $r.Bottom - $r.Top
  $bmp = New-Object System.Drawing.Bitmap $w, $ht, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $hdc = $g.GetHdc(); $ok = [SC]::PrintWindow($h,$hdc,[uint32]2); $g.ReleaseHdc($hdc); $g.Dispose()
  if (-not (Test-Path $OutDir)) { New-Item -ItemType Directory -Force -Path $OutDir | Out-Null }
  $p = Join-Path $OutDir "$name.png"
  $bmp.Save($p, [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
  return $p
}

$plan = Get-Content -Raw -Path $PlanFile | ConvertFrom-Json
if ($plan.Count -gt 25) { throw "Plan too large; keep scenarios to 25 steps." }
if (-not (Activate)) { throw "ABORT: TallyPrime could not be made foreground; nothing executed." }

$log = New-Object System.Collections.ArrayList
foreach ($st in $plan) {
  if ($st.action -eq 'key') {
    if ($st.keys -match '(?i)\{(ENTER|RETURN)\}' -and -not $st.confirm) { throw "Refused step '$($st.name)': ENTER without confirm." }
    if ([SC]::GetForegroundWindow() -ne $h) { if (-not (Activate)) { throw "Focus lost before step '$($st.name)'." } }
    [System.Windows.Forms.SendKeys]::SendWait($st.keys)
    $rand = $st.keys
  } elseif ($st.action -eq 'click') {
    if (-not (Activate)) { throw "Focus lost before step '$($st.name)'." }
    $r = New-Object SC+RECT
    [void][SC]::GetWindowRect($h, [ref]$r)
    $sx = $r.Left + [int]$st.x; $sy = $r.Top + [int]$st.y
    $pt = New-Object SC+POINT; $pt.X = $sx; $pt.Y = $sy
    $under = [SC]::WindowFromPoint($pt)
    $upid = [uint32]0; [void][SC]::GetWindowThreadProcessId($under, [ref]$upid)
    if ($upid -ne [uint32]$ProcessId) { throw "ABORT step '$($st.name)': ($sx,$sy) belongs to PID $upid, not TallyPrime." }
    [void][SC]::SetCursorPos($sx, $sy); Start-Sleep -Milliseconds 100
    $times = if ($st.double) { 2 } else { 1 }
    for ($k=0; $k -lt $times; $k++) {
      [SC]::mouse_event(0x0002,0,0,0,[UIntPtr]::Zero); [SC]::mouse_event(0x0004,0,0,0,[UIntPtr]::Zero)
      if ($times -eq 2) { Start-Sleep -Milliseconds 80 }
    }
    $rand = "($($st.x),$($st.y))"
  } else { throw "Unknown action in step '$($st.name)'" }

  $wait = if ($st.wait_ms) { [int]$st.wait_ms } else { $DefaultWaitMs }
  Start-Sleep -Milliseconds $wait
  $path = Capture $st.name
  [void]$log.Add("$($st.name)  <- $($st.action) $rand  -> $path")
}
$log -join "`n"
