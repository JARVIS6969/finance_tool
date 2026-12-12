# 4. Purchase Workflow

**Status:** 🟡 menu/report structure observed; voucher mechanics inferred
**Applies to:** `Purchase` voucher, `Receipt Note`, purchase returns (`Debit Note`), and the payable/payment loop.

## 4.1 End-to-end flow

```mermaid
flowchart TB
    subgraph PRE["Before the bill"]
        PO["Purchase order<br/>(voucher type exists;<br/>screen not observed)"]:::infer
        GRN["Receipt Note<br/>goods received, no accounting yet<br/>(voucher type exists;<br/>screen not observed)"]:::infer
    end

    subgraph ENTRY["Purchase voucher entry"]
        VCH["Transactions > Vouchers > Purchase"]:::obs
        SUPP["Supplier ledger<br/>Sundry Creditors"]:::obs
        ITEMS["Stock items + quantity + rate<br/>+ godown"]:::obs
        TAX["GST details<br/>supplier GSTIN, HSN/SAC,<br/>tax rate, place of supply"]:::infer
        EXTRA["Freight, discount, other charges"]:::infer
        NARR["Narration / supplier invoice no."]:::obs
    end

    subgraph POST["Posting"]
        BAL["Balance check<br/>Dr = Cr"]:::obs
        LEDG["Ledger effects<br/>Dr purchase / expense (taxable value)<br/>Dr input CGST / SGST / IGST<br/>Cr supplier (invoice total)"]:::infer
        STOCK["Stock effect<br/>quantity received into godown<br/>valuation basis recorded"]:::infer
        NUM["Voucher number + date + Edit Log"]:::obs
    end

    subgraph AFTER["After posting"]
        PAY["Payables<br/>Bills Payable - GST<br/>Outstanding statements<br/>MSME ageing"]:::obs
        REG["Purchase register / Day Book<br/>Ledger Vouchers"]:::obs
        PL["P and L: purchases / COGS<br/>Balance Sheet: creditor + input credit"]:::obs
        PMT["Payment voucher<br/>Dr supplier, Cr bank/cash"]:::infer
        RECO["Bank reconciliation<br/>cheque / payment advice"]:::obs
        DN["Debit Note (purchase return)<br/>reverse ledger + stock-out"]:::infer
    end

    PO -.-> GRN -.-> VCH
    VCH --> SUPP
    VCH --> ITEMS
    VCH --> TAX
    VCH --> EXTRA
    VCH --> NARR
    SUPP --> BAL
    ITEMS --> BAL
    TAX --> BAL
    BAL --> LEDG --> NUM
    ITEMS --> STOCK --> NUM
    NUM --> PAY
    NUM --> REG
    NUM --> PL
    PAY --> PMT --> RECO
    REG --> DN --> STOCK

    classDef obs fill:#e8f5e9,stroke:#2e7d32,color:#1b5e20
    classDef infer fill:#fff8e1,stroke:#f9a825,color:#6d4c00,stroke-dasharray:5 3
    class VCH,SUPP,ITEMS,NARR,BAL,NUM,PAY,REG,PL,RECO obs
```

## 4.2 Data captured per purchase bill

| Group | Field | Mandatory? | Evidence |
|---|---|---|---|
| Header | Voucher type = Purchase | yes | voucher registry 🟢 |
| Header | Date | yes | `F2: Date` 🟢 |
| Header | Voucher number | auto/manual | `VOUCHERNUMBERSERIES` 🟢 capability |
| Header | Supplier invoice number + date | yes in practice | not observed 🔴 |
| Party | Supplier ledger (Sundry Creditors) | yes | master 🟢 |
| Lines | Item, quantity, rate, godown | yes for stock purchase | masters 🟢 |
| Lines | Discount, freight, landed cost | optional | not observed 🔴 |
| Tax | Supplier GSTIN, HSN/SAC, rate, place of supply | yes for ITC | not observed 🔴 |
| Tax | Reverse charge / exempt / nil-rated flags | conditional | not observed 🔴 |
| Extra | Narration | optional | 🔴 |

## 4.3 Ledger impact (double entry)

**Purchase invoice (intra-state, with input tax) — [INFERRED]**

| Ledger | Dr | Cr |
|---|---|---|
| Purchase / expense account | taxable value | |
| Input CGST | CGST | |
| Input SGST | SGST | |
| Supplier (Sundry Creditors) | | invoice total |

**Payment**

| Ledger | Dr | Cr |
|---|---|---|
| Supplier (Sundry Creditors) | amount paid | |
| Bank / Cash | | amount paid |

**Debit Note (purchase return)**

Reverse of the purchase: Dr Supplier, Cr Purchase + Cr Input tax; stock leaves the godown.

> **GST credit note:** input tax credited must also be reversed in the GST return; Tally's statutory report layer is expected to pick this up from the debit note. 🔴 unverified.

## 4.4 Validation rules (expected, not yet observed)

| Rule | Status |
|---|---|
| Dr = Cr balance | 🟡 |
| Supplier ledger exists and is a creditor | 🟡 |
| Duplicate supplier invoice number blocked (per supplier) | 🔴 |
| Purchase date ≥ company books-begin date | 🔴 |
| Quantity received must match receipt note (if used) | 🔴 |
| GSTIN format validated | 🔴 |
| Input tax only claimable if registration configured | 🔴 |
| Negative stock / over-receipt policy | 🔴 |

## 4.5 Reports touched by a purchase

| Report | Where | Effect |
|---|---|---|
| Day Book | Gateway | new purchase voucher |
| Purchase register | Account Books | purchase totals |
| Bills Payable - GST | Go To → Saved Views | outstanding payable |
| Outstanding MSME Bills | Go To → Saved Views | ageing by MSME due date |
| Trial Balance | Display More Reports | creditor, purchase, input tax |
| Profit and Loss | Gateway | purchases / COGS |
| Balance Sheet | Gateway | creditor + input credit |
| Stock Summary | Gateway | quantity and value increase |
| GST returns | `Z: Exchange → All GST Options` | inward supplies / ITC |

## 4.6 Purchases vs inventory valuation

**[INFERRED]** Tally supports at least two postures:

1. **Accounting-only purchase** — the purchase ledger is expensed; stock is informational.
2. **Inventory-linked purchase** — the item's cost is updated and the closing stock value is derived from the valuation method.

Which posture `ABC Trader` uses is **not yet established** (F11 inventory features unknown). This must be settled before documenting `04_INVENTORY/Stock_Valuation.md`, because it changes the P&L formula:

```
Accounting-only:  P&L = Sales − Purchases ± adjustments
Inventory-linked: P&L = Sales − COGS,  COGS = Opening + Purchases − Closing
```

## 4.7 What must be verified next

- Read-only open the **Purchase voucher** screen and record the field order.
- Capture the **Bills Payable - GST** and **Outstanding MSME Bills** saved views (columns/ageing buckets).
- Read `F11` (no changes) to learn whether inventory and GST are on.
- With approval: post purchase + payment + debit note in a sandbox and capture the reports.

## Related documents

`03_TRANSACTIONS/Purchase_Voucher.md` · `03_TRANSACTIONS/Other_Vouchers.md` · `04_INVENTORY/Stock_Valuation.md` · `05_TAXATION/GST_Transactions.md`
