# MASTER_PROGRESS — TallyPrime Reverse Engineering

**Project:** AI-powered Finance & Accounting Automation Platform — reference-system study
**Reference system:** TallyPrime (installed build identified below)
**Environment:** Windows 11 host, single company `ABC Trader`, Educational/licence-tagged build
**Method:** UI black-box observation (screens, menus, navigation, static install metadata). No database/API-level reverse engineering. No master/voucher mutation.
**Last updated:** 2026-12-11 (session 1)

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
| 16 | Voucher entry (all 12 types) | ⬜ | — | Requires approval for creation |
| 17 | Inventory (stock groups/items/godowns/batches) | ⬜ | — | |
| 18 | GST configuration & transactions | ⬜ | — | Menu presence only |
| 19 | Financial reports (BS/P&L/TB/Day Book) | ⬜ | — | Menu presence only |
| 20 | Banking / reconciliation detail | ⬜ | — | Sub-menu only |
| 21 | Payroll | ⬜ | — | Not visible in this company's menu |
| 22 | Cost centres / budgets | ⬜ | — | Budgets/Scenarios in master list |
| 23 | Security & access control | ⬜ | — | Menu presence only |
| 24 | Data store & integration surface | 🟡 | §5 | File layout + ports observed |

---

## 3. Observed company state (baseline snapshot)

| Field | Value |
|---|---|
| Company name | `ABC Trader` |
| Period | `1-Apr-26` → `31-Mar-27` |
| Current date (in-app) | `Thursday, 2-Apr-2026` |
| Date of last entry | `31-Jul-26` |
| Company flags | `(e) (Schedule Backup)` |
| Status bar | `(e) Data exceptions exist` |
| Companies loaded | 1 |

> The in-app date advanced from `1-Apr-2026` to `2-Apr-2026` during session 1 (cause not established — see `09_REVERSE_ENGINEERING/Unverified_Assumptions.md` §A1). Host clock is unrelated (2026-12-11).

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

## 6. Unverified assumptions (short list — see detail file)

- A1 In-app Gateway date advanced by itself during navigation.
- A2 `(e)` prefixes denote an *error/exception* state rather than an edition marker.
- A3 "Educational" mode imposes voucher/date limits (not observed).
- A4 Payroll is absent because the feature is disabled at company level.
- A5 Mouse coordinates are stable across sessions (window not resized).

---

## 7. Next recommended action

1. **Approve a sandbox company** (`RE_CONSULTING`) for controlled voucher creation — required before transaction modules can be documented honestly. *(Blocked pending user approval.)*
2. Capture **F1 → About** and **F1 → Settings** flyouts; resolve the version question (task #7).
3. Capture **Ledger list + Ledger creation form** (read-only "Alter" view of an existing ledger) → `02_ACCOUNTING/Ledger_Management.md`.
4. Capture **Balance Sheet / P&L / Trial Balance / Day Book** for `ABC Trader` and record the exact column sets and drill-down labels → `06_REPORTING/*`.
5. Capture **Voucher Type list** (Chart of Accounts → Voucher Types) — this is a read-only way to enumerate all 12+ voucher classes *without* creating transactions. **Highest value / lowest risk next step.**

---

## 8. Session log

| Session | Date | Scope | Outcome |
|---|---|---|---|
| 1 | 2026-12-11 | Initial reconnaissance: gateway, 9 top menus, Go To, Display More Reports, Chart of Accounts, Banking, install/data layout | Docs scaffolded, 20 screenshots, control harness built |
