# Product Overview — TallyPrime (ABC Trader installation)

> Evidence labels: **[OBSERVED]** = verified on screen / OS / binary metadata in this environment. **[INFERRED]** = reasoned from observations. **[UNVERIFIED]** = not confirmed. **[EXTERNAL]** = general product knowledge, not verified here.

## 1. Feature Description

TallyPrime is a Windows desktop accounting and business-management product from Tally Solutions Pvt. Ltd. The installation under study is a single-user, locally-installed build whose UI is entirely custom-drawn (window class `Ganeshji`), keyboard-driven, and data-driven from `*.dat` definition blobs plus `capsules`.

**[OBSERVED]** Installed artifacts:

| Artifact | Size | Role (inferred) |
|---|---|---|
| `tally.exe` | 18.5 MB | main executable, owns UI + port 9000 |
| `tallyres.dat` | 55.6 MB | resources / definitions |
| `tallyapp.dat` | 12.8 MB | application (form/report) definitions |
| `tallywin.dat` | 2.7 MB | window definitions |
| `tallycfg.tsf` | 586 KB | configuration store |
| `capsules\` | 59.7 MB / 4 files | modular capability packs |
| `tallygatewayserver.exe` | 4.3 MB | gateway/API service |
| `tallyscheduler.exe` | 5.6 MB | scheduled backup/automation |
| `tallymigrationtool.exe` | 21.5 MB | data migration from Tally.ERP 9 |

## 2. Business Purpose

Provide SMBs with a single system for: financial accounting (double-entry), inventory, GST compliance, banking, reporting, and data exchange — with an interface optimised for high-speed keyboard data entry rather than mouse navigation.

## 3. Navigation Path

Application launch → **Gateway of Tally** (home screen) → top command bar (9 menus) + a context menu of modules + a right-hand action rail.

## 4. User Workflow (entry point)

1. Launch `tally.exe`; the company `ABC Trader` auto-loads (`Default Companies=Yes` in `tally.ini`).
2. Gateway displays period, current date, company list, and the module menu.
3. User picks a module (Masters / Transactions / Utilities / Reports) or a top-bar command.
4. `ESC` walks back one level; `Q` on the Gateway raises the Quit confirmation.

**[OBSERVED]** Gateway layout (`Screenshots/01_initial_state.png`, `91_quit_cancelled.png`):

- Header: TallyPrime EDU logo, `Edit Log` badge, global search **"Find details entered in masters and transactions (Alt+F)"**, window controls.
- Command bar: `K: Company` · `Y: Data` · `Z: Exchange` · `G: Go To` · `O: Import` · `E: Export` · `M: Share` · `P: Print` · `F1: Help`.
- Left panel: `CURRENT PERIOD`, `CURRENT DATE`, company table (`NAME OF COMPANY`, `DATE OF LAST ENTRY`).
- Right rail: `F2: Date`, `F3: Company` (context-sensitive; elsewhere it shows `F2: Period`, `F3: Select Company`).
- Centre menu: MASTERS (Create, Alter, CHart of Accounts), TRANSACTIONS (Vouchers, Day BooK), UTILITIES (BaNking), REPORTS (Balance Sheet, Profit & Loss A/c, Stock Summary, Ratio Analysis, Display More Reports, DashBoard), Quit.
- Status bar: `1 (e) Data exceptions exist`.

Hotkeys are rendered by capitalising/underlining one letter inside the label (e.g. `CHart of Accounts` → `H`, `Day BooK` → `K`, `BaNking` → `N`).

## 5. Input Fields (global chrome)

| Field | Location | Observed behaviour |
|---|---|---|
| Global search | top centre, `Alt+F` | free-text over masters & transactions |
| Period | left panel (read-only display) | `1-Apr-26 → 31-Mar-27` |
| Current date | left panel | changed from 1-Apr to 2-Apr during session |
| Company selector | `F3: Company` / `Alt+F3` | single company loaded |

## 6. Mandatory Fields
Not applicable at Gateway level. **[UNVERIFIED]** for downstream forms.

## 7. Optional Fields
Global search, company selection, date change.

## 8. Validation Rules
**[OBSERVED]** `ESC` at Gateway triggers `Quit? Yes or No` — a confirmation guard against accidental exit. `Q` does the same. Navigation keys do not mutate data.

## 9. Accounting Impact
None from Gateway navigation (read-only observation). Changing the Gateway date changes the *working date* for subsequent entries — **[INFERRED]**, not exercised.

## 10. Data Dependencies
Company data store under `C:\Users\Public\TallyPrimeEditLog\data\<id>\`; configuration from `tally.ini` / `tallycfg.tsf`.

## 11. Related Modules
All modules are reached from this screen (see `Module_Hierarchy.md`).

## 12. Generated Reports
Dashboard, Balance Sheet, P&L, Stock Summary, Ratio Analysis (direct), plus the full catalogue behind `Display More Reports` and `Go To`.

## 13. Import/Export Support
`O: Import` and `E: Export` (masters, transactions, GST returns, bank statement, configuration). `Enable ODBC Server=Yes`, port 9000.

## 14. Observed Limitations
- Custom-drawn UI: **no accessibility tree** (single UIA node), so screen-scraping needs OCR/visual models.
- Keyboard accelerators are inconsistent between screens when driven programmatically.
- Status bar already reports `Data exceptions exist` in the sample company — reports may be affected.

## 15. Screenshots and Evidence
`09_REVERSE_ENGINEERING/Screenshots/01_initial_state.png`, `91_quit_cancelled.png`, `04_postkey_n.png` (Banking), `22_display_more_reports.png`, `31_chart_of_accounts.png`, `58_goto_menu.png`, `50/52/54/56/60/62/64/66`.
REA PE resource Evidence: `ev_849740f52cb9edd808f89894cf2967396e1583df523645c6e323537fcce5140b` (tally.exe inventory).

## 16. Potential Implementation Approach for Our Platform
- Model Tally's **Gateway as a role-aware home dashboard**, not as a menu: expose "what needs doing" (exceptions, period status, pending reconciliations) instead of a static list.
- Keep Tally's **keyboard-first data entry** guarantees (function-key contracts) because they are a genuine productivity moat; replicate the *contracts* (`F2` date, `F3` company, `F11` features, `Alt+F` search) in our UI.
- Do not replicate the single-window, self-drawn canvas. Use a web UI with a semantic accessibility tree and an API-first data layer; Tally's opacity is precisely the gap our platform can exploit.
