# Workflow Diagrams — Index

Mermaid sources for the seven diagrams required by the project brief. Every diagram is annotated with what is **observed** and what is **inferred/expected**, so the diagrams can be trusted without reading them as screenshots.

| # | File | Diagram type | Evidence level |
|---|---|---|---|
| 1 | `01_Module_Architecture.md` | Overall module architecture | 🟢 modules observed; 🟡 internal layering inferred |
| 2 | `02_Accounting_Transaction_Lifecycle.md` | Voucher state machine | 🟡 structure observed; state transitions partly inferred |
| 3 | `03_Sales_Workflow.md` | Sales process flow | 🟡 screens/fields partly observed; posting mechanics inferred |
| 4 | `04_Purchase_Workflow.md` | Purchase process flow | 🟡 screens/fields partly observed; posting mechanics inferred |
| 5 | `05_GST_Workflow.md` | GST setup → return flow | 🟡 menus observed; statutory steps external/unverified |
| 6 | `06_Financial_Reporting_Data_Flow.md` | Report data pipeline | 🟡 report registry observed; aggregation logic inferred |
| 7 | `07_Module_Dependency_Graph.md` | Cross-module dependency graph | 🟡 dependency edges inferred from data model |

**Conventions used in all diagrams**

| Visual | Meaning |
|---|---|
| solid node + solid arrow | `[OBSERVED]` element or a dependency supported by observed screens/data |
| dashed node + dashed arrow | `[INFERRED]` or `[UNVERIFIED]` — design expectation, not confirmed on this build |
| `(gated)` suffix | module/feature not visible for company `ABC Trader`; assumed hidden by F11 / edition |
| `(voucher type exists; screen not observed)` | the voucher type is present in `Evidence/013_voucher_types.xml`, but its entry screen was never opened |

> ⚠️ These diagrams describe **Tally semantics**, not a proposed schema. The proposed platform schema lives in `08_TECHNICAL_ANALYSIS/Data_Entities.md` and `Entity_Relationships.md`.

**Evidence sources**

- Screens: `09_REVERSE_ENGINEERING/Screenshots/01_initial_state.png`, `31_chart_of_accounts.png`, `22_display_more_reports.png`, `58_goto_menu.png`, `52_company_menu.png`, `66_print_menu.png`, `100_relaunch_state.png`.
- Read-only gateway capability list: `Evidence/010_companies.xml` (master inventory: `LEDGER`, `GROUP`, `VOUCHER`, `STOCKITEM`, `GODOWN`, `COSTCENTRE`, `BUDGET`, `VOUCHERTYPE`, `CURRENCY`, `UNIT`, `TAXCLASSIFICATION`, `GSTCLASSIFICATION`, …).
- Project test dataset (schema reference only): `D:\Project\Tally\TallyPrime_7_Dummy_Company_Test_Suite` `[EXTERNAL — project test data]`.
- Session-2 read-only exports: `Evidence/011_groups.xml` (28 groups), `012_ledgers.xml` (26 ledgers), `013_voucher_types.xml` (24 types), `017_stock_items.xml`, `019_godowns.xml`.

**Syntax validation**

All 9 Mermaid blocks were parsed with `mermaid@11` (Node + jsdom) on 2026-12-12 and reported `ALL MERMAID BLOCKS PARSE` (`flowchart-v2` × 6, `stateDiagram` × 1, `sequence` × 1, plus the second flowchart in file 6). The parse check lives outside the repo (temp dir) because it needs `node_modules`; re-run with:

```
node check.mjs 09_REVERSE_ENGINEERING/Workflow_Diagrams
```

