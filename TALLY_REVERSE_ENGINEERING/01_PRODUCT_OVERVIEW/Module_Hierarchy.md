# Module Hierarchy

> Built **only** from screens observed in session 1. Items marked ⬜ were not opened yet.

## 1. Top-level map

```mermaid
graph TD
    GW["Gateway of Tally"]

    GW --> M["MASTERS"]
    GW --> T["TRANSACTIONS"]
    GW --> U["UTILITIES"]
    GW --> R["REPORTS"]
    GW --> BAR["Command bar"]
    GW --> RAIL["Action rail"]

    M --> M1["Create"]
    M --> M2["Alter"]
    M --> M3["CHart of Accounts ▸ List of Masters"]

    T --> T1["Vouchers"]
    T --> T2["Day BooK"]

    U --> U1["BaNking"]

    R --> R1["Balance Sheet"]
    R --> R2["Profit & Loss A/c"]
    R --> R3["Stock Summary"]
    R --> R4["Ratio Analysis"]
    R --> R5["Display More Reports"]
    R --> R6["DashBoard"]

    BAR --> B1["K: Company"]
    BAR --> B2["Y: Data"]
    BAR --> B3["Z: Exchange"]
    BAR --> B4["G: Go To"]
    BAR --> B5["O: Import"]
    BAR --> B6["E: Export"]
    BAR --> B7["M: Share"]
    BAR --> B8["P: Print"]
    BAR --> B9["F1: Help"]

    RAIL --> A1["F2: Date / Period"]
    RAIL --> A2["F3: Company / Select Company"]
```

## 2. Masters (from Chart of Accounts → List of Masters) [OBSERVED]

`Screenshots/31_chart_of_accounts.png`

```
List of Masters
├── header actions: Change Company · Show Inactive
├── ACCOUNTING MASTERS
│   ├── Groups
│   ├── Ledgers              ← default selection
│   ├── Voucher Types
│   ├── Currencies
│   ├── Budgets
│   └── Scenarios
└── INVENTORY MASTERS
    ├── Stock Groups
    ├── Stock Items
    ├── Stock Categories
    ├── Units
    └── Godowns
Status bar: Q: Quit · A: Accept
```

> Note: **Cost Centres and Cost Categories do not appear** in the List of Masters. In Tally they are typically created from `Create → Master → Cost Centre` or enabled via `F11: Features`. **[UNVERIFIED]** — must be confirmed.

## 3. Reports [OBSERVED]

`Screenshots/22_display_more_reports.png`

```
Display More Reports
├── ACCOUNTING
│   ├── Trial Balance
│   ├── Day Book
│   ├── Cash Flow
│   ├── Funds Flow
│   ├── Account Books
│   └── Statements of Accounts
├── INVENTORY
│   ├── Inventory Books
│   └── StatEments of Inventory
├── STATUTORY
│   └── StatutOry Reports
└── EXCEPTION
    ├── EXception Reports
    ├── Analysis & Verification
    └── Edit Log Summary          ← Edit Log build specific
```

## 4. Go To — List of Reports [OBSERVED]

`Screenshots/58_goto_menu.png`

```
Go To → List of Reports
├── actions: Create Voucher · Create Master · Alter Master · Expand All · Show More
├── SAVED VIEWS (predefined)
│   ├── Bills Payable - GST
│   ├── Bills Payable - GST - Sundry Creditors
│   ├── Bills Payable - GST - Sundry Debtors
│   ├── Bills Receivable - GST
│   ├── Bills Receivable - GST - Sundry Creditors
│   ├── Bills Receivable - GST - Sundry Debtors
│   ├── Purchase Dashboard
│   ├── Sales Dashboard
│   ├── IMS Inward Supplies - Filed Invoices
│   ├── Ledger Vouchers - GST Details
│   └── Outstanding MSME Bills
└── COMMON REPORTS
    ├── Dashboard
    ├── Balance Sheet
    ├── Profit & Loss A/c
    ├── Cash/Bank Book
    ├── Day Book
    ├── Ledger Vouchers
    └── Ledger Vouchers - GST   … (19 items, scrollable)
```

**Insight [INFERRED]:** `Go To` is Tally's *report registry* — the same renderer serves named, parameterised report definitions ("Saved Views"). This is effectively Tally's equivalent of our report catalogue + saved filters, and it is the best read-only entry point for documenting report metadata.

## 5. Utilities → Banking [OBSERVED]

`Screenshots/04_postkey_n.png`

```
Banking
├── RECONCILIATION
│   ├── Banking Activities
│   └── Imported Bank Data
├── CHEQUE
│   ├── Cheque Printing
│   ├── Cheque Register
│   └── Post-dated Summary
└── OTHER REPORTS
    ├── Deposit Slip
    └── Payment Advice
```

## 6. Capability modules not visible in this company

| Module | Status | Reason |
|---|---|---|
| Payroll | Not in any observed menu | **[INFERRED]** company feature disabled (F11) |
| Cost Centres / Cost Categories | Absent from List of Masters | Likely behind F11 or `Create` |
| Job Work / Orders | Not observed | Probably feature-gated |
| Multi-currency | `Currencies` master exists | Feature must be enabled |
| Interest calculation | Not observed | Ledger-level configuration |

## 7. Module dependency view (preliminary)

```mermaid
graph LR
    COA["Chart of Accounts<br/>(Groups, Ledgers)"] --> VCH["Vouchers"]
    VT["Voucher Types"] --> VCH
    CURR["Currencies"] --> VCH
    BUD["Budgets/Scenarios"] --> RPT["Reports"]
    STK["Stock Groups/Items/Units/Godowns"] --> INV["Inventory Vouchers"]
    INV --> RPT
    VCH --> RPT
    VCH --> GST["GST Returns / e-Way Bill"]
    VCH --> BANK["Banking / Reconciliation"]
    VCH --> EXC["Exception Reports / Edit Log"]
```

Full dependency analysis: `08_TECHNICAL_ANALYSIS/Module_Dependencies.md`.
