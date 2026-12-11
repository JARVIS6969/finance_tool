# post_key.ps1 - focus-independent key delivery to a TallyPrime window + z-order-independent capture.
# Uses PostMessage (WM_KEYDOWN/WM_CHAR/WM_KEYUP) directly to the target HWND, so keystrokes
# cannot leak to another application and no window is activated/moved.
# READ-ONLY NAVIGATION ONLY: the caller supplies navigation keys.
param(
  [long]$Hwnd = 590056,
  [Parameter(Mandatory=$true)][string]$Keys,   # e.g. "g", "{ESC}", "F1", "alt+f"
  [Parameter(Mandatory=$true)][string]$OutFile,
  [int]$WaitMs = 900
)

Add-Type -AssemblyName System.Drawing

$sig = @"
using System;
using System.Runtime.InteropServices;
public class PostKey {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr hWnd, IntPtr hdcBlt, uint nFlags);
  [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr hWnd);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern short GetAsyncKeyState(int vKey);
}
"@
if (-not ("PostKey" -as [type])) { Add-Type -TypeDefinition $sig }
[void][PostKey]::SetProcessDPIAware()

$h = [IntPtr]$Hwnd
if (-not [PostKey]::IsWindow($h)) { throw "HWND $Hwnd is not a window" }

$WM_KEYDOWN = 0x0100; $WM_KEYUP = 0x0101; $WM_CHAR = 0x0102; $WM_SYSKEYDOWN = 0x0104; $WM_SYSKEYUP = 0x0105

function VkFor([string]$name) {
  $map = @{
    'ESC'=0x1B; 'ESCAPE'=0x1B; 'ENTER'=0x0D; 'RETURN'=0x0D; 'TAB'=0x09; 'BACK'=0x08; 'SPACE'=0x20;
    'UP'=0x26; 'DOWN'=0x28; 'LEFT'=0x25; 'RIGHT'=0x27; 'HOME'=0x24; 'END'=0x23; 'PGUP'=0x21; 'PGDN'=0x22;
    'DEL'=0x2E; 'DELETE'=0x2E; 'INS'=0x2D; 'INSERT'=0x2D;
    'F1'=0x70;'F2'=0x71;'F3'=0x72;'F4'=0x73;'F5'=0x74;'F6'=0x75;'F7'=0x76;'F8'=0x77;'F9'=0x78;'F10'=0x79;'F11'=0x7A;'F12'=0x7B;
    'ALT'=0x12; 'CTRL'=0x11; 'SHIFT'=0x10
  }
  $u = $name.ToUpperInvariant()
  if ($map.ContainsKey($u)) { return $map[$u] }
  if ($u.Length -eq 1) { return [int][char]$u }
  throw "Unsupported key token: $name"
}

function SendKey([string]$tok, [bool]$alt) {
  $vk = VkFor $tok
  $scan = 0
  $lp = [IntPtr](1 -bor ($scan -shl 16))
  if ($alt) {
    [void][PostKey]::PostMessage($h, $WM_SYSKEYDOWN, [IntPtr]$vk, $lp)
    if ($vk -le 0xFF) { [void][PostKey]::PostMessage($h, $WM_CHAR, [IntPtr]$vk, $lp) }
    [void][PostKey]::PostMessage($h, $WM_SYSKEYUP, [IntPtr]$vk, [IntPtr](0xC0000001))
  } else {
    [void][PostKey]::PostMessage($h, $WM_KEYDOWN, [IntPtr]$vk, $lp)
    if ($vk -le 0xFF -and $tok.Length -eq 1) { [void][PostKey]::PostMessage($h, $WM_CHAR, [IntPtr][char]$tok, $lp) }
    [void][PostKey]::PostMessage($h, $WM_KEYUP, [IntPtr]$vk, [IntPtr](0xC0000001))
  }
  Start-Sleep -Milliseconds 120
}

# Parse "alt+f", "{ESC}", "g", "F1", "{DOWN}{DOWN}"
$alt = $false
$seq = $Keys
if ($seq -match '^(?i)alt\+') { $alt = $true; $seq = $seq.Substring(4) }

$tokens = @()
if ($seq -match '\{') {
  foreach ($m in [regex]::Matches($seq, '\{([^}]+)\}')) { $tokens += $m.Groups[1].Value }
} else {
  $tokens += $seq
}

$tokens = $tokens | Where-Object { $_ -ne '' }
if ($tokens.Count -eq 0) { throw "No key tokens parsed from '$Keys'" }

if ($alt) { [void][PostKey]::PostMessage($h, $WM_SYSKEYDOWN, [IntPtr]0x12, [IntPtr]1) }
foreach ($t in $tokens) {
  if ($t.Length -gt 1 -and -not ($t -match '^\d{2,}$')) {
    SendKey $t $alt
  } else {
    foreach ($c in $t.ToCharArray()) { SendKey ([string]$c) $alt }
  }
}
if ($alt) { [void][PostKey]::PostMessage($h, $WM_SYSKEYUP, [IntPtr]0x12, [IntPtr]0xC0000001) }

Start-Sleep -Milliseconds $WaitMs

$r = New-Object PostKey+RECT
[void][PostKey]::GetWindowRect($h, [ref]$r)
$width = $r.Right - $r.Left; $height = $r.Bottom - $r.Top
$bmp = New-Object System.Drawing.Bitmap $width, $height, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$hdc = $g.GetHdc()
$ok = [PostKey]::PrintWindow($h, $hdc, [uint32]2)
$g.ReleaseHdc($hdc)
$g.Dispose()
if (-not $ok) {
  $bmp.Dispose()
  throw "PrintWindow failed for HWND $Hwnd"
}

$full = [System.IO.Path]::GetFullPath($OutFile)
$dir = [System.IO.Path]::GetDirectoryName($full)
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
$bmp.Save($full, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()

[pscustomobject]@{ Keys=$Keys; Hwnd=$Hwnd; OutFile=$full; Size="$width x $height"; PrintWindow=$ok } | Format-List | Out-String -Width 200
