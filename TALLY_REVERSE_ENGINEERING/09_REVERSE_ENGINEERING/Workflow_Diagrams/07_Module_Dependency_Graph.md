# 7. Module Dependency Graph

**Status:** 🟡 edges inferred from the data model and observed menus
**Use:** impact analysis — "if we change X, which modules break?"

## 7.1 Graph

```mermaid
graph LR
    subgraph CONFIG["Configuration"]
        F11["Company features<br/>F11"]:::obs
        PER["Financial period"]:::obs
        SEC["Security / TallyVault"]:::obs
        AUD["Edit Log / audit"]:::obs
        CURR["Currency"]:::obs
    end

    subgraph AM["Accounting masters"]
        GRP["Groups"]:::obs
        LED["Ledgers"]:::obs
        VT["Voucher types"]:::obs
        BUD["Budgets / Scenarios"]:::obs
        CC["Cost centres / categories<br/>(gated)"]:::infer
    end

    subgraph IM["Inventory masters"]
        SG["Stock groups"]:::obs
        SI["Stock items"]:::obs
        SC["Stock categories"]:::obs
        UN["Units"]:::obs
        GD["Godowns"]:::obs
        BAT["Batches / serials<br/>(gated)"]:::infer
    end

    subgraph TX["Transactions"]
        AV["Accounting vouchers"]:::obs
        IV["Inventory vouchers"]:::infer
        GSTV["GST tax computation"]:::infer
    end

    subgraph MOD["Business modules"]
        BANK["Banking / reconciliation"]:::obs
        GST["GST returns / e-Way Bill"]:::obs
        IMS["IMS inward supplies"]:::obs
        MSME["MSME outstanding"]:::obs
        PAY["Payroll<br/>(voucher types exist;<br/>menu not observed)"]:::infer
        INT["Interest calculation<br/>(gated)"]:::infer
        ORD["Orders / job work<br/>(voucher types exist;<br/>menu not observed)"]:::infer
    end

    subgraph REP["Reporting"]
        FIN["Financial reports"]:::obs
        INV["Inventory reports"]:::obs
        STAT["Statutory reports"]:::obs
        EXC["Exception / audit reports"]:::obs
    end

    subgraph IO["Exchange"]
        IMP["Import"]:::obs
        EXP["Export / HTTP"]:::obs
        PRINT["Print / share"]:::obs
    end

    F11 --> GRP
    F11 --> IM
    F11 --> CC
    F11 --> PAY
    F11 --> INT
    F11 --> ORD
    F11 --> GST
    PER --> AV
    CURR --> AV
    SEC --> AV
    SEC --> AUD

    GRP --> LED
    GRP --> SG
    LED --> AV
    VT --> AV
    VT --> IV
    SI --> IV
    SG --> SI
    SC --> SI
    UN --> SI
    GD --> IV
    BAT --> IV
    BUD --> AV
    CC --> AV

    AV --> GSTV
    IV --> GSTV
    AV --> BANK
    AV --> FIN
    IV --> INV
    GSTV --> GST
    GSTV --> STAT
    BANK --> FIN
    BANK --> STAT
    GST --> IMS
    AV --> MSME
    AV --> EXC
    IV --> EXC
    AUD --> EXC

    FIN --> EXP
    INV --> EXP
    STAT --> EXP
    EXC --> EXP
    FIN --> PRINT
    INV --> PRINT
    STAT --> PRINT
    IMP --> GRP
    IMP --> LED
    IMP --> SI
    IMP --> AV
    IMP --> IV

    PAY -.-> FIN
    INT -.-> AV
    ORD -.-> IV

    classDef obs fill:#e8f5e9,stroke:#2e7d32,color:#1b5e20
    classDef infer fill:#fff8e1,stroke:#f9a825,color:#6d4c00,stroke-dasharray:5 3
```

## 7.2 Dependency matrix

Rows **depend on** columns. `●` = hard dependency (cannot function without), `○` = soft/optional, `–` = none.

| ↓ depends on → | Config | Groups | Ledgers | Voucher types | Stock masters | Vouchers | Banking | GST setup | Audit |
|---|---|---|---|---|---|---|---|---|---|
| Ledger master | ○ | ● | – | – | – | – | ○ | ○ | ○ |
| Voucher entry | ● | ○ | ● | ● | ○ | – | ○ | ○ | ● |
| Inventory voucher | ● | – | ○ | ● | ● | – | – | ○ | ● |
| GST computation | ● | – | ● | ● | ○ | ● | – | ● | ○ |
| Banking | ● | – | ● | ● | – | ● | – | – | ○ |
| Financial reports | ● | ● | ● | – | – | ● | ○ | ○ | – |
| Inventory reports | ● | – | ○ | – | ● | ● | – | – | – |
| Statutory reports | ● | – | ● | ● | ○ | ● | – | ● | – |
| Exception reports | ● | – | – | – | – | ● | – | – | ● |
| Import / Export | ○ | ● | ● | ● | ● | ● | ○ | ○ | ○ |

## 7.3 Critical paths (what breaks first)

| If this changes… | These break or must be re-derived |
|---|---|
| A **group's parent** | every ledger under it, Balance Sheet/P&L grouping, Group Summary, ratio analysis |
| A **ledger's group** | Balance Sheet classification, P&L classification, GST/statutory mapping |
| A **voucher type's numbering** | next voucher number, duplicate checks, Edit Log references |
| A **unit or conversion factor** | stock quantities, valuation, Stock Summary, COGS |
| A **tax rate / HSN mapping** | new invoices only if rates are snapshotted; historical returns if not |
| A **godown** | stock location reports, transfers, physical stock |
| A **company period** | which vouchers are reportable, opening/closing balances, returns period |
| **F11 features** | the entire visible menu set (modules appear/disappear) |

## 7.4 Cycle to avoid in our design

Tally's apparent cycle:

```
Reports → (drill-down) → Vouchers → (edit) → Reports
```

is acceptable because reports are read-only projections of an append-only store. The cycle becomes dangerous only if **reports cache totals that vouchers do not invalidate**. Our platform must enforce:

1. Vouchers are the only write path to balances.
2. Report caches are keyed by `(company, period, definition, data_version)` and invalidated on any posting.
3. Drill-down from a report never opens an editable voucher directly — it opens a **read-only view** with an explicit "Alter" action that is separately audited.

## 7.5 Modules with partial evidence (session 2 correction)

| Module | Observed state | Consequence |
|---|---|---|
| Payroll | `Payroll` **and** `Attendance` exist as voucher types (`Evidence/013_voucher_types.xml`), but no Payroll menu/report was visible | voucher-level module exists; UI enablement unverified |
| Orders / job work | `Sales Order`, `Purchase Order`, `Job Work In Order`, `Job Work Out Order` exist as voucher types | order-to-invoice flow can be documented at type level; menu flow unverified |
| Cost centres / categories | absent from List of Masters; no `COSTCENTRE` items exported | allocation logic unobservable |
| Interest calculation | no menu surface | unobservable |
| Multi-currency | `Currencies` master exists; no forex voucher observed | rate/valuation logic unobservable |

**Correction:** earlier versions of this diagram assumed payroll/orders were fully gated. The voucher-type list **refutes** that. The remaining gaps are about **menu/feature enablement**, not existence.

Observable state model to apply in the docs:

```
exists as voucher type  ≠  enabled in F11  ≠  reachable from menu  ≠  usable in this company
```

See `Unverified_Assumptions.md` A31.

## 7.6 Design implications

1. **Model dependencies explicitly.** A ledger's group is not a string; it is a reference that drives classification. Store it as a FK with an immutable history.
2. **Feature flags are dependencies.** Tally's F11 toggles change the menu and the accounting model. In our platform, enabling "inventory" must create the required masters and projections, not just show a menu.
3. **Tax is a shared service.** GST computation feeds invoices, statutory reports and the ledger simultaneously; it must be a single deterministic function with a stored result.
4. **Audit is cross-cutting.** Every module writes to the same audit stream; do not let each module invent its own log.
5. **Ordering matters for imports.** Masters → opening balances → vouchers → reports. Tally's own bulk-import guidance encodes this order; our import API should enforce it.

## Related documents

`01_PRODUCT_OVERVIEW/Module_Hierarchy.md` · `08_TECHNICAL_ANALYSIS/Module_Dependencies.md` · `08_TECHNICAL_ANALYSIS/Entity_Relationships.md`
