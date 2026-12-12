# Unverified Assumptions Register

> This file is the project's **assumption ledger**. Every statement in the documentation that is not directly evidenced here is either listed below or explicitly tagged `[UNVERIFIED]` / `[INFERRED]` in place.
>
> **Rule:** an assumption may only move to *Confirmed* or *Refuted* when a screenshot, an exported payload, or a documented external source is cited. "It is probably like Tally.ERP 9" is **not** evidence.

**Last updated:** 2026-12-12 (session 2)

## Status legend

| Status | Meaning |
|---|---|
| 🔴 Open | Not tested; documentation must treat it as uncertain |
| 🟡 Partially tested | Some evidence exists but does not settle the question |
| 🟢 Confirmed | Directly evidenced (screenshot / export / file metadata) |
| ⚫ Refuted | Directly contradicted by evidence |
| 🔵 Resolved by method change | Question became moot because a better observation channel was adopted |

---

## A. Product identity and environment

### A01 — The product is "TallyPrime 7.0" 🔴 Open
- **Claim under test:** the installed product is TallyPrime **7.0**.
- **Evidence against:** PE `ProductVersion` / `FileVersion` = **1.1.7.2**; `ProductName` = `TallyPrime Edit Log`; window title = `TallyPrime Edit Log`; splash and Gateway branding = `TallyPrime EDU` + `Edit Log` badge. *(Session 1, `Screenshots/01_initial_state.png`, `100_relaunch_state.png`, PE version resource.)*
- **Why it matters:** every version-specific behaviour claim inherits this uncertainty; 7.0-specific features may be absent or renamed.
- **How to settle:** open `F1 → ABout` (and `Upgrade`) and transcribe the release line; cross-check the official release notes `[EXTERNAL]`.
- **Current handling:** all docs describe the **installed build** and mark "7.0" as unconfirmed.

### A02 — "Educational Edition" imposes functional limits 🔴 Open
- **Claim:** EDU mode caps voucher counts, blocks some features, or watermarks output.
- **Evidence:** `EDU` superscript in the logo (`01_initial_state.png`); no limit message has been observed.
- **Why it matters:** absence of a module in this company may be an *edition* limit rather than a design decision.
- **How to settle:** F1 → About; attempt a feature that is normally licence-gated in a sandbox company; check for watermark on Print/Export.
- **Current handling:** module docs say "not observed in this build/company", never "does not exist".

### A03 — `(e)` is an error/exception state marker 🔴 Open
- **Claim:** the `(e)` shown next to `ABC Trader`, next to the status bar text, and in `1 (e) Data exceptions exist` is the exception indicator, not an edition marker.
- **Evidence:** `(e) Data exceptions exist` in the status bar (`100_relaunch_state.png`); `(e) (Schedule Backup)` beside the company name; `All Exceptions` exists in `Y: Data` (`54_data_menu.png`).
- **Why it matters:** if `(e)` meant "educational", the "data exceptions" reading of the status bar would be wrong.
- **How to settle:** open `Y: Data → All Exceptions` and see whether the count matches `1`.
- **Current handling:** treated as exception indicator `[INFERRED]`; status-bar semantics recorded as `[OBSERVED text]`.

### A04 — Company name is exactly `ABC Trader` 🟢 Confirmed
- **Evidence:** Gateway company table (`100_relaunch_state.png`); HTTP export returns `COMPANY NAME="ABC Trader"` (session 2, `Evidence/010_companies.xml`).
- **Note:** this is **not** the `ABC Traders Pvt. Ltd.` of the provided dummy test suite; they are different datasets. Do not conflate them.

### A05 — The in-app "current date" is a movable working date 🔴 Open
- **Observation:** the Gateway `CURRENT DATE` read `Wednesday, 1-Apr-2026` at session-1 start, `Thursday, 2-Apr-2026` later, and `Friday, 31-Jul-2026` immediately after the session-2 relaunch. Host clock was 2026-12-11/12 throughout.
- **Two competing explanations:**
  1. Tally shows a **working date** seeded from the last voucher date and movable with `F2: Date`.
  2. The field is refreshed by screen re-entry and reflects something else (period start, last entry, system offset).
- **Why it matters:** the working date defaults every new voucher's date; documentation of "date of entry" would be wrong if we assume system date.
- **How to settle:** press `F2`, change the date to a known value, enter a report, return to Gateway, and observe persistence across restarts. (Read-only; `F2` does not post a voucher.)
- **Current handling:** recorded as an anomaly; **never** cite the current date as evidence of "today".

### A06 — Financial period is fixed at `1-Apr-26 → 31-Mar-27` 🟢 Confirmed
- **Evidence:** Gateway left panel (`100_relaunch_state.png`); `SVFROMDATE`/`SVTODATE` accepted by the export gateway for the same range.
- **Caveat:** the *displayed* period can be narrowed per report with `F2: Period`; the company's books still begin 1-Apr-26 `[INFERRED from period label + no earlier vouchers observed]`.

---

## B. UI technology and observation method

### A07 — Tally exposes no accessibility tree 🟢 Confirmed
- **Evidence:** `Screenshots/01_initial_uia.json` contains exactly **1 node**; window class `Ganeshji`; no child HWNDs for menus/dialogs.
- **Consequence:** no semantic selectors, no reliable automation IDs; OCR + coordinate clicks are the only channels available on this host.

### A08 — REA native-UI tools are unavailable because the host is Windows 🟢 Confirmed (tool limitation, not product)
- **Evidence:** `observe_native_ui` → `unsupported_host`, "Native macOS utilities require macOS."
- **Important:** this says nothing about Tally; it is an REA platform constraint. Do not record it as a product limitation.

### A09 — Pixel coordinates are stable for automation 🔴 Open
- **Observation:** session 1 window was **1728×972**; the session-2 relaunch opened at **1920×1080**. Gateway item coordinates therefore moved (e.g. `Balance Sheet` y≈664 at 1920 wide vs y≈613 at 1728 wide).
- **Why it matters:** the route table in `01_PRODUCT_OVERVIEW/Navigation_Map.md` is resolution-specific.
- **How to settle:** capture window size on every session start and derive coordinates from OCR bounding boxes rather than hard-coded pixels.
- **Current handling:** `Navigation_Map.md` coordinates are marked session-1 specific; session-2 OCR coordinates are recorded per capture.

### A10 — OCR transcription is accurate enough for evidence 🟡 Partially tested
- **Observation:** Windows OCR (en-US, 2× upscale) correctly read most labels but produced recognisable errors: `Day 800K` (Day BooK), `Fl: Help` (F1: Help), `p: print` (P: Print), `Profit & Loss Alc` (A/c), `I F3` (F3), `I-Apr-26` (1-Apr-26), `DashbOard` (DashBoard).
- **Rule adopted:** OCR text may be used to *locate* an element and to corroborate a screenshot already transcribed visually in session 1, but **verbatim labels in the docs come from the visually verified captures**, not from OCR alone.
- **Why it matters:** a mis-OCR'd label would become a false "observed" fact.

### A11 — The window renders correctly via `PrintWindow` 🟢 Confirmed
- **Evidence:** every capture from `PrintWindow(PW_RENDERFULLCONTENT)` shows the Tally canvas; files are non-blank and differ per screen.
- **Caveat:** transient tooltips, hover highlights and caret state may not be rendered.

### A12 — A read-only HTTP/XML export channel exists on port 9000 🟢 Confirmed (session 2)
- **Evidence:** `POST http://localhost:9000` with `<TALLYREQUEST>Export Data</TALLYREQUEST><TYPE>Collection</TYPE><ID>List of Companies</ID>` returns `STATUS 1` with `<COMPANY NAME="ABC Trader">`; `List of Ledgers`, `List of Groups`, `List of Voucher Types`, `List of Stock Items`, `List of Godowns` also return data.
- **Scope limit:** this is **export only**. No `Import Data`, no `Execute`, no ODBC write, no file parsing was performed; the gateway is a documented integration surface, not a security bypass.
- **Why it matters:** gives exact, searchable field names and values (`OPENINGBALANCE`, `PARENT`, `TAXCLASSIFICATION`, …) that screenshots cannot provide.
- **Caveat:** some report requests (`List of Units`, `Trial Balance`, `Balance Sheet`) **timed out** on this host; report content may need UI capture instead.

### A13 — The company data store is the `*.1800` / `*.TSF` set 🟢 Confirmed (layout only)
- **Evidence:** `C:\Users\Public\TallyPrimeEditLog\data\100000\` holds 25 files: `Company.1800`, `Index.1800`, `Manager.1800`, `TranMgr.1800`, `VchStatus.1800`, `TACCESS.TSF`, …
- **Not confirmed:** what each file contains, its record format, or its encryption. File names are suggestive only.

---

## C. Accounting model

### A14 — Groups form a reserved hierarchy plus user sub-groups 🟢 Confirmed (session 2)
- **Observed:** `List of Groups` export returns **28 reserved groups**, each with `<PARENT>` and `<PRIMARYGRPPARENT>`.
- **Rule discovered:** primary groups carry `PARENT = 0x04 Primary` (a sentinel, rendered as `\u0004 Primary`). Everything else is a sub-group of a primary group.

| Sub-group | Parent (primary) |
|---|---|
| Bank Accounts, Cash-in-Hand, Deposits (Asset), Loans & Advances (Asset), Stock-in-Hand, Sundry Debtors | Current Assets |
| Duties & Taxes, Provisions, Sundry Creditors | Current Liabilities |
| Reserves & Surplus | Capital Account |
| Secured Loans, Unsecured Loans, Bank OD A/c | Loans (Liability) |

- **Primary groups observed (15):** Branch / Divisions · Capital Account · Current Assets · Current Liabilities · Direct Expenses · Direct Incomes · Fixed Assets · Indirect Expenses · Indirect Incomes · Investments · Loans (Liability) · Misc. Expenses (ASSET) · Purchase Accounts · Sales Accounts · Suspense A/c.
- **Correction to earlier assumption:** Tally does **not** expose four top-level "Assets/Liabilities/Income/Expenses" nodes; it exposes **15 reserved primary groups**. The balance-sheet nature is a property of each primary group `[INFERRED from group names and P&L/BS behaviour]`.
- **Still open:** whether the reserved set is fixed per edition, whether reserved groups can be renamed, and the depth limit for user sub-groups.
- **Evidence:** `Evidence/011_groups.xml`.

### A15 — Debit/credit sign convention in XML `OPENINGBALANCE` 🔴 Open
- **Observation in provided dataset:** `Cash` has `OPENINGBALANCE = -25000` but the companion CSV says `25000 Dr`; `Opening Creditors` has `+30000` and CSV says `30000 Cr`.
- **Two readings:** (a) negative = Debit in this XML dialect; (b) the dataset's sign convention is inverted relative to Tally.
- **Why it matters:** importing or exporting opening balances with the wrong sign silently flips every balance.
- **How to settle:** export one ledger with a known balance via the HTTP gateway and compare the sign with the on-screen Dr/Cr.
- **Current handling:** `[UNVERIFIED]`; docs describe balances as "Dr/Cr as displayed", never infer sign from the test data.

### A16 — Ledger deletion is prevented once vouchers exist 🟡 Partially tested
- **Claim:** Tally refuses to delete a ledger used in a voucher.
- **Evidence:** none yet (deliberately not tested — deletion is destructive).
- **Why it matters:** referential integrity rule for our schema.
- **How to settle:** requires an approved sandbox company and a disposable ledger; must be approved by the user first.
- **Current handling:** stated as `[UNVERIFIED]` business rule.

### A17 — Opening balances are stored on the ledger master 🟢 Confirmed (schema level)
- **Evidence:** the provided import XML places `<OPENINGBALANCE>` inside `<LEDGER>` `[EXTERNAL — project test data]`; the Chart of Accounts list has no separate "opening balance" master.
- **Still open:** whether Tally splits opening balances into a separate "Opening Balance" voucher internally for audit (Tally traditionally does). `[UNVERIFIED]`.

---

## D. Transactions

### A18 — "Exactly twelve voucher classes" ⚫ Refuted (session 2)
- **Brief claim:** twelve classes (Contra, Payment, Receipt, Journal, Sales, Purchase, Credit Note, Debit Note, Delivery Note, Receipt Note, Stock Journal, Physical Stock).
- **Observed:** `List of Voucher Types` returns **24** voucher types for `ABC Trader`:

| # | Voucher type | Family |
|---|---|---|
| 1 | Contra | accounting |
| 2 | Payment | accounting |
| 3 | Receipt | accounting |
| 4 | Journal | accounting |
| 5 | Sales | accounting + inventory |
| 6 | Purchase | accounting + inventory |
| 7 | Credit Note | accounting + inventory |
| 8 | Debit Note | accounting + inventory |
| 9 | Delivery Note | inventory |
| 10 | Receipt Note | inventory |
| 11 | Stock Journal | inventory |
| 12 | Physical Stock | inventory |
| 13 | Rejections In | inventory |
| 14 | Rejections Out | inventory |
| 15 | Material In | inventory |
| 16 | Material Out | inventory |
| 17 | Sales Order | order |
| 18 | Purchase Order | order |
| 19 | Job Work In Order | order / job work |
| 20 | Job Work Out Order | order / job work |
| 21 | Reversing Journal | special |
| 22 | Memorandum | non-accounting |
| 23 | Payroll | payroll |
| 24 | Attendance | payroll |

- **Consequences:**
  1. The transaction documentation must cover **24** types, not 12; the brief's list is a subset.
  2. **Payroll is enabled at voucher level**, even though no Payroll menu was visible on the Gateway → the "payroll is gated" assumption (A31) is wrong at least in part.
  3. Order and job-work voucher types exist, so `07_OTHER_MODULES` must document them.
  4. `Memorandum` is a **non-accounting** voucher (memo) — a category the brief does not mention.
- **Still open:** which of the 24 are *enabled for entry* (a voucher-type master can exist while being inactive) and their numbering series.
- **Evidence:** `Evidence/013_voucher_types.xml`.

### A18b — Which voucher type is used by default ⚪ Not applicable
- Superseded by A18; retained as a note that the Gateway's `Vouchers` item opens a **picker**, not a fixed form `[INFERRED]`.

### A19 — Voucher numbering is per voucher type and configurable 🔴 Open
- **Claim:** each voucher type has its own numbering series (manual/automatic), and the number can be prefixed/suffixed.
- **Evidence:** `VOUCHERNUMBERSERIES` appears in the gateway's master inventory `[OBSERVED — gateway capability list]`; no numbering screen has been opened.
- **How to settle:** open a voucher type in Alter mode (read-only) and transcribe the numbering section.

### A20 — A voucher can be altered but not silently deleted 🟡 Partially tested
- **Claim:** posted vouchers are editable; deletion is either blocked or recorded, and the `Edit Log` build records the change.
- **Evidence:** `Edit Log` in the `K: Company` menu and `Edit Log Summary` under Exception reports (`52_company_menu.png`, `22_display_more_reports.png`).
- **Not confirmed:** whether the log is mandatory, what it records, and whether deletion is allowed at all.
- **How to settle:** requires approval to create a disposable voucher in a sandbox company.

### A21 — Voucher posting is double-entry with inventory side-effects 🟢 Confirmed (concept) / 🟡 Partially (behaviour)
- **Evidence:** the provided dataset's vouchers are balanced ledger entries `[EXTERNAL — project test data]`; `Stock Summary` is a first-class report; the Gateway separates accounting (`Balance Sheet`, `P&L`) from inventory (`Stock Summary`).
- **Not confirmed:** how inventory values hit the P&L (cost of goods sold mechanism), and how GST splits post to tax ledgers — needs an observed sales/purchase voucher.

---

## E. Inventory

### A22 — Stock items and godowns exist; classification rules still unverified 🟡 Partially tested
- **Observed:** `List of Stock Items` returns **5 items**: `Keyboard`, `Laptop`, `Monitor`, `USB Hub`, `Wireless Mouse`. `List of Godowns` returns **1 godown**: `Main Location`.
- **Observed:** the minimal collection returns only names, so **group, category, unit, valuation and reorder fields were not returned**; the item form must be opened read-only to capture them.
- **Still open:** whether group/category/unit are mandatory, the default unit, and whether stock groups/categories are in use (the collection returned items regardless).
- **Evidence:** `Evidence/017_stock_items.xml`, `Evidence/019_godowns.xml`.

### A22b — Stock item count matches a computer-peripherals trading business 🟡 Inferred
- **Observation:** the five items are IT peripherals, consistent with `ABC Trader`'s sales/purchase ledgers and the `(e) (Schedule Backup)` company. This supports reading the company as a **trading** business, which affects which reports matter most.
- **Not proof** of business type; no company profile screen was opened.

### A23 — Batch and serial tracking are feature-gated 🔴 Open
- **Claim:** batch-wise details and serial numbers only appear when enabled in F11 / stock-item configuration.
- **Evidence:** no batch/serial field observed because no stock item form was opened.
- **How to settle:** open an existing stock item in Alter mode (read-only) and inspect the tabs; then F11.

### A24 — Valuation methods are a per-item choice 🔴 Open
- **Claim:** Tally supports FIFO, average cost, standard cost, and last purchase/others.
- **Evidence:** none observed in this build. `[EXTERNAL]` general product knowledge only.
- **How to settle:** stock item Alter screen → valuation section; `Stock Valuation` report.

---

## F. GST

### A25 — GST registration status 🟡 Partially tested
- **Observed:** the company already has GST tax ledgers: `Input CGST`, `Input SGST`, `Output CGST`, `Output SGST` (`Evidence/012_ledgers.xml`). **No IGST ledger exists** in the 26-ledger list.
- **What that proves:** a GST *accounting* posture exists (tax ledgers created). It does **not** prove the company is registered for GST returns.
- **What it suggests [INFERRED]:** the ledger set is consistent with **intra-state only** transactions (CGST+SGST split, no IGST), i.e. Maharashtra-to-Maharashtra.
- **Still open:** GSTIN, registration type (regular/composition), effective date, HSN/SAC setup, whether returns are enabled.
- **How to settle:** `Z: Exchange → All GST Options` and `Display More Reports → StatutOry Reports` (read-only).
- **Caution:** the demo/test dataset also ships CGST/SGST ledgers and explicitly warns they are "accounting simulations" — so ledger presence alone is weak evidence of statutory readiness. Do not over-read it.

### A26 — Tax ledgers are ordinary ledgers 🟢 Confirmed (existence) / 🟡 (classification)
- **Observed:** `Input CGST`, `Input SGST`, `Output CGST`, `Output SGST` are entries in the same ledger collection as `Cash`, `Sales`, `Office Rent`.
- **Not confirmed:** their parent group and tax properties (the minimal collection omits `PARENT`). `Duties & Taxes` exists as a reserved group (`Evidence/011_groups.xml`), so it is the expected parent.
- **Implication:** tax is not a separate subsystem in the ledger; it is a normal ledger with a tax role attached. Our schema should model **ledger + tax role**, not a special tax table.
- **Still open:** how Tally maps these ledgers to return line items (the `GSTCLASSIFICATION` master is advertised by the gateway).

### A27 — e-Way Bill and IMS are online services 🔴 Open
- **Claim:** `Send for e-Way Bill` and `IMS Inward Supplies` require connectivity/credentials and cannot be exercised offline.
- **Evidence:** menu items exist (`56_exchange_menu.png`, `58_goto_menu.png`); `CO nnect` / `Disconnect` under Company, `Logout Session` under Share.
- **Current handling:** documented as services, not executed.

---

## G. Reporting

### A28 — `Go To` is a report registry with parameterised "Saved Views" 🟢 Confirmed (structure)
- **Evidence:** `58_goto_menu.png` lists `SAVED VIEWS` (e.g. `Bills Payable - GST`, `Sales Dashboard`, `Outstanding MSME Bills`) and `COMMON REPORTS` (Balance Sheet, P&L, Cash/Bank Book, Day Book, Ledger Vouchers, Ledger Vouchers - GST, …).
- **Still open:** whether saved views are user-editable and whether they are TDL-defined.

### A29 — Report figures are affected by data exceptions 🟡 Partially tested
- **Claim:** the status bar's `Data exceptions exist` means at least one voucher/master violates a consistency rule, and reports may therefore not reconcile.
- **Evidence:** status text (`100_relaunch_state.png`); `All Exceptions`, `Analysis & Verification`, `EXception Reports`.
- **Why it matters:** any "Balance Sheet does not balance" observation in this company must be attributed to exceptions first, not to a Tally bug.
- **How to settle:** open `Y: Data → All Exceptions` and transcribe; do not "repair" anything.

### A30 — Report drill-down goes from summary → ledger → voucher 🟡 Partially tested
- **Claim:** activating a report line opens the underlying ledger/voucher set.
- **Evidence:** Tally's UI convention and the `Ledger Vouchers` report; not exercised here because drill-down can land on a voucher screen where an accidental key could alter data.
- **Current handling:** described as `[INFERRED]`; drill-down will be tested with a click-only, capture-each-step plan.

---

## H. Modules not visible in this company

### A31 — Payroll, orders, cost centres, interest: gating status mixed ⚫ Partly refuted (session 2)
- **Refuted:** `Payroll` **and** `Attendance` exist as voucher types, and `Sales Order`, `Purchase Order`, `Job Work In Order`, `Job Work Out Order` also exist (`Evidence/013_voucher_types.xml`). These modules are **not** gated at the voucher-type level.
- **Still open:** whether the *menus/reports* for payroll and orders are enabled for `ABC Trader`; they were not visible on the Gateway, which suggests a difference between "voucher type exists" and "module UI enabled".
- **Still open:** cost centres/categories did not appear in the List of Masters and no `COSTCENTRE` items were exported; interest calculation has no observed surface.
- **Why it matters:** module docs must distinguish three states — *voucher type exists*, *menu enabled*, *usable in this company*.
- **How to settle:** read F11 (no changes) and open `Chart of Accounts → Voucher Types` to see which types are active.
- **Current handling:** `07_OTHER_MODULES/Payroll.md` will document availability, not invent a workflow.

### A32 — Security/TallyVault is present but unexercised 🔴 Open
- **Evidence:** `SEcurity`, `TallyVault`, `ONline Access` in `52_company_menu.png`; `SecTran.1800`, `TACCESS.TSF` on disk.
- **Not confirmed:** whether a security control is active (asking would require attempting a login — out of scope and potentially locking the company).
- **Current handling:** documented structurally only; **no attempt to bypass**.

---

## I. Method / evidence-quality assumptions

### A33 — The provided dummy-company XML uses valid Tally import fields 🟡 Partially tested
- **Source:** `D:\Project\Tally\TallyPrime_7_Dummy_Company_Test_Suite` (project-supplied, synthetic).
- **What it gives us:** concrete element names (`LEDGER`, `PARENT`, `OPENINGBALANCE`, `VOUCHERTYPENAME`, `ALLLEDGERENTRIES.LIST`, `ISDEEMEDPOSITIVE`, …) and a realistic chart of accounts.
- **Caveat:** the suite's own README says it "has not been executed against your local TallyPrime installation"; validation covered XML well-formedness and arithmetic balance only.
- **Rule:** any field list sourced from it is tagged `[EXTERNAL — project test data]` and must be confirmed against an observed screen or a live export before being called `[OBSERVED]`.

### A34 — Absence of a feature in menus means it is disabled, not missing 🟢 Confirmed as a rule
- **Evidence:** `Disconnect` and `ProFile` are visibly greyed out (`52`, `50`), proving Tally renders unavailable actions rather than hiding all of them.
- **Consequence:** "not in the menu" is weak evidence; "greyed out" is strong evidence of gating.

### A35 — No company configuration has been changed 🟢 Confirmed (process control)
- **Evidence:** session 1 and 2 only navigated, captured, exported read-only data, and relaunched the app. No `F11`, no Create/Alter save, no Delete, no Import.
- **Caveat:** relaunching Tally may update runtime files (`CmpNotification.1800`, `TSTATE.TSF`) as a side-effect of normal startup; this is not a configuration change.

---

## J. Open questions that block doc completion

| # | Question | Blocks | Needs |
|---|---|---|---|
| Q1 | What exact release is installed? | Product_Overview, all "7.0" claims | `F1 → ABout` capture |
| Q2 | Which F11 features are ON for ABC Trader? | Inventory, GST, Cost Centres, Budgets, Payroll docs | read-only F11 capture |
| Q3 | What numbering series/defaults does each of the 24 voucher types use? | all of `03_TRANSACTIONS` | Voucher Types Alter capture (list already obtained) |
| Q4 | What does a posted sales/purchase voucher look like? | validation, posting, GST impact | **approval** for sandbox voucher creation |
| Q5 | Is GST registered for ABC Trader? | all of `05_TAXATION` | GST configuration screens |
| Q6 | What is the Dr/Cr sign of `OPENINGBALANCE`? | Opening_Balances, import design | one controlled export |
| Q7 | Are reports reconciling despite `(e)`? | Financial_Reports accuracy | Exceptions report |

---

## K. Change log

| Date | Change |
|---|---|
| 2026-12-11 | Register created with A01–A35 from session-1 recon |
| 2026-12-12 | A04, A06, A07, A11, A12, A13, A28, A34, A35 confirmed; A05, A10, A09 updated with session-2 evidence; Q1–Q7 added as blockers |
| 2026-12-12 | Session-2 exports: A14 confirmed (28 groups + parents); A18 refuted (24 voucher types incl. payroll/orders); A22 observed (5 items, 1 godown); A25/A26 revised (CGST/SGST ledgers exist, no IGST); A31 partly refuted |
