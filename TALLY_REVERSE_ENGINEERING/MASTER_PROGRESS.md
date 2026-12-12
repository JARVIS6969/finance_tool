# MASTER_PROGRESS — TallyPrime Reverse Engineering

**Project:** AI-powered Finance & Accounting Automation Platform — reference-system study
**Reference system:** TallyPrime (installed build identified below)
**Environment:** Windows 11 host, single company `ABC Trader`, Educational/licence-tagged build
**Method:** UI black-box observation (screens, menus, navigation, static install metadata). No database/API-level reverse engineering. No master/voucher mutation.
**Last updated:** 2026-12-12 (session 2)

---

## 1. System identification (read this first)

| Attribute | Value | Evidence |
|---|---|---|
| Window title | `TallyPrime Edit Log` | OS `Get-Process` / `EnumWindows` |
| Window class | `Ganeshji` (fully custom-drawn UI) | `EnumWindows` |
| In-app branding | `TallyPrime EDU` + `Edit Log` badge | `Screenshots/01_initial_state.png` |
| Executable | `C:\Program Files\TallyPrimeEditLog\tally.exe` (18,477,248 B) | filesystem |
| PE ProductName | `TallyPrime Edit Log` | PE version resource |
| PE ProductVersion / FileVersion | `1.1.7.2` | PE version resource |
| Company | `Tally Solutions Pvt. Ltd.` | PE version resource |
| Data path | `C:\Users\Public\TallyPrimeEditLog\data` | `tally.ini` → `Data=` |
| HTTP/ODBC port | `9000` LISTENING, owned by tally.exe PID 760 | `Get-NetTCPConnection` |
| Gateway server | `localhost:9999` (configured) | `tally.ini`, `tallygateway.ini` |

> ⚠️ **Version discrepancy [UNVERIFIED].** The brief states *TallyPrime 7.0*. The installed product self-identifies as **TallyPrime Edit Log 1.1.7.2** with **EDU** branding. The About dialog could not be captured in session 1. Treat "7.0" as unconfirmed until the About/Upgrade screen or vendor release notes are read.

---

## 2. Module status board

Legend: ✅ documented with screenshot evidence · 🟡 partially observed · ⬜ not yet explored · 🔒 blocked

| # | Module | Status | Evidence | Notes |
|---|---|---|---|---|
| 1 | Gateway of Tally (home) | ✅ | `01`, `91` | Full menu captured |
| 2 | Top command bar (9 menus) | ✅ | `50,52,54,56,60,62,64,66` | All menus enumerated |
| 3 | Go To / List of Reports | ✅ | `58` | Saved Views + Common Reports |
| 4 | Display More Reports | ✅ | `22` | 4 report families |
| 5 | Chart of Accounts / List of Masters | ✅ | `31` | 11 master types |
| 6 | Banking utility | ✅ | `04` | Reconciliation/Cheque/Other |
| 7 | Help & Settings | 🟡 | `50` | Flyouts not expanded |
| 8 | Company menu (F3/Alt+F3/Ctrl+F3) | ✅ | `52` | Includes Edit Log, Security, TallyVault |
| 9 | Data menu (Backup/Restore, Split) | ✅ | `54` | |
| 10 | Exchange (GST e-Way Bill, Banking) | ✅ | `56` | |
| 11 | Import / Export | ✅ | `60`, `62` | File-based data exchange |
| 12 | Share (Email/WhatsApp) | ✅ | `64` | |
| 13 | Print / Invoice Templates | ✅ | `66` | |
| 14 | Ledger masters + opening balances | ⬜ | — | Next module |
| 15 | Groups & subgroups | ⬜ | — | |
| 16 | Voucher entry (24 voucher types discovered) | ⬜ | `Evidence/013` | Requires approval for creation |
| 17 | Inventory (stock groups/items/godowns/batches) | ⬜ | — | |
| 18 | GST configuration & transactions | ⬜ | — | Menu presence only |
| 19 | Financial reports (BS/P&L/TB/Day Book) | ⬜ | — | Menu presence only |
| 20 | Banking / reconciliation detail | ⬜ | — | Sub-menu only |
| 21 | Payroll | 🟡 | `Evidence/013` | `Payroll` + `Attendance` voucher types exist; no payroll menu observed |
| 22 | Cost centres / budgets | ⬜ | — | Budgets/Scenarios in master list |
| 23 | Security & access control | ⬜ | — | Menu presence only |
| 24 | Data store & integration surface | 🟡 | §5 | File layout + ports observed |

---

## 3. Observed company state (baseline snapshot)

| Field | Value |
|---|---|
| Company name | `ABC Trader` |
| Period | `1-Apr-26` → `31-Mar-27` |
| Current date (in-app) | `Friday, 31-Jul-2026` (session 2; movable working date — see A05) |
| Date of last entry | `31-Jul-26` |
| Company flags | `(e) (Schedule Backup)` |
| Status bar | `(e) Data exceptions exist` |
| Companies loaded | 1 |
| Voucher types | 24 (observed, session 2) |
| Reserved groups | 28 (15 primary + 13 sub-groups) |
| Ledgers | 26 (incl. Input/Output CGST + SGST) |
| Stock items | 5 (IT peripherals) |
| Godowns | 1 (`Main Location`) |

> The in-app date read `1-Apr-2026`, then `2-Apr-2026` (session 1), then `31-Jul-2026` = `DATE OF LAST ENTRY` (session 2). Most likely a **movable working date**, not the host clock (2026-12-12) — see `09_REVERSE_ENGINEERING/Unverified_Assumptions.md` A05.
>
> Master counts above come from the read-only HTTP export (`09_REVERSE_ENGINEERING/Evidence/`), not from screen transcription. Some exports (`List of Units`, `Trial Balance`, `Balance Sheet`) timed out and are still pending.

---

## 4. Blockers & risks

| ID | Blocker | Impact | Workaround / decision |
|---|---|---|---|
| B1 | REA native-UI tools (`observe_native_ui`, `capture_native_ui_scenario`) are **macOS-only** (`unsupported_host`) | No accessibility tree, no REA screenshots | Custom PowerShell capture harness (`09_…/scripts/`), documented in `Limitations.md` |
| B2 | Tally exposes **1 UIA node** only (custom-drawn `Ganeshji` window) | No semantic element tree, no reliable text extraction | Visual OCR by the agent + verified mouse clicks at captured coordinates |
| B3 | Keyboard hotkeys inconsistent (`g` ignored, `k` worked) | Slower navigation | Mouse clicks with `WindowFromPoint` verification |
| B4 | `ESC` on Gateway raises `Quit?` dialog; `ESC`/`Q` semantics vary by screen | Risk of accidental exit | Keystroke guard + immediate screenshot review; `n` used to cancel |
| B5 | No approval yet for transaction creation | Voucher modules cannot be verified end-to-end | Awaiting user approval for a sandbox company |
| B6 | About dialog not captured | Version claim unverified | Retry in session 2 (F1 → ABout, double-activate) |

---

## 5. Technical facts captured (install & runtime)

```
C:\Program Files\TallyPrimeEditLog\
  tally.exe              18,477,248 B   main application
  tallyres.dat           55,588,864 B   resource/definition blob
  tallyapp.dat           12,781,256 B   application definitions
  tallywin.dat            2,692,504 B   window/UI definitions
  tallycfg.tsf              585,702 B   configuration
  tally.imp / tally.ini                  import & workstation config
  capsules\              ~59.7 MB       4 files (modular capability packs)
  tallygatewayserver.exe  4,259,008 B
  tallyscheduler.exe      5,595,328 B
  tallymigrationtool.exe 21,545,664 B

C:\Users\Public\TallyPrimeEditLog\data\100000\   (25 files, company data store)
  Company.1800  Index.1800  Manager.1800  TranMgr.1800  ExtMngr.1800
  Aggr.1800  CmpSave.1800  CmpNotification.1800  CmpSchMetaData.1800
  LinkMgr.1800  SecTran.1800  StatStatus.1800  VchStatus.1800  AddlCmp.1800
  TACCESS.TSF  TCMPSCH*.TSF  TEXCL.TSF  TINTMSG.TSF  TMESSAGE.TSF
  TSTATE.TSF  TUPDATE.TSF
```

**Interpretation [INFERRED]:** masters (`Manager.1800`), transactions (`TranMgr.1800`), voucher status (`VchStatus.1800`), indexes (`Index.1800`), aggregates (`Aggr.1800`), links (`LinkMgr.1800`), security (`SecTran.1800`, `TACCESS.TSF`), messages/state (`TMESSAGE.TSF`, `TSTATE.TSF`). File format is proprietary and was **not** parsed.

**Integration surface [OBSERVED]:** `tally.ini` enables `Enable ODBC Server=Yes`, port `9000` is listening on tally.exe, `User TDL=Yes`, `Tally Gateway Server=localhost:9999`, `Client Server=None`.

---

## 6. Unverified assumptions (short list — full register in `09_REVERSE_ENGINEERING/Unverified_Assumptions.md`)

- A01 Installed build is `1.1.7.2 TallyPrime Edit Log`, **not confirmed** to be "7.0".
- A02 "Educational" edition limits are assumed but not tested.
- A03 `(e)` is read as an exception marker, not an edition tag.
- A05 The Gateway "current date" is a movable working date (observed 1-Apr → 2-Apr → 31-Jul-2026).
- A09 Click coordinates are **not** stable across sessions (window opened 1728×972 in session 1, 1920×1080 in session 2).
- A15 Dr/Cr sign convention of XML `OPENINGBALANCE` is unconfirmed (test data appears inverted).
- A18 **Refuted:** the build exposes **24** voucher types (incl. Payroll, Attendance, Sales/Purchase Order, Job Work, Memorandum), not the 12 listed in the brief.
- A31 Payroll and order **voucher types exist**; cost centres / interest remain unobserved. "Not in the menu" ≠ "not in the product".
- A25 GST registration for `ABC Trader` is unconfirmed.
- A31b Cost centres, categories and interest calculation remain unobserved in this company (no menu surface, no exported masters).

---

## 7. Next recommended action

1. **Resolve the version** — capture `F1 → About`; record the exact release line (blocker Q1).
2. **Capture F11 Company Features read-only** — explains payroll, cost centres, interest, orders and GST gaps in one step (blocker Q2). *Do not change toggles.*
3. **Enumerate masters from the UI** — the *names* are already known from export (`013` voucher types, `011` groups, `012` ledgers); what is missing is the **field-level detail** (ledger parent/opening balance, voucher numbering series, stock item unit/valuation). Open read-only **Alter** views and capture them (blocker Q3).
4. **Capture the five financial reports** (Balance Sheet, P&L, Trial Balance, Day Book, Stock Summary) and record columns/filters.
5. **Approve a sandbox company** for controlled voucher posting — the only way Q4 (validation, posting, cancellation, edit log) can move from `[UNVERIFIED]` to `[OBSERVED]`.
6. Re-verify the HTTP/XML gateway after restart — the export worker wedged in session 2; restart recovers it.

---

## 8. Session log

| Session | Date | Scope | Outcome |
|---|---|---|---|
| 1 | 2026-12-11 | Initial reconnaissance: gateway, 9 top menus, Go To, Display More Reports, Chart of Accounts, Banking, install/data layout | Docs scaffolded, 20 screenshots, control harness built |
| 2 | 2026-12-12 | Relaunch + observation-channel hardening; **09_REVERSE_ENGINEERING completed** (assumption register + 7 workflow diagrams) | OCR harness (`ocr_screen.ps1`), read-only HTTP export verified, 38 open assumptions registered |

---

## 9. Documentation coverage (file-level)

| Folder | Required by brief | Present | Status |
|---|---|---|---|
| `01_PRODUCT_OVERVIEW` | 3 | 3 | ✅ complete |
| `02_ACCOUNTING` | 4 | 0 | ⬜ pending |
| `03_TRANSACTIONS` | 7 | 0 | ⬜ pending |
| `04_INVENTORY` | 4 | 0 | ⬜ pending |
| `05_TAXATION` | 3 | 0 | ⬜ pending |
| `06_REPORTING` | 4 | 0 | ⬜ pending |
| `07_OTHER_MODULES` | 5 | 0 | ⬜ pending |
| `08_TECHNICAL_ANALYSIS` | 6 | 0 | ⬜ pending |
| `09_REVERSE_ENGINEERING` | 3 + Screenshots + Diagrams | 3 + Screenshots + 8 | ✅ complete (`Observations`, `Limitations`, `Unverified_Assumptions`; `Workflow_Diagrams/` README + 7 diagrams; `Evidence/` README + 7 files) |
| `10_REQUIREMENTS` | 5 | 0 | ⬜ pending |
| Root | `MASTER_PROGRESS.md` | 1 | ✅ maintained |

**Session-2 evidence additions**

- `Screenshots/100_relaunch_state.png`, `101_after_export.png`, `102_post_restart.png` (Licence/EDU screen), `103_after_edu_continue.png`
- `09_REVERSE_ENGINEERING/scripts/ocr_screen.ps1` (Windows OCR, returns text + bounding boxes)
- `09_REVERSE_ENGINEERING/scripts/tally_export.ps1` (read-only Export Data helper)
- `09_REVERSE_ENGINEERING/Evidence/` — 6 read-only exports (companies, groups, ledgers, voucher types, stock items, godowns) + `README.md` + sanitized groups copy
- `09_REVERSE_ENGINEERING/Workflow_Diagrams/` — README + 7 diagrams; all 9 Mermaid blocks validated with `mermaid@11` (`ALL MERMAID BLOCKS PARSE`)

**Session-2 findings that change the requirements baseline**

1. **24 voucher types**, not 12 — includes Payroll, Attendance, Sales/Purchase Order, Job Work In/Out, Reversing Journal, Memorandum, Material In/Out, Rejections In/Out, Delivery/Receipt Note, Physical Stock, Stock Journal.
2. **28 reserved groups / 15 primaries** — classification is driven by a group tree with a `\u0004 Primary` sentinel, not by four fixed accounting types.
3. **GST posture is partial** — CGST/SGST input/output ledgers exist; **no IGST ledger**, so inter-state support is not demonstrated.
4. **Tally's exported "XML" is not well-formed** (raw `0x03` separators) — integration must sanitize.
5. **Company is likely a trading business** — 5 IT-peripheral stock items, 1 godown `Main Location`.
6. **`F1 → About` still unopened** → build identity remains the top evidence gap.

