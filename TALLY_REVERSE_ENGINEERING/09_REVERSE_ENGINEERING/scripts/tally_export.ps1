# tally_export.ps1 - READ-ONLY export of Tally data through the documented HTTP/XML gateway.
# Sends only TALLYREQUEST="Export Data" (never Import Data / Execute / Alter).
# Evidence is written as .xml files so it can be diffed, searched and cited.
param(
  [string]$BaseUrl = "http://localhost:9000",
  [string]$Company = "ABC Trader",
  [string]$OutDir = "D:\Project\Tally\REATally\finance_tool\TALLY_REVERSE_ENGINEERING\09_REVERSE_ENGINEERING\Evidence",
  [string]$FromDate = "20260401",
  [string]$ToDate = "20270331"
)

$ErrorActionPreference = "Stop"
if (-not (Test-Path $OutDir)) { New-Item -ItemType Directory -Force -Path $OutDir | Out-Null }

function Export-Tally {
  param([string]$Name, [string]$ReportName, [hashtable]$Extra = @{})
  $sv = "<SVCURRENTCOMPANY>$Company</SVCURRENTCOMPANY><SVFROMDATE>$FromDate</SVFROMDATE><SVTODATE>$ToDate</SVTODATE>"
  foreach ($k in $Extra.Keys) { $sv += "<$k>$($Extra[$k])</$k>" }
  $body = @"
<ENVELOPE>
 <HEADER><VERSION>1</VERSION><TALLYREQUEST>Export Data</TALLYREQUEST></HEADER>
 <BODY><EXPORTDATA><REQUESTDESC><REPORTNAME>$ReportName</REPORTNAME><STATICVARIABLES>$sv</STATICVARIABLES></REQUESTDESC></EXPORTDATA></BODY>
</ENVELOPE>
"@
  try {
    $r = Invoke-WebRequest -Uri $BaseUrl -Method Post -Body $body -ContentType "text/xml" -TimeoutSec 60 -UseBasicParsing
    $p = Join-Path $OutDir "$Name.xml"
    [System.IO.File]::WriteAllText($p, $r.Content, [System.Text.Encoding]::UTF8)
    $status = if ($r.Content -match '<STATUS>(-?\d+)</STATUS>') { $Matches[1] } else { "?" }
    "{0,-28} bytes={1,-8} status={2}  {3}" -f $Name, $r.Content.Length, $status, $p
  } catch {
    "{0,-28} ERROR {1}" -f $Name, $_.Exception.Message
  }
}

$queries = @(
  @{ n = "010_companies";       r = "List of Companies" },
  @{ n = "011_groups";          r = "List of Groups" },
  @{ n = "012_ledgers";         r = "List of Ledgers" },
  @{ n = "013_voucher_types";   r = "List of Voucher Types" },
  @{ n = "014_currencies";      r = "List of Currencies" },
  @{ n = "015_stock_groups";    r = "List of Stock Groups" },
  @{ n = "016_stock_categories";r = "List of Stock Categories" },
  @{ n = "017_stock_items";     r = "List of Stock Items" },
  @{ n = "018_units";           r = "List of Units" },
  @{ n = "019_godowns";         r = "List of Godowns" },
  @{ n = "020_cost_centres";    r = "List of Cost Centres" },
  @{ n = "021_cost_categories"; r = "List of Cost Categories" },
  @{ n = "022_budgets";         r = "List of Budgets" },
  @{ n = "023_trial_balance";   r = "Trial Balance" },
  @{ n = "024_balance_sheet";   r = "Balance Sheet" },
  @{ n = "025_profit_loss";     r = "Profit & Loss A/c" },
  @{ n = "026_day_book";        r = "Day Book" },
  @{ n = "027_stock_summary";   r = "Stock Summary" },
  @{ n = "028_ratio_analysis";  r = "Ratio Analysis" },
  @{ n = "029_statistics";      r = "Statistics" },
  @{ n = "030_voucher_register";r = "Voucher Register" },
  @{ n = "031_ledger_vouchers"; r = "Ledger Vouchers" },
  @{ n = "032_cash_flow";       r = "Cash Flow" },
  @{ n = "033_funds_flow";      r = "Funds Flow" }
)

foreach ($q in $queries) { Export-Tally -Name $q.n -ReportName $q.r }
