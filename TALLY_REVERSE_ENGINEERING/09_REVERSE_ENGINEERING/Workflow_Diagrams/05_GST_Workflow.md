# 5. GST Workflow

**Status:** 🟡 GST menu surfaces observed · statutory configuration and returns **unverified**
**Warning:** nothing in this file should be treated as proof that `ABC Trader` is GST-registered. See `Unverified_Assumptions.md` A25.

## 5.1 Observed GST surface

| Surface | Item | Evidence |
|---|---|---|
| `Z: Exchange → GST` | `Send for e-Way Bill`, `All GST Options` | `Screenshots/56_exchange_menu.png` |
| `O: Import` | `GST Returns` | `60_import_menu.png` |
| `E: Export` | `GST Returns` | `62_export_menu.png` |
| `Display More Reports → STATUTORY` | `StatutOry Reports` | `22_display_more_reports.png` |
| `Go To → Saved Views` | `Bills Payable - GST`, `Bills Receivable - GST`, `IMS Inward Supplies - Filed Invoices` | `58_goto_menu.png` |
| `Go To → Common Reports` | `Ledger Vouchers - GST` | `58_goto_menu.png` |
| Master inventory (gateway) | `TAXCLASSIFICATION`, `GSTCLASSIFICATION`, `TDSRATE`, `STATE` | `Evidence/010_companies.xml` |

🟢 = the route exists. The **contents** of every GST screen are still unopened.

## 5.2 Configuration → transaction → return flow

```mermaid
flowchart LR
    subgraph SETUP["1. Setup (UNVERIFIED)"]
        F11["Enable GST in F11<br/>company features"]:::infer
        REG["Company GST registration<br/>GSTIN, state, effective date"]:::infer
        RATE["Tax rates / taxability<br/>HSN-SAC, rate slabs"]:::infer
        TLED["Tax ledgers<br/>Output CGST/SGST/IGST<br/>Input CGST/SGST/IGST"]:::infer
        CLASS["GST classification<br/>goods vs services,<br/>exempt / nil / zero-rated"]:::infer
    end

    subgraph TXN["2. Transactions"]
        SALES["Sales invoice<br/>taxable value + tax split"]:::obs
        PURCH["Purchase invoice<br/>ITC eligible / ineligible"]:::obs
        CN["Credit Note<br/>output tax reversal"]:::infer
        DN["Debit Note<br/>input tax reversal"]:::infer
        RCM["Reverse charge purchase"]:::infer
        EXP["Exports / SEZ<br/>zero-rated"]:::infer
    end

    subgraph BOOK["3. Books"]
        GL["Tax ledgers in Trial Balance<br/>and Balance Sheet"]:::obs
        GLR["Ledger Vouchers - GST<br/>voucher-level tax detail"]:::obs
    end

    subgraph RET["4. Returns and services"]
        G1["GSTR-1 outward supplies"]:::infer
        G2B["GSTR-2B / IMS<br/>inward supply matching"]:::infer
        G3B["GSTR-3B summary + tax liability"]:::infer
        CHAL["Tax payment / challan"]:::infer
        EWB["e-Way Bill<br/>Send for e-Way Bill"]:::obs
        STAT["Statutory Reports"]:::obs
    end

    F11 --> REG --> RATE --> TLED
    RATE --> CLASS
    TLED --> SALES
    TLED --> PURCH
    CLASS --> SALES
    CLASS --> PURCH
    SALES --> CN
    PURCH --> DN
    PURCH --> RCM
    SALES --> EXP
    SALES --> GL
    PURCH --> GL
    CN --> GL
    DN --> GL
    GL --> GLR
    SALES --> G1
    PURCH --> G2B
    G1 --> G3B
    G2B --> G3B
    G3B --> CHAL
    SALES --> EWB
    G1 --> STAT
    G3B --> STAT

    classDef obs fill:#e8f5e9,stroke:#2e7d32,color:#1b5e20
    classDef infer fill:#fff8e1,stroke:#f9a825,color:#6d4c00,stroke-dasharray:5 3
```

## 5.3 Tax ledger model

**Observed [session 2]:** `ABC Trader` already contains four GST ledgers — `Input CGST`, `Input SGST`, `Output CGST`, `Output SGST` — in the same ledger collection as `Cash` and `Sales` (`Evidence/012_ledgers.xml`). **No IGST ledger exists** in the 26-ledger list.

| Ledger | Exists in ABC Trader | Nature [INFERRED] | Group [INFERRED] | Appears in |
|---|---|---|---|---|
| Output CGST | ✅ observed | liability | Duties & Taxes | Balance Sheet, GSTR-1/3B |
| Output SGST | ✅ observed | liability | Duties & Taxes | Balance Sheet, GSTR-1/3B |
| Output IGST | ❌ not present | liability | Duties & Taxes | would appear only for inter-state |
| Input CGST | ✅ observed | asset / credit | Duties & Taxes | Balance Sheet, ITC |
| Input SGST | ✅ observed | asset / credit | Duties & Taxes | Balance Sheet, ITC |
| Input IGST | ❌ not present | asset / credit | Duties & Taxes | inter-state only |
| Round-off | ❌ not present | either | Indirect Expenses / Incomes | Balance Sheet |

🟡 = the ledger **names exist**, but their parent group, tax role and sign convention are **not yet observed** (the minimal collection omits `PARENT`). `Duties & Taxes` exists as a reserved group under `Current Liabilities` (`Evidence/011_groups.xml`).

> **Do not over-read this.** The provided demo dataset also contains CGST/SGST ledgers and explicitly calls them "accounting simulations". Ledger existence proves an accounting posture, **not** GST registration or return readiness.

## 5.4 Tax determination logic (expected)

```
if supplier_state == company_state:
    CGST = taxable × rate/2
    SGST = taxable × rate/2
    IGST = 0
else:
    IGST = taxable × rate
    CGST = SGST = 0
```

Inputs the engine needs:

- company state (from registration)
- party state / place of supply
- item HSN/SAC → rate
- transaction nature (goods/services, exempt, nil, zero-rated, reverse charge)
- effective date of the rate

**[UNVERIFIED]** whether Tally stores the rate on the item, on a separate rate master, or both in this build.

## 5.5 Return workflow (expected — `[EXTERNAL]`)

1. Post all sales/purchase/return vouchers for the period.
2. Reconcile books tax ledgers against the return preview.
3. Generate **GSTR-1** (outward supplies) and review invoice-level data.
4. Match inward supplies via **GSTR-2B / IMS**; accept/reject invoices.
5. Generate **GSTR-3B** summary, offset ITC, pay liability.
6. File returns externally; record the acknowledgement.
7. Raise **e-Way Bill** where consignment value crosses the threshold.

Tally's role in steps 6–7 is **preparation and export**, not filing — the observed surface is `GST Returns` under Import/Export plus `Send for e-Way Bill`. 🔴 unverified whether direct filing is offered.

## 5.6 GST-related reports

| Report | Route | Purpose |
|---|---|---|
| Statutory Reports | `Display More Reports → STATUTORY` 🟢 | return-oriented summaries |
| Ledger Vouchers - GST | `Go To → Common Reports` 🟢 | voucher-level tax audit |
| Bills Payable - GST | `Go To → Saved Views` 🟢 | payable ageing with tax |
| Bills Receivable - GST | `Go To → Saved Views` 🟢 | receivable ageing with tax |
| IMS Inward Supplies - Filed Invoices | `Go To → Saved Views` 🟢 | IMS reconciliation |
| GSTR-1 / 3B / 2B | expected inside Statutory Reports 🔴 | returns |
| e-Way Bill register | expected 🔴 | consignments |

## 5.7 Design implications for our platform

1. **Snapshot tax on the line.** Never recompute historical invoices from a mutable rate master.
2. **Separate tax determination from posting.** The engine returns a tax breakdown; the voucher posts what the engine returned.
3. **Model ITC eligibility per line** (eligible / ineligible / blocked / reverse charge), not per voucher.
4. **Keep return artefacts immutable** — a filed GSTR-1 is a versioned document tied to a voucher set, not a live query.
5. **Place-of-supply is a first-class field** on every line, defaulted from the party but overridable.
6. **e-Way Bill and IMS are integrations**, not core ledger features — isolate them behind an adapter.

## 5.8 What must be verified next

- `Z: Exchange → All GST Options` — enumerate submenu (read-only).
- `Display More Reports → StatutOry Reports` — enumerate reports.
- Read-only open a GST tax ledger in Alter mode to see group/nature.
- Read `F11` to see whether GST is enabled.
- **No GST configuration change, no return generation, no e-Way Bill submission** without explicit approval (all are external-side-effect operations).

## Related documents

`05_TAXATION/GST_Configuration.md` · `05_TAXATION/GST_Transactions.md` · `05_TAXATION/Tax_Reports.md` · `07_OTHER_MODULES/Banking.md`
