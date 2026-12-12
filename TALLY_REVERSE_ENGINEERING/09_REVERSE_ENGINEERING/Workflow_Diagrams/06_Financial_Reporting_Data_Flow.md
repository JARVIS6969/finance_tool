# 6. Financial Reporting Data Flow

**Status:** 🟡 report catalogue and registry observed · aggregation logic inferred
**Question answered:** where does a Tally report's number come from, and where can it be filtered/exported?

## 6.1 Pipeline

```mermaid
flowchart TB
    subgraph SRC["Source of truth"]
        MAST["Masters<br/>groups · ledgers · voucher types<br/>stock items · units · godowns"]:::obs
        VCH["Posted vouchers<br/>accounting + inventory movements"]:::obs
        OPEN["Opening balances<br/>carried on masters"]:::obs
    end

    subgraph CALC["Calculation layer (inferred)"]
        LM["Ledger movement store<br/>date · type · Dr/Cr · amount · narration"]:::infer
        CLOSE["Closing balance per ledger<br/>= opening + Σ movements up to report date"]:::infer
        GROUP["Group roll-up<br/>reserved primary groups → sub-groups → ledgers"]:::infer
        STK["Stock valuation<br/>qty per godown × valuation method<br/>+ opening/closing stock"]:::infer
        TAX["Tax aggregation<br/>output/input by tax head and period"]:::infer
    end

    subgraph DEF["Report definition layer"]
        REG["Report registry<br/>Gateway items + Go To → List of Reports"]:::obs
        VIEW["Saved Views<br/>parameterised report presets<br/>e.g. Bills Receivable - GST"]:::obs
        FILT["Filters<br/>period (F2) · company (F3)<br/>columns · grouping · basis"]:::infer
    end

    subgraph OUT["Presentation and delivery"]
        FIN["Financial reports<br/>Balance Sheet · P and L · Trial Balance<br/>Cash Flow · Funds Flow · Ratio Analysis"]:::obs
        BOOKS["Books<br/>Day Book · Ledger Vouchers · Group Summary"]:::obs
        INV["Inventory reports<br/>Stock Summary · Inventory Books · Statements"]:::obs
        STAT["Statutory and exception<br/>GST · MSME · Exceptions · Edit Log Summary"]:::obs
        DRILL["Drill-down<br/>summary → ledger → voucher"]:::obs
        EXPO["Export / Print / Share<br/>Ctrl+E · Ctrl+P · Ctrl+M"]:::obs
    end

    MAST --> LM
    VCH --> LM
    OPEN --> CLOSE
    LM --> CLOSE --> GROUP
    VCH --> STK
    VCH --> TAX
    GROUP --> REG
    STK --> REG
    TAX --> REG
    REG --> VIEW --> FILT
    FILT --> FIN
    FILT --> BOOKS
    FILT --> INV
    FILT --> STAT
    FIN --> DRILL
    BOOKS --> DRILL
    DRILL --> EXPO
    FIN --> EXPO
    INV --> EXPO
    STAT --> EXPO
    VIEW --> EXPO

    classDef obs fill:#e8f5e9,stroke:#2e7d32,color:#1b5e20
    classDef infer fill:#fff8e1,stroke:#f9a825,color:#6d4c00,stroke-dasharray:5 3
```

## 6.2 Report catalogue (observed menu placement)

| Report | Gateway | Display More Reports | Go To → Common | Observed |
|---|---|---|---|---|
| Balance Sheet | ✅ | — | ✅ | 🟢 |
| Profit & Loss A/c | ✅ | — | ✅ | 🟢 |
| Stock Summary | ✅ | — | — | 🟢 |
| Ratio Analysis | ✅ | — | — | 🟢 |
| Dashboard | ✅ | — | ✅ | 🟢 |
| Day Book | ✅ | ✅ | ✅ | 🟢 |
| Trial Balance | — | ✅ | — | 🟢 |
| Cash Flow | — | ✅ | — | 🟢 |
| Funds Flow | — | ✅ | — | 🟢 |
| Account Books | — | ✅ | — | 🟢 |
| Statements of Accounts | — | ✅ | — | 🟢 |
| Inventory Books | — | ✅ | — | 🟢 |
| Statements of Inventory | — | ✅ | — | 🟢 |
| Statutory Reports | — | ✅ | — | 🟢 |
| Exception Reports | — | ✅ | — | 🟢 |
| Analysis & Verification | — | ✅ | — | 🟢 |
| Edit Log Summary | — | ✅ | — | 🟢 |
| Ledger Vouchers | — | — | ✅ | 🟢 |
| Cash/Bank Book | — | — | ✅ | 🟢 |
| Group Summary / Group Vouchers | — | — | (list scrolls) | 🟡 |
| Outstanding Receivables / Payables | — | — | via Saved Views (`Bills Receivable - GST`) | 🟡 |
| Sales Dashboard / Purchase Dashboard | — | — | ✅ Saved Views | 🟢 |

## 6.3 What each report is computed from [INFERRED]

| Report | Primary inputs | Formula / logic | Filters that must exist |
|---|---|---|---|
| Trial Balance | ledger closing balances | list Dr and Cr balances; totals must match | period, group, show-zero |
| Balance Sheet | asset/liability group balances + P&L result | Assets = Liabilities + Equity (+ current profit) | date, group depth, basis |
| Profit & Loss | income/expense group movements for the period | Income − Expenses; inventory-adjusted if inventory on | from/to date, basis |
| Day Book | vouchers in date order | list of vouchers with amount and type | date range, voucher type, party |
| Cash Flow | cash/bank ledger movements by classification | operating / investing / financing buckets | period |
| Funds Flow | changes in working capital and sources/uses | sources − applications | period |
| Ratio Analysis | report figures + ratio definitions | e.g. current ratio = current assets / current liabilities | period, ratio set |
| Stock Summary | item quantities and values | opening + inward − outward = closing; value by method | date, godown, group |
| Ledger Vouchers | movements of one ledger | filtered voucher list | ledger, period |
| Group Summary | group → ledger → closing balance | hierarchical roll-up | group, period, depth |
| Bills Receivable/Payable | outstanding bill allocations | invoice amount − settled amount; ageing by due date | party, due date, ageing buckets |
| Exception Reports | validation results | rule violations with object references | exception type |
| Edit Log Summary | audit events | create/modify/delete events by voucher/master | user, date, object |

## 6.4 Drill-down behaviour

```mermaid
flowchart LR
    A["Balance Sheet<br/>group total"]:::obs -->|"activate"| B["Group Summary<br/>ledger balances"]:::obs
    B -->|"activate"| C["Ledger Vouchers<br/>movements"]:::obs
    C -->|"activate"| D["Voucher display<br/>full entry"]:::infer
    D -->|"Alter (audit-trailed)"| E["Edit Log Summary"]:::obs
    C -->|"F2 / F4 filters"| F["Period / column variants"]:::infer

    classDef obs fill:#e8f5e9,stroke:#2e7d32,color:#1b5e20
    classDef infer fill:#fff8e1,stroke:#f9a825,color:#6d4c00,stroke-dasharray:5 3
```

**Caution for automation:** drilling down can land on a **voucher entry screen** where a stray keystroke alters data. Future capture plans must be click-only, one step per screenshot, with no `Enter`/`Y`/`N`.

## 6.5 Export and delivery paths

| Path | Trigger | Notes |
|---|---|---|
| Export current report | `E: Export → REPORTS → CuRrent` (`Ctrl+E`) 🟢 | format options not yet observed |
| Export other reports | `E: Export → REPORTS → Others` 🟢 | batch export |
| Export masters/transactions | `E: Export → COMPANY DATA` 🟢 | data interchange |
| Export GST returns | `E: Export → GST Returns` 🟢 | statutory |
| Print | `P: Print → CuRrent` (`Ctrl+P`), `InVoice Templates` 🟢 | templates |
| Share | `M: Share` email (`Ctrl+M`) / WhatsApp (`Ctrl+Alt+W`) 🟢 | delivery |
| HTTP/XML export | `POST :9000` Export Data 🟢 (verified for collections) | machine-readable; report requests timed out on this host |

## 6.6 Data-quality caveat

The company status bar reports `(e) Data exceptions exist` (`100_relaunch_state.png`). Until `Y: Data → All Exceptions` is read, **report figures may not reconcile** for reasons unrelated to report logic. Any discrepancy found must first be attributed to the exception, then to the report.

## 6.7 Design implications for our platform

1. **Reports are projections, not tables.** Keep an append-only ledger and compute reports; store only snapshots for filed/printed artefacts.
2. **Saved Views are the product surface.** Tally's "Go To" registry + saved views is the right abstraction: a report = definition + parameters + saved filters, shareable by URL.
3. **Every number must be drillable** to the voucher set that produced it — build the audit path into the API, not the UI.
4. **Filters must be explicit and composable** (period, company, group depth, basis, show-zero) because Tally's variability comes from filters, not from different report engines.
5. **Export as a first-class API** (JSON + XLSX + PDF), with the same parameters as the screen.
6. **Surface exceptions before reports** — a "report health" banner beats silent reconciliation errors.

## Related documents

`06_REPORTING/Financial_Reports.md` · `06_REPORTING/Report_Calculations.md` · `08_TECHNICAL_ANALYSIS/Data_Entities.md` · `08_TECHNICAL_ANALYSIS/Integration_Opportunities.md`
