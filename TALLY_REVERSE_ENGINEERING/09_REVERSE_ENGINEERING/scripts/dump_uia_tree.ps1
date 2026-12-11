# dump_uia_tree.ps1 - read-only UI Automation tree dump of a running window (no input sent)
param(
  [int]$ProcessId = 760,
  [int]$MaxDepth = 12,
  [int]$MaxNodes = 4000,
  [string]$OutJson = ""
)

Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes

$root = [System.Windows.Automation.AutomationElement]::RootElement
$cond = New-Object System.Windows.Automation.PropertyCondition(
  [System.Windows.Automation.AutomationElement]::ProcessIdProperty, $ProcessId)
$windows = $root.FindAll([System.Windows.Automation.TreeScope]::Children, $cond)

if ($windows.Count -eq 0) { Write-Output "NO_UIA_WINDOWS_FOR_PID $ProcessId"; exit 0 }

$nodes = New-Object System.Collections.ArrayList
$walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker

function Visit([System.Windows.Automation.AutomationElement]$el, [int]$depth) {
  if ($null -eq $el -or $nodes.Count -ge $MaxNodes -or $depth -gt $MaxDepth) { return }
  $name = ""; $ctl = ""; $aid = ""; $cls = ""; $rect = ""
  try { $name = $el.Current.Name } catch {}
  try { $ctl = $el.Current.ControlType.ProgrammaticName } catch {}
  try { $aid = $el.Current.AutomationId } catch {}
  try { $cls = $el.Current.ClassName } catch {}
  try { $b = $el.Current.BoundingRectangle; $rect = "$([int]$b.X),$([int]$b.Y),$([int]$b.Width),$([int]$b.Height)" } catch {}
  $null = $nodes.Add([pscustomobject]@{
    depth = $depth
    controlType = ($ctl -replace '^ControlType\.','')
    automationId = $aid
    className = $cls
    name = $name
    rect = $rect
  })
  $child = $walker.GetFirstChild($el)
  while ($null -ne $child) {
    Visit $child ($depth + 1)
    $child = $walker.GetNextSibling($child)
  }
}

foreach ($w in $windows) { Visit $w 0 }

if ($OutJson -ne "") {
  $full = [System.IO.Path]::GetFullPath($OutJson)
  $dir = [System.IO.Path]::GetDirectoryName($full)
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
  $nodes | ConvertTo-Json -Depth 5 | Set-Content -Path $full -Encoding UTF8
  Write-Output "WROTE $full nodes=$($nodes.Count)"
} else {
  $nodes | ForEach-Object {
    ("  " * $_.depth) + "[" + $_.controlType + "] name='" + $_.name + "' id='" + $_.automationId + "' cls='" + $_.className + "' rect=" + $_.rect
  }
}
