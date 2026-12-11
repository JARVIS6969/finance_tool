# drive_tally.ps1 v2 - send REAL keystrokes to TallyPrime with strict focus verification.
# Why: TallyPrime (custom "Ganeshji" window, no MSAA/UIA tree) ignores some synthetic
# PostMessage sequences; real SendInput keystrokes to the focused window work.
# Safety:
#   * Refuses to send anything unless TallyPrime is verified as the foreground window.
#   * Re-verifies foreground immediately before and after the send; reports a leak.
#   * Captures via PrintWindow (z-order independent), never CopyFromScreen.
param(
  [int]$ProcessId = 760,
  [Parameter(Mandatory=$true)][string]$Keys,
  [Parameter(Mandatory=$true)][string]$OutFile,
  [int]$WaitMs = 900,
  [switch]$ConfirmOkay   # explicit opt-in for Enter / Y / N
)

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

if (-not $ConfirmOkay) {
  $norm = $Keys.ToUpperInvariant()
  if ($norm -match '\{(ENTER|RETURN)\}' -or $norm -match '^[YN]$') {
    throw "Refused: '$Keys' is a confirmation key. Pass -ConfirmOkay only for an explicitly approved dialog."
  }
}

$sig = @"
using System;
using System.Runtime.InteropServices;
public class DT2 {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr hWnd, IntPtr hdcBlt, uint nFlags);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr hWnd);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr hWnd);
  [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr hWnd);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr hWnd, IntPtr pid);
  [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
  [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool f);
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
  [DllImport("user32.dll")] public static extern void SwitchToThisWindow(IntPtr hWnd, bool altTab);
  [DllImport("user32.dll")] public static extern IntPtr SetFocus(IntPtr hWnd);
}
"@
if (-not ("DT2" -as [type])) { Add-Type -TypeDefinition $sig }
[void][DT2]::SetProcessDPIAware()

$proc = Get-Process -Id $ProcessId -ErrorAction Stop
$h = $proc.MainWindowHandle
if ($h -eq [IntPtr]::Zero -or -not [DT2]::IsWindow($h)) { throw "No valid main window for PID $ProcessId" }

function Activate {
  if ([DT2]::IsIconic($h)) { [void][DT2]::ShowWindow($h, 9) }
  for ($i=0; $i -lt 6; $i++) {
    if ([DT2]::GetForegroundWindow() -eq $h) { return $true }
    [DT2]::keybd_event(0x12,0,0,[UIntPtr]::Zero); [DT2]::keybd_event(0x12,0,2,[UIntPtr]::Zero)
    $fg = [DT2]::GetForegroundWindow()
    $ft = [DT2]::GetWindowThreadProcessId($fg, [IntPtr]::Zero)
    $ct = [DT2]::GetCurrentThreadId()
    [void][DT2]::AttachThreadInput($ft, $ct, $true)
    [void][DT2]::BringWindowToTop($h)
    [void][DT2]::SetForegroundWindow($h)
    [void][DT2]::SwitchToThisWindow($h, $true)
    [void][DT2]::SetFocus($h)
    [void][DT2]::AttachThreadInput($ft, $ct, $false)
    Start-Sleep -Milliseconds 200
  }
  return ([DT2]::GetForegroundWindow() -eq $h)
}

if (-not (Activate)) { throw "ABORT: TallyPrime could not be made foreground. No keys sent." }
Start-Sleep -Milliseconds 250
if ([DT2]::GetForegroundWindow() -ne $h) { throw "ABORT: focus lost before send. No keys sent." }

[System.Windows.Forms.SendKeys]::SendWait($Keys)
$fgAfter = [DT2]::GetForegroundWindow()
Start-Sleep -Milliseconds $WaitMs

$r = New-Object DT2+RECT
[void][DT2]::GetWindowRect($h, [ref]$r)
$w = $r.Right - $r.Left; $ht = $r.Bottom - $r.Top
$bmp = New-Object System.Drawing.Bitmap $w, $ht, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$hdc = $g.GetHdc(); $ok = [DT2]::PrintWindow($h, $hdc, [uint32]2); $g.ReleaseHdc($hdc); $g.Dispose()
$full = [System.IO.Path]::GetFullPath($OutFile)
$dir = [System.IO.Path]::GetDirectoryName($full)
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
$bmp.Save($full, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()

[pscustomobject]@{
  Keys = $Keys
  SentToForeground = ($fgAfter -eq $h)
  OutFile = $full
  Size = "$w x $ht"
  PrintWindowOk = $ok
} | Format-List | Out-String -Width 200
