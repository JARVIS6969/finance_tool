# Observations — Session 1 (2026-12-11)

Chronological, evidence-linked observations. Tags: **[OBSERVED]**, **[INFERRED]**, **[UNVERIFIED]**.

## O-01 Product identity

| Observation | Evidence |
|---|---|
| **[OBSERVED]** Process `tally` PID 760, main window HWND 590056, class `Ganeshji`, title `TallyPrime Edit Log` | `EnumWindows`, `Get-Process` |
| **[OBSERVED]** In-app branding: `TallyPrime` wordmark with `EDU` superscript, plus an `Edit Log` label beside it | `01_initial_state.png` |
| **[OBSERVED]** PE metadata: ProductName `TallyPrime Edit Log`, ProductVersion `1.1.7.2`, FileVersion `1.1.7.2`, Company `Tally Solutions Pvt. Ltd.` | `(Get-Item tally.exe).VersionInfo` |
| **[OUTSTANDING]** The brief's "TallyPrime 7.0" is not evidenced by any captured screen. | — |

## O-02 UI technology

| Observation | Evidence |
|---|---|
| **[OBSERVED]** The entire application is one top-level window (`Ganeshji`); menus, modal dialogs (`Quit?`), lists and reports are all painted inside it. No child windows exist for screens. | `EnumWindows` during Quit dialog: only 1 visible window |
| **[OBSERVED]** UI Automation exposes **1 node** for the whole app. Tally implements neither MSAA nor UIA providers. | `01_initial_uia.json` (nodes=1) |
| **[INFERRED]** The UI is rendered by a custom engine from `tallywin.dat` / `tallyapp.dat` definitions (TDL), not from Win32 controls. | file sizes + absence of child HWNDs |
| **[OBSERVED]** Rendering is resolution-scaled: at 125% DPI a DPI-unaware caller sees 1382×778 while the physical window is 1728×972. | two `GetWindowRect` measurements |

## O-03 Gateway content

- **[OBSERVED]** Period `1-Apr-26 → 31-Mar-27`; current date `Wednesday, 1-Apr-2026` at session start, `Thursday, 2-Apr-2026` later; last entry `31-Jul-26`; company `ABC Trader`; tag `(e) (Schedule Backup)`; status `(e) Data exceptions exist`.
- **[OBSERVED]** Gateway module menu contains exactly: Masters (Create, Alter, CHart of Accounts), Transactions (Vouchers, Day BooK), Utilities (BaNking), Reports (Balance Sheet, Profit & Loss A/c, Stock Summary, Ratio Analysis, Display More Reports, DashBoard), Quit.
- **[OBSERVED]** Right rail is *contextual*: `F2: Period` + `F3: Select Company` on first render, `F2: Date` + `F3: Company` afterwards and on sub-screens.

## O-04 Navigation behaviour

| Action | Result | Evidence |
|---|---|---|
| `ESC` on Gateway | `Quit? Yes or No` dialog | `02`, `12` |
| `n` on Quit dialog | cancels, returns to Gateway | `91` |
| `ESC` on List of Masters | returns to Gateway | `40` |
| `ESC` on a dropdown menu | closes the menu | `84` |
| `Q` on Gateway | `Quit?` dialog | `41` |
| Mouse click on Gateway item | activates it immediately | `22`, `31` |
| `g` keystroke on Gateway | **did not** open Go To (mouse click did) | `11` vs `58` |
| `k` keystroke | opened Company menu once, then later moved cursor | `15` |

**[INFERRED]** Keyboard handling depends on Tally's internal focus/cursor state machine; letters act as accelerators only when the right "control" owns focus, otherwise they move the menu cursor. Programmatic keystrokes are therefore unreliable; **mouse clicks on labelled items are the dependable channel**.

## O-05 Screen inventory captured

20 screencaps, all in `09_REVERSE_ENGINEERING/Screenshots/`. Highlights:

| File | Screen |
|---|---|
| `01_initial_state.png` | Gateway of Tally, full |
| `04_postkey_n.png` | Banking sub-menu |
| `22_display_more_reports.png` | Display More Reports catalogue |
| `31_chart_of_accounts.png` | Chart of Accounts → List of Masters |
| `41_q_on_list_screen.png` | Quit? confirmation dialog |
| `50_help_menu.png` | F1 Help menu |
| `52_company_menu.png` | K: Company menu |
| `54_data_menu.png` | Y: Data menu |
| `56_exchange_menu.png` | Z: Exchange menu |
| `58_goto_menu.png` | G: Go To → List of Reports |
| `60_import_menu.png` | O: Import menu |
| `62_export_menu.png` | E: Export menu |
| `64_share_menu.png` | M: Share menu |
| `66_print_menu.png` | P: Print menu |
| `91_quit_cancelled.png` | Gateway restored after experiment (baseline) |

## O-06 Data & runtime surface

- **[OBSERVED]** `tally.ini` → `Data=C:\Users\Public\TallyPrimeEditLog\data`, `Enable ODBC Server=Yes`, `Client Server=None`, `ServerPort=9000`, `User TDL=Yes`, `Tally Gateway Server=localhost:9999`, `MigrationTallyPrimePort=9009`, `MigrationToolPort=9509`, `IncrementalBackupBufferLimit=1024`.
- **[OBSERVED]** TCP **9000** listening, owned by tally.exe (PID 760). 9999 not listening at capture time.
- **[OBSERVED]** Company data store is `data\100000\` with **25 files**, mix of `.1800` (binary stores) and `.TSF` (state/config tables).
- **[OBSERVED]** `logs\` and `appdata\` and `capsules\` folders exist; `capsules` holds 4 files totalling 59.7 MB.

## O-07 Feature hints found in menu text

| Hint | Meaning [INFERRED] |
|---|---|
| `Edit Log` (Company menu) and `Edit Log Summary` (Exception reports) | This build records edit history for vouchers — audit trail is a product feature. |
| `Analysis & Verification` | Built-in data-integrity/analysis engine. |
| `All Exceptions` (Data menu) + `(e) Data exceptions exist` | Tally surfaces data-quality exceptions as first-class objects. |
| `IMS Inward Supplies` | Invoice Management System integration (GST). |
| `Outstanding MSME Bills` | MSMED Act compliance report. |
| `TDLs & AddOns`, `User TDL=Yes` | The product is extensible via TDL scripts. |
| `Browser Access`, `Remote Access`, `TallyPrime Cloud Access` | Web/remote access layer exists. |
| `WhatsApp` sharing | Voucher/report delivery channel. |

## O-08 Anomalies

1. **[UNRESOLVED]** Gateway current date moved 1-Apr-2026 → 2-Apr-2026 during the session with no date-change action performed. Host clock is 2026-12-11. Possibly Tally's "current date" defaults to the day after the last voucher date and was refreshed by a screen re-entry.
2. **[OBSERVED]** First `ESC` experiment produced the Quit dialog unexpectedly early (expected a no-op), showing that `ESC` is *never* a safe "no-op" on the Gateway.
3. **[OBSERVED]** A synthetic `n` keystroke leaked to the foreground editor (VS Code) because focus was stolen between the foreground check and `SendKeys`. Fixed by switching to `PrintWindow` capture + guarded clicks. **Lesson: never trust a single foreground check before sending input.**
4. **[OBSERVED]** `F1 → ABout` did not open on two attempts (menu closed instead). Likely requires the menu item to be hovered before the click, or a double-click.

## O-09 Session 2 — observation channel hardening (2026-12-12)

### O-09.1 Application relaunch and licence state

| Observation | Evidence |
|---|---|
| **[OBSERVED]** After a clean relaunch (PID 14024, HWND 459248) Tally opened on a **Licence screen**, not the Gateway: `Unable to access the configured Tally Gateway Server (localhost:9999). Select one of the following options.` with `Activate / New License`, `Continue In Educational Mode`, `Use License From Network`, `Reactivate Existing License`. | `Screenshots/102_post_restart.png` (OCR) |
| **[OBSERVED]** Choosing `Continue In Educational Mode` loads the company and returns to the Gateway with the same period, company and status bar. | `Screenshots/103_after_edu_continue.png` (OCR) |
| **[OBSERVED]** This confirms the build runs in **Educational Mode** and that the Gateway Server (`:9999`) was not running — the app degrades to EDU rather than failing. | OCR + `tallygateway.ini` |

**Safety:** only the `Continue In Educational Mode` option was chosen. No activation, no licence entry, no configuration change.

### O-09.2 Window geometry changed

| Session | Window client size | Consequence |
|---|---|---|
| 1 | 1728 × 972 | route table in `Navigation_Map.md` |
| 2 | 1920 × 1080 | Gateway items moved (Balance Sheet y≈664 vs 613) |

**[OBSERVED]** Hard-coded coordinates are **not** portable across launches. Future capture plans must derive coordinates from OCR bounding boxes or re-survey on each launch.

### O-09.3 OCR channel

- **[OBSERVED]** Windows built-in OCR (`Windows.Media.Ocr`, en-US) reads the Tally canvas reliably enough to locate elements and return bounding boxes.
- **[OBSERVED]** Character-level errors occur: `Day 800K` (Day BooK), `Fl: Help` (F1: Help), `Profit & Loss Alc` (A/c), `DashbOard`, `p: pnnt`. Labels in documentation therefore come from visually verified screenshots, not OCR text.
- **Tool:** `scripts/ocr_screen.ps1` (upscales 2×, outputs `x,y,w,h  text`).

### O-09.4 Read-only HTTP/XML export verified

| Observation | Evidence |
|---|---|
| **[OBSERVED]** `POST http://localhost:9000` with `Export Data` / `Collection` / `List of Companies` returns `STATUS 1` and `<COMPANY NAME="ABC Trader">`. | `Evidence/010_companies.xml` |
| **[OBSERVED]** 24 voucher types returned. | `Evidence/013_voucher_types.xml` |
| **[OBSERVED]** 28 reserved groups returned with `PARENT` and `PRIMARYGRPPARENT`. | `Evidence/011_groups.xml` |
| **[OBSERVED]** 26 ledgers returned, including `Input CGST`, `Input SGST`, `Output CGST`, `Output SGST`. | `Evidence/012_ledgers.xml` |
| **[OBSERVED]** 5 stock items (`Keyboard`, `Laptop`, `Monitor`, `USB Hub`, `Wireless Mouse`) and 1 godown (`Main Location`). | `Evidence/017`, `019` |
| **[OBSERVED]** `List of Units`, `Trial Balance`, `Balance Sheet` requests **timed out**; the export worker then wedged until the app was restarted. | session log |
| **[OBSERVED]** Collections return **minimal fields** (names, and for groups the parent) — not balances or full master detail. | `Evidence/012` shows `LEDGER` with only names |

**Safety:** every request used `TALLYREQUEST=Export Data`. No `Import Data`, `Execute`, ODBC write, or direct file parsing was performed.

### O-09.5 Master inventory discovered (new)

| Master | Count | Names |
|---|---|---|
| Voucher types | 24 | Contra, Payment, Receipt, Journal, Sales, Purchase, Credit Note, Debit Note, Delivery Note, Receipt Note, Stock Journal, Physical Stock, Rejections In/Out, Material In/Out, Sales Order, Purchase Order, Job Work In/Out Order, Reversing Journal, Memorandum, Payroll, Attendance |
| Reserved groups | 28 | 15 primary + 13 sub-groups (see `Unverified_Assumptions.md` A14) |
| Ledgers | 26 | incl. `Cash`, `Current Bank`, `Sales`, `Purchase`, `Input/Output CGST`, `Input/Output SGST`, `Profit & Loss A/c`, `AT Customer 01–03`, `AT Supplier 01–03` |
| Stock items | 5 | IT peripherals |
| Godowns | 1 | `Main Location` |

**[INFERRED]** `ABC Trader` is an IT-peripherals trading company with an intra-state CGST/SGST posture (no IGST ledger).

### O-09.6 Gateway state after relaunch

- **[OBSERVED]** Period `1-Apr-26 to 31-Mar-27`; company `ABC Trader`; `(e) (Schedule Backup)`; status `(e) Data exceptions exist`.
- **[OBSERVED]** `CURRENT DATE` = `Friday, 31-Jul-2026` (matches `DATE OF LAST ENTRY 31-Jul-26`), **not** the host clock (2026-12-12). This supports the working-date interpretation in `Unverified_Assumptions.md` A05.
- **[OBSERVED]** Right rail after relaunch: `F2: Date`, `F3: Company` (session 1 showed `F2: Period`, `F3: Select Company` on first render).

### O-09.7 Export payload structure (new)

- **[OBSERVED]** Every collection export is wrapped in `<ENVELOPE><HEADER><STATUS>1</STATUS></HEADER><BODY><DESC>…` and repeats a `CMPINFO` block listing **every master family with count `0`** (COMPANY, GROUP, LEDGER, COSTCENTRE, BUDGET, TAXCLASSIFICATION, …). The counts are **not** the real counts — `GROUP` still reads `0` while 28 groups are returned. Do not trust `CMPINFO`.
- **[OBSERVED]** `List of Groups` contains **raw control characters**. `PARENTSTRUCTURE` is `0x03 Bank Accounts 0x03 0x03 Current Assets 0x03`, i.e. `0x03` is Tally's list separator and a doubled `0x03 0x03` separates path segments. The file **fails strict XML parsing**; a sanitized copy is kept as `Evidence/011_groups_sanitized.xml`.
- **[OBSERVED]** Field-level detail is minimal: `LEDGER` and `STOCKITEM` return only the name; `GROUP` additionally returns `PARENT`/`PRIMARYGRPPARENT`/`ISREVENUE`. So the gateway is a **discovery** channel, not a data-extraction channel, for masters.
- **[INFERRED]** Tally's "XML" is a serialisation of internal objects, not a spec-compliant document model. Our integration layer must be tolerant and must never infer schema from one sample.


