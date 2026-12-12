# 1. Overall Module Architecture

**Status:** 🟢 top-level modules observed · 🟡 internal layering inferred
**Source of module names:** Gateway (`100_relaunch_state.png`), Command bar (`50`–`66`), Chart of Accounts (`31`), Display More Reports (`22`), Go To (`58`), Banking (`04`), gateway master inventory (`Evidence/010_companies.xml`).

## Diagram

```mermaid
graph TB
    subgraph PRES["Presentation layer"]
        GW["Gateway of Tally<br/>home screen"]
        CMD["Command bar<br/>K Company · Y Data · Z Exchange · G Go To<br/>O Import · E Export · M Share · P Print · F1 Help"]
        RAIL["Context rail<br/>F2 Date/Period · F3 Company/Select"]
        FIND["Global find<br/>Alt+F"]
    end

    subgraph CFG["Company and configuration"]
        FEAT["Company Features<br/>F11"]
        SEC["Security / TallyVault<br/>access control"]
        LOG["Edit Log<br/>audit trail"]
        PERIOD["Financial period<br/>1-Apr-26 to 31-Mar-27"]
    end

    subgraph MAST["Master data"]
        GRP["Groups"]
        LED["Ledgers"]
        VTP["Voucher Types"]
        CUR["Currencies"]
        BUD["Budgets / Scenarios"]
        SG["Stock Groups"]
        SI["Stock Items"]
        SCAT["Stock Categories"]
        UNIT["Units"]
        GOD["Godowns"]
        CC["Cost Centres / Categories<br/>(gated)"]
    end

    subgraph TXN["Transaction engine"]
        ACCV["Accounting vouchers<br/>Contra · Payment · Receipt · Journal<br/>Sales · Purchase · Credit Note · Debit Note"]
        INVTV["Inventory vouchers<br/>Delivery Note · Receipt Note<br/>Stock Journal · Physical Stock"]
        POST["Posting engine<br/>Dr/Cr balance check · stock movement<br/>voucher numbering · edit log"]
    end

    subgraph REP["Reporting engine"]
        FIN["Financial reports<br/>Balance Sheet · P and L · Trial Balance<br/>Cash Flow · Funds Flow · Ratio Analysis"]
        INVREP["Inventory reports<br/>Stock Summary · Inventory Books · Statements"]
        BOOKS["Books and registers<br/>Day Book · Ledger Vouchers · Group Summary"]
        STAT["Statutory reports<br/>GST returns · e-Way Bill · MSME"]
        EXC["Exception and audit<br/>Exceptions · Analysis and Verification · Edit Log Summary"]
    end

    subgraph IO["Data exchange"]
        IMP["Import<br/>Masters · Transactions · Bank statement · GST returns"]
        EXP["Export<br/>Current report · Masters · Transactions · GST returns"]
        HTTP["HTTP/XML gateway :9000<br/>read-only export verified"]
        SHARE["Share<br/>Email · WhatsApp"]
        PRINT["Print · invoice templates"]
    end

    GW --> CMD
    GW --> RAIL
    GW --> FIND
    CMD --> IMP
    CMD --> EXP
    CMD --> SHARE
    CMD --> PRINT
    CMD --> FEAT
    CMD --> SEC
    CMD --> LOG

    FEAT --> PERIOD
    MAST --> TXN
    CFG --> TXN
    TXN --> POST
    POST --> REP
    MAST --> REP
    REP --> EXP
    REP --> PRINT
    REP --> SHARE
    EXP --> HTTP

    classDef obs fill:#e8f5e9,stroke:#2e7d32,color:#1b5e20
    classDef infer fill:#fff8e1,stroke:#f9a825,color:#6d4c00,stroke-dasharray:5 3
    class GW,CMD,RAIL,FIND,GRP,LED,VTP,CUR,BUD,SG,SI,SCAT,UNIT,GOD,ACCV,POST,FIN,INVREP,BOOKS,STAT,EXC,IMP,EXP,SHARE,PRINT,FEAT,SEC,LOG,PERIOD obs
    class INVTV,CC,HTTP infer
```

## What is observed vs inferred

| Element | Status | Evidence |
|---|---|---|
| Gateway, command bar, context rail, global find | 🟢 | `100_relaunch_state.png` |
| 11 master types in List of Masters | 🟢 | `31_chart_of_accounts.png` |
| Accounting vs inventory report families | 🟢 | `22_display_more_reports.png` |
| Import/Export/Share/Print menu groups | 🟢 | `60`, `62`, `64`, `66` |
| Features, Security, TallyVault, Edit Log under Company | 🟢 | `52_company_menu.png` |
| Gateway artefact `VOUCHER`, `COSTCENTRE`, `BUDGET`, `TAXCLASSIFICATION` | 🟢 | `Evidence/010_companies.xml` |
| 24 voucher types incl. orders, job work, payroll, memorandum | 🟢 | `Evidence/013_voucher_types.xml` |
| 28 reserved groups with `PARENT` / `PRIMARYGRPPARENT` | 🟢 | `Evidence/011_groups.xml` |
| 26 ledgers incl. CGST/SGST tax ledgers; 5 stock items; 1 godown | 🟢 | `Evidence/012`, `017`, `019` |
| Internal "posting engine" as a distinct layer | 🟡 | inferred from balanced-voucher schema and report behaviour; no such screen exists |
| HTTP gateway as an integration surface | 🟢 (read-only export) | `POST :9000` returned `STATUS 1` for `List of Companies` |
| Inventory voucher classes (Delivery/Receipt Note, Stock Journal, Physical Stock) | 🟡 | listed in brief `[EXTERNAL]`; not yet enumerated in this build |

## Design implication for our platform

- Tally's architecture is **master-driven, voucher-centric, single post engine**: the same voucher store feeds every report. That is the right shape for our platform too — an immutable journal + projections, not one table per report.
- Tally mixes **configuration into the company** (F11 features change the UI). Our platform should make features explicit tenant capabilities, and reports should degrade gracefully rather than disappear.
- The **exception engine is a first-class subsystem** in Tally (status bar, exception reports, analysis). We should model validation results as queryable objects, not modal warnings.
- The HTTP gateway proves Tally's data model is **externally addressable**; our API should be the primary interface, not an add-on.

## Related documents

`01_PRODUCT_OVERVIEW/Module_Hierarchy.md` · `07_Module_Dependency_Graph.md` · `08_TECHNICAL_ANALYSIS/Module_Dependencies.md`
