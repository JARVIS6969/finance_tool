# 3. Sales Workflow

**Status:** 🟡 menu/report structure observed; voucher mechanics inferred
**Applies to:** `Sales` voucher and its return (`Credit Note`), plus the receivable and collection loop.

## 3.1 End-to-end flow

```mermaid
flowchart TB
    subgraph PRE["Before the invoice"]
        ORD["Sales order<br/>(voucher type exists;<br/>screen not observed)"]:::infer
        DN["Delivery Note<br/>stock leaves godown<br/>(voucher type exists;<br/>screen not observed)"]:::infer
        QUOTE["Quotation / proforma<br/>(not observed)"]:::infer
    end

    subgraph ENTRY["Sales voucher entry"]
        VCH["Transactions > Vouchers > Sales"]:::obs
        PARTY["Party ledger<br/>Sundry Debtors"]:::obs
        ITEMS["Stock items + quantity + rate<br/>+ godown"]:::obs
        GST["GST details<br/>HSN/SAC, tax rate, place of supply"]:::infer
        DISC["Discount / freight / other charges"]:::infer
        NARR["Narration"]:::obs
    end

    subgraph POST["Posting"]
        BAL["Balance check<br/>Dr = Cr"]:::obs
        LEDGERS["Ledger effects<br/>Dr party (invoice value)<br/>Cr sales (taxable value)<br/>Cr output CGST / SGST / IGST"]:::infer
        STOCK["Stock effect<br/>quantity issued from godown<br/>COGS valuation"]:::infer
        NUM["Voucher number + date + Edit Log"]:::obs
    end

    subgraph AFTER["After posting"]
        RECV["Receivables<br/>Bills Receivable - GST<br/>Outstanding statements"]:::obs
        REG["Sales register / Day Book<br/>Ledger Vouchers"]:::obs
        PL["P and L: revenue and tax<br/>Balance Sheet: debtor balance"]:::obs
        RCPT["Receipt voucher<br/>Dr bank/cash, Cr party"]:::infer
        RECO["Bank reconciliation"]:::obs
        CN["Credit Note (sales return)<br/>reverse ledger + stock-in"]:::infer
    end

    ORD -.-> DN -.-> VCH
    QUOTE -.-> VCH
    VCH --> PARTY
    VCH --> ITEMS
    VCH --> GST
    VCH --> DISC
    VCH --> NARR
    PARTY --> BAL
    ITEMS --> BAL
    GST --> BAL
    BAL --> LEDGERS --> NUM
    ITEMS --> STOCK --> NUM
    NUM --> RECV
    NUM --> REG
    NUM --> PL
    RECV --> RCPT --> RECO
    REG --> CN --> STOCK

    classDef obs fill:#e8f5e9,stroke:#2e7d32,color:#1b5e20
    classDef infer fill:#fff8e1,stroke:#f9a825,color:#6d4c00,stroke-dasharray:5 3
    class VCH,PARTY,ITEMS,NARR,BAL,NUM,RECV,REG,PL,RECO obs
```

## 3.2 Data captured per sales invoice

| Group | Field | Mandatory? | Evidence |
|---|---|---|---|
| Header | Voucher type = Sales | yes | Gateway `Vouchers`; voucher type master 🟢 |
| Header | Date | yes | `F2: Date` on rail; voucher date is part of numbering 🟡 |
| Header | Voucher number | auto or manual | `VOUCHERNUMBERSERIES` master 🟢 capability |
| Party | Customer ledger (Sundry Debtors) | yes | ledger master + `Sundry Debtors` group in dataset `[EXTERNAL]` |
| Lines | Stock item, quantity, rate, per item | yes for inventory invoice | Stock Item master 🟢 |
| Lines | Godown | configurable | Godown master 🟢 |
| Lines | Discount, freight, packaging | optional | not observed 🔴 |
| Tax | HSN/SAC | yes for GST invoice | GST screens not opened 🔴 |
| Tax | Tax rate / integrated vs central+state | yes for GST invoice | 🔴 |
| Tax | Place of supply | yes for inter-state logic | 🔴 |
| Free text | Narration | optional | 🔴 |
| Extra | Order reference, dispatch details, e-Way Bill | optional | e-Way Bill menu 🟢 |

> ⚠️ "Mandatory" means *enforced by Tally* only where the evidence column is 🟢. The rest are **expected** from Tally's documented model and must be confirmed on the entry screen.

## 3.3 Ledger impact (double entry)

**Invoice (intra-state, with GST) — [INFERRED]**

| Ledger | Dr | Cr |
|---|---|---|
| Customer (Sundry Debtors) | invoice total | |
| Sales account | | taxable value |
| Output CGST | | CGST |
| Output SGST | | SGST |
| (Output IGST instead, for inter-state) | | IGST |

**Receipt against invoice**

| Ledger | Dr | Cr |
|---|---|---|
| Bank / Cash | amount received | |
| Customer (Sundry Debtors) | | amount received |

**Credit Note (sales return)**

Reverse of the invoice: Dr Sales + Dr Output tax, Cr Customer; stock returns to the godown.

## 3.4 Validation rules (expected, not yet observed)

| Rule | Why expected | Status |
|---|---|---|
| Voucher must balance Dr = Cr | accounting invariant | 🟡 |
| Party ledger must exist and be a debtor | master dependency | 🟡 |
| Invoice date within company period | period label + date control | 🔴 |
| Quantity available in godown (unless negative stock allowed) | inventory integrity | 🔴 |
| GST rate must match HSN/SAC and effective date | statutory model | 🔴 |
| Duplicate invoice number rejected | numbering series | 🔴 |
| Credit note should reference original invoice | reconciliation | 🔴 |

## 3.5 Reports touched by a sale

| Report | Where | What changes |
|---|---|---|
| Day Book | Gateway / Display More Reports | new voucher line |
| Sales register | Account Books | sales totals by period |
| Ledger Vouchers | Go To → Common Reports | customer and sales ledger movements |
| Bills Receivable - GST | Go To → Saved Views | outstanding invoice |
| Trial Balance | Display More Reports | debtor, sales, tax balances |
| Profit and Loss | Gateway | revenue |
| Balance Sheet | Gateway | debtor + tax liability |
| Stock Summary | Gateway | quantity and value decrease |
| GST returns | `Z: Exchange → All GST Options` | outward supplies |

🟢 = report exists in observed menus; the *effect* is inferred.

## 3.6 Failure modes to design for in our platform

1. **Tax drift** — invoice tax computed before the rate master changes; Tally keeps historical rates per transaction. Our design must snapshot the rate on the line.
2. **Round-off** — invoice total vs line sum; Tally uses a round-off ledger. `[INFERRED]`
3. **Negative stock** — allowed or blocked depending on configuration; must be an explicit policy flag.
4. **Credit note without original invoice** — creates orphan receivables; needs a hard link.
5. **Edit after print** — the Edit Log edition exists precisely because this happens.

## 3.7 What must be verified next

- Open a **Sales voucher screen** read-only (no save): capture the field order and the exact tab sequence.
- Capture the **GST section** of the invoice (HSN, rate, place of supply).
- Capture the **Bills Receivable - GST** saved view to see ageing columns.
- Only with approval: post one invoice + one receipt + one credit note in a sandbox and capture the resulting Day Book/Trial Balance.

## Related documents

`03_TRANSACTIONS/Sales_Voucher.md` · `03_TRANSACTIONS/Other_Vouchers.md` · `06_REPORTING/Financial_Reports.md` · `05_TAXATION/GST_Transactions.md`
