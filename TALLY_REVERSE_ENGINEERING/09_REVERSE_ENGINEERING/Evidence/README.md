# Evidence — Read-only Tally HTTP/XML exports

These files are the raw responses used as evidence in the documentation. They were produced on **2026-12-12** against `ABC Trader` on the installed `TallyPrime Edit Log` build.

## How they were produced

```
POST http://localhost:9000
Content-Type: text/xml

<ENVELOPE>
  <HEADER>
    <VERSION>1</VERSION>
    <TALLYREQUEST>Export Data</TALLYREQUEST>
    <TYPE>Collection</TYPE>
    <ID>{collection name}</ID>
  </HEADER>
  <BODY>
    <DESC>
      <STATICVARIABLES>
        <SVCURRENTCOMPANY>ABC Trader</SVCURRENTCOMPANY>
        <SVFROMDATE>20260401</SVFROMDATE>
        <SVTODATE>20270331</SVTODATE>
      </STATICVARIABLES>
    </DESC>
  </BODY>
</ENVELOPE>
```

Helper: `../scripts/tally_export.ps1`.

## Safety statement

Every request used `TALLYREQUEST=Export Data` only. **No** `Import Data`, `Execute`, ODBC write, voucher creation, master alteration, or direct data-file parsing was performed. The gateway is a documented Tally integration surface, not a security bypass.

## Files

| File | Collection | What it proves |
|---|---|---|
| `010_companies.xml` | List of Companies | Company `ABC Trader` is loaded; gateway master inventory (`CMPINFO`) lists all master families |
| `011_groups.xml` | List of Groups | 28 reserved groups, each with `PARENT` and `PRIMARYGRPPARENT`; 15 primaries use the `\u0004 Primary` sentinel |
| `011_groups_sanitized.xml` | (derived) | Same bytes with control characters replaced by `|`, so the file parses as XML. **Not** a Tally export — a convenience copy |
| `012_ledgers.xml` | List of Ledgers | 26 ledgers incl. `Input/Output CGST` and `Input/Output SGST`; **no IGST ledger** |
| `013_voucher_types.xml` | List of Voucher Types | 24 voucher types incl. orders, job work, payroll, attendance, memorandum |
| `017_stock_items.xml` | List of Stock Items | 5 IT-peripheral items |
| `019_godowns.xml` | List of Godowns | 1 godown: `Main Location` |

## Notable technical finding — Tally's XML is not always well-formed

`011_groups.xml` **fails to parse** as XML (`hexadecimal value 0x03 is an invalid character`) because Tally writes raw control characters into string fields. In `PARENTSTRUCTURE` the payload is:

```
0x03 Bank Accounts 0x03 0x03 Current Assets 0x03
```

So `0x03` (ETX) is a **list/item separator** and a doubled `0x03 0x03` marks a **path-segment boundary**. The same byte appears in `PARENT` as the `\u0004 Primary` sentinel prefix (Tally renders it as an unprintable char).

Consequences:

- Any consumer must sanitize control characters before parsing, or use a lenient parser.
- `PARENTSTRUCTURE` is a **serialized path**, not a plain string — it duplicates `PARENT`/`PRIMARYGRPPARENT` in a denormalised form.
- Do not assume Tally's "XML" is spec-compliant; validate before trusting field boundaries.

## Known limitations of this evidence

- Collections return **minimal fields** (names, and for groups the parent). Balances, `PARENT` of ledgers, units, valuation and other detail are **not** included.
- These are **collection** exports, not report exports. Report requests (`Trial Balance`, `Balance Sheet`, `P&L`, `Day Book`, `Stock Summary`) **timed out** on this host and were removed from this folder rather than kept as misleading empty files.
- If a company is not loaded (e.g. the Licence screen is showing), the same requests return empty collections with all counts `0`. Confirm the Gateway is visible before trusting an export.
- A timed-out request can wedge Tally's export worker; the UI stays responsive. Restarting the app recovers it.
