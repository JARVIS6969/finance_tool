# 2. Accounting Transaction Lifecycle

**Status:** 🟡 voucher entry points observed; internal state transitions inferred
**Scope:** what happens to a voucher from selection to report, including alteration and the Edit Log.

## 2.1 State machine

```mermaid
stateDiagram-v2
    [*] --> TypeSelected: Transactions / Vouchers

    TypeSelected --> Draft: choose voucher type - Contra, Payment, Receipt, Journal, Sales, Purchase, Credit Note, Debit Note
    Draft --> Draft: enter date (F2), party, ledger lines, stock lines, GST details, narration
    Draft --> Validation: Accept (A) or Ctrl+A
    Draft --> Abandoned: Esc

    Validation --> Rejected: unbalanced Dr-Cr, missing mandatory field, invalid date, negative stock, tax mismatch
    Rejected --> Draft: correct the field
    Rejected --> Abandoned: Esc

    Validation --> Posted: all checks pass
    Posted --> Numbered: voucher number assigned - manual or automatic series
    Numbered --> Journalised: Dr-Cr lines written to ledger balances, stock quantities written to godown balances
    Journalised --> Registered: visible in Day Book, Ledger Vouchers, registers, Group Summary

    Registered --> Reported: aggregated into Trial Balance, Balance Sheet, P and L, Stock Summary
    Registered --> Altered: Alter voucher (audit-trailed)
    Altered --> Registered: re-post corrected values
    Registered --> Cancelled: cancel or delete - NOT VERIFIED
    Cancelled --> AuditLogged: Edit Log Summary entry

    Abandoned --> [*]
    AuditLogged --> [*]

    note right of Validation
        Rules observed so far: Dr total must equal Cr total (schema-level); date must fall in the company period. Full rule set UNVERIFIED until a sandbox voucher is posted.
    end note

    note right of Altered
        Edit Log build exposes Company / Edit Log and Exception / Edit Log Summary (observed menus). Log content not yet inspected.
    end note
```

## 2.2 Sequence of a single posting

```mermaid
sequenceDiagram
    autonumber
    actor U as User
    participant UI as Voucher screen
    participant V as Validator
    participant N as Numbering
    participant J as Journal / ledger store
    participant S as Stock store
    participant L as Edit Log
    participant R as Reports

    U->>UI: Transactions > Vouchers > type
    UI-->>U: fields: date, party, ledger lines, stock lines, GST
    U->>UI: Accept
    UI->>V: validate balance, mandatories, dates, stock, tax
    alt invalid
        V-->>UI: error message
        UI-->>U: focus offending field
    else valid
        V->>N: request voucher number
        N-->>J: number + date + type
        J->>J: write Dr/Cr ledger effects
        J->>S: write quantity movements (inventory vouchers)
        J->>L: record create event
        J-->>R: data becomes reportable
        UI-->>U: return to voucher list / next voucher
    end
    U->>R: open Day Book / Trial Balance / Stock Summary
    R-->>U: figures derived from posted vouchers
```

## 2.3 Observed entry points and exits

| Step | Evidence | Status |
|---|---|---|
| Entry from `Transactions → Vouchers` | Gateway menu `Screenshots/100_relaunch_state.png` | 🟢 |
| Day Book is a direct Gateway report | same | 🟢 |
| `Voucher Types` is a master | `31_chart_of_accounts.png` | 🟢 |
| Voucher numbering series exist | `VOUCHERNUMBERSERIES` in `Evidence/010_companies.xml` | 🟢 capability |
| Edit Log exists as a product feature | `K: Company → Edit Log`, `Edit Log Summary` in `52`, `22` | 🟢 |
| `Accept` commits a voucher | Status-bar hint `A: Accept` on lists (`31`) | 🟡 inferred for voucher screens |
| `Esc` abandons an entry | Tally convention; `Esc` = back observed elsewhere | 🟡 |
| Cancellation / deletion semantics | not tested (destructive) | 🔴 |
| Exact validation messages | not triggered | 🔴 |

## 2.4 Accounting effect (what "posted" means)

For every accounting voucher the invariant is:

```
Σ debit lines = Σ credit lines
```

Each ledger line has a **deemed positive/negative** flag that determines whether the amount increases the debit or credit side of that ledger. The provided import dataset encodes this explicitly (`ISDEEMEDPOSITIVE`) `[EXTERNAL — project test data]`, which strongly suggests Tally stores **signed ledger movements**, not "debit rows" and "credit rows".

**[INFERRED]** Consequences for the target design:

1. A voucher is a header (type, number, date, narration, party) plus N ledger movements plus M inventory movements.
2. Ledger closing balance is a **projection** over movements, not a stored balance.
3. Reports must never read a cached balance without an audit path back to vouchers.

## 2.5 Inventory side-effects

| Voucher family | Accounting effect | Stock effect |
|---|---|---|
| Payment / Receipt / Contra / Journal | Dr/Cr only | none |
| Sales | Dr party, Cr sales, Cr output tax | stock **out** |
| Purchase | Dr purchase/expense, Dr input tax, Cr party | stock **in** |
| Credit Note (sales return) | reverse of sales | stock **in** |
| Debit Note (purchase return) | reverse of purchase | stock **out** |
| Delivery Note | none by itself | stock **out** (moved to delivery) |
| Receipt Note | none by itself | stock **in** (received) |
| Stock Journal | none | transfer / conversion between godowns or items |
| Physical Stock | adjustment | set counted quantity, book difference |

🟡 = the accounting/inventory split above is inferred from voucher purpose and report structure; **not yet verified by posting** in this build.

## 2.6 Open questions

- Is the voucher date validated against the *company period*, the *working date*, or both?
- Can a voucher be dated outside the period? (Tally normally warns/allows with a warning — unverified.)
- Is a voucher number editable after posting?
- Does `Edit Log` capture before/after values or only "modified by/at"?
- Are cancelled vouchers retained for audit or physically removed?

**Blocked by:** approval to create disposable vouchers in a sandbox company. See `Unverified_Assumptions.md` Q3/Q4.

## Related documents

`03_TRANSACTIONS/Voucher_Overview.md` · `08_TECHNICAL_ANALYSIS/Transaction_Lifecycle.md` · `10_REQUIREMENTS/Business_Rules.md`
