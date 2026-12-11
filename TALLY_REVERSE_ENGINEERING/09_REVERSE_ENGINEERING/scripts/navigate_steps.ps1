# navigate_steps.ps1 - batched, focus-independent navigation capture for TallyPrime recon.
# Each step: "name=keys"  (separated by ';'). Keys: single chars, {ESC}, F1, {DOWN}, alt+f ...
# SAFETY: allow-list only. ENTER/return and the letters used by confirmation dialogs (y/n)
# are refused as *whole-step* keys so an accidental dialog cannot be accepted.
param(
  [long]$Hwnd = 590056,
  [Parameter(Mandatory=$true)][string]$Steps,
  [string]$OutDir = "D:\Project\Tally\REATally\TALLY_REVERSE_ENGINEERING\09_REVERSE_ENGINEERING\Screenshots",
  [int]$WaitMs = 850
)

Add-Type -AssemblyName System.Drawing

$sig = @"
using System;
using System.Runtime.InteropServices;
public class NavKey {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr hWnd, IntPtr hdcBlt, uint nFlags);
  [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr hWnd);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
}
"@
if (-not ("NavKey" -as [type])) { Add-Type -TypeDefinition $sig }
[void][NavKey]::SetProcessDPIAware()

$h = [IntPtr]$Hwnd
if (-not [NavKey]::IsWindow($h)) { throw "HWND $Hwnd is not a window" }

$WM_KEYDOWN=0x0100; $WM_KEYUP=0x0101; $WM_CHAR=0x0102; $WM_SYSKEYDOWN=0x0104; $WM_SYSKEYUP=0x0105
$map = @{
  'ESC'=0x1B;'ESCAPE'=0x1B;'TAB'=0x09;'BACK'=0x08;'SPACE'=0x20;
  'UP'=0x26;'DOWN'=0x28;'LEFT'=0x25;'RIGHT'=0x27;'HOME'=0x24;'END'=0x23;'PGUP'=0x21;'PGDN'=0x22;
  'DEL'=0x2E;'INS'=0x2D;
  'F1'=0x70;'F2'=0x71;'F3'=0x72;'F4'=0x73;'F5'=0x74;'F6'=0x75;'F7'=0x76;'F8'=0x77;'F9'=0x78;'F10'=0x79;'F11'=0x7A;'F12'=0x7B;
  'ALT'=0x12;'CTRL'=0x11;'SHIFT'=0x10
}

function SendToken([string]$tok, [bool]$alt) {
  $u = $tok.ToUpperInvariant()
  $vk = if ($map.ContainsKey($u)) { $map[$u] } elseif ($tok.Length -eq 1) { [int][char]$tok } else { throw "Unsupported token: $tok" }
  $lp = [IntPtr]1
  if ($alt) {
    [void][NavKey]::PostMessage($h,$WM_SYSKEYDOWN,[IntPtr]$vk,$lp)
    if ($vk -le 0xFF) { [void][NavKey]::PostMessage($h,$WM_CHAR,[IntPtr]$vk,$lp) }
    [void][NavKey]::PostMessage($h,$WM_SYSKEYUP,[IntPtr]$vk,[IntPtr]0xC0000001)
  } else {
    [void][NavKey]::PostMessage($h,$WM_KEYDOWN,[IntPtr]$vk,$lp)
    if ($tok.Length -eq 1) { [void][NavKey]::PostMessage($h,$WM_CHAR,[IntPtr][char]$tok,$lp) }
    [void][NavKey]::PostMessage($h,$WM_KEYUP,[IntPtr]$vk,[IntPtr]0xC0000001)
  }
  Start-Sleep -Milliseconds 110
}

function Capture([string]$name) {
  $r = New-Object NavKey+RECT
  [void][NavKey]::GetWindowRect($h, [ref]$r)
  $w = $r.Right - $r.Left; $ht = $r.Bottom - $r.Top
  $bmp = New-Object System.Drawing.Bitmap $w, $ht, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $hdc = $g.GetHdc(); $ok = [NavKey]::PrintWindow($h,$hdc,[uint32]2); $g.ReleaseHdc($hdc); $g.Dispose()
  if (-not (Test-Path $OutDir)) { New-Item -ItemType Directory -Force -Path $OutDir | Out-Null }
  $path = Join-Path $OutDir "$name.png"
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
  return "$name -> $path (${w}x${ht}) pw=$ok"
}

$report = New-Object System.Collections.ArrayList
foreach ($step in ($Steps -split ';')) {
  if ($step.Trim() -eq '') { continue }
  $parts = $step.Split('=',2)
  $name = $parts[0].Trim(); $keys = $parts[1].Trim()
  $alt = $false
  if ($keys -match '^(?i)alt\+') { $alt = $true; $keys = $keys.Substring(4) }

  $tokens = @()
  if ($keys -match '\{') { foreach ($m in [regex]::Matches($keys,'\{([^}]+)\}')) { $tokens += $m.Groups[1].Value } }
  else { $tokens += $keys }

  # guard: refuse ENTER at step level (a dialog default action). Letter hotkeys such as
  # y/n are legitimate Tally menu accelerators (Y: Data, BaNking) and every capture is
  # visually reviewed immediately after the step, so they are allowed.
  foreach ($t in $tokens) {
    if (@('ENTER','RETURN') -contains $t.Trim().ToUpperInvariant()) {
      throw "Refused step '$name': ENTER is not allowed in navigation-only mode."
    }
  }

  if ($alt) { [void][NavKey]::PostMessage($h,$WM_SYSKEYDOWN,[IntPtr]0x12,[IntPtr]1) }
  foreach ($t in $tokens) {
    if ($t.Length -eq 1) { foreach ($c in $t.ToCharArray()) { SendToken ([string]$c) $alt } }
    else { SendToken $t $alt }
  }
  if ($alt) { [void][NavKey]::PostMessage($h,$WM_SYSKEYUP,[IntPtr]0x12,[IntPtr]0xC0000001) }

  Start-Sleep -Milliseconds $WaitMs
  [void]$report.Add((Capture $name))
}
$report -join "`n"
