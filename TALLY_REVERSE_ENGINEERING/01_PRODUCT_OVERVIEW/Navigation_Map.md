# Navigation Map

All entries **[OBSERVED]** on 2026-12-11 unless labelled otherwise. Screenshot IDs refer to `09_REVERSE_ENGINEERING/Screenshots/`.

## 1. Global chrome

| Element | Position | Opens | Screenshot |
|---|---|---|---|
| Global search | top centre | `Find details entered in masters and transactions. (Alt+F)` | `01` |
| Notification bell | top right | not opened | `01` |
| `K: Company` | command bar | Company menu | `52` |
| `Y: Data` | command bar | Data menu | `54` |
| `Z: Exchange` | command bar | Exchange menu | `56` |
| `G: Go To` | command bar | List of Reports | `58` |
| `O: Import` | command bar | Import menu | `60` |
| `E: Export` | command bar | Export menu | `62` |
| `M: Share` | command bar | Share menu | `64` |
| `P: Print` | command bar | Print menu | `66` |
| `F1: Help` | command bar | Help menu | `50` |
| `F2` | right rail | Date (Gateway) / Period (elsewhere) | `01`, `21` |
| `F3` | right rail | Company (Gateway) / Select Company | `01`, `21` |

## 2. Gateway menu (centre)

| Label (as rendered) | Hotkey | Target | Status |
|---|---|---|---|
| Create | C | Master creation picker | ⬜ |
| Alter | A | Master alteration picker | ⬜ |
| CHart of Accounts | H | List of Masters | ✅ `31` |
| Vouchers | V | Voucher-type picker | ⬜ |
| Day BooK | K | Day Book report | ⬜ |
| BaNking | N | Banking menu | ✅ `04` |
| Balance Sheet | B | Balance Sheet | ⬜ |
| Profit & Loss A/c | P | P&L | ⬜ |
| Stock Summary | S | Stock Summary | ⬜ |
| Ratio Analysis | R | Ratio Analysis | ⬜ |
| Display More Reports | D | Report catalogue | ✅ `22` |
| DashBoard | B | Dashboard | ⬜ |
| Quit | Q | Quit confirmation | ✅ `02`, `41` |

## 3. Command-bar menus (complete item lists)

### 3.1 `K: Company` (`52`)
```
Create
Alter
ChanGe                       F3
Select                       Alt+F3
SHut                         Ctrl+F3
Edit Log
ONLINE ACCESS
  COnnect
  Disconnect                 (greyed / disabled)
  ConnectiVity Status
  ReMote Access
  Browser Access
CONFIGURE
  Features                   F11
  SEcurity
  TallyVault
  ONline Access
```
> `Edit Log` as a top-level Company item confirms this is the **Edit Log** edition (audit/edit-tracking build).

### 3.2 `Y: Data` (`54`)
```
COMPANY DATA
  Backup & Restore           ▸
  Split                      ▸
TROUBLESHOOTING
  RepAir
  Migrate
  All Exceptions
CONFIGURE
  Configuration
```

### 3.3 `Z: Exchange` (`56`)
```
GST
  Send for e-Way Bill
  All GST Options            ▸
BANKING
  Send Payments
  Get BAlance
  All Banking Options        ▸
Configure
```

### 3.4 `O: Import` (`60`)
```
COMPANY DATA
  Masters
  Transactions
Exceptions
Bank Details
BanK Statement
GST Returns
MAnage                       ▸
CoNfiguration
```

### 3.5 `E: Export` (`62`)
```
REPORTS
  CuRrent                    Ctrl+E
  Others
GST Returns
COMPANY DATA
  Masters
  Transactions
CoNfiguration
```

### 3.6 `M: Share` (`64`)
```
E-MAIL
  CuRrent                    Ctrl+M
  Others
Logout Session
CoNfiguration
WHATSAPP
  Current                    Ctrl+Alt+W
  OTHers
  Manage                     ▸
  Inbox
ConFiguration
```

### 3.7 `P: Print` (`66`)
```
REPORTS
  CuRrent                    Ctrl+P
  Others
InVoice Templates            ▸
CoNfiguration
```

### 3.8 `F1: Help` (`50`)
```
TallyHelp                    Ctrl+F1
What's New
Upgrade
TallyShop
TRoubleshooting              ▸
Settings                     ▸
TDLs & AddOns
ProFile                      (greyed / disabled)
ABout
MANAGE SUBSCRIPTIONS
  My SubsCriptions
EXPLORE MORE PRODUCTS
  TAllyPrime Cloud Access
  Get Started with TallyFra
```

## 4. Back-navigation semantics (critical for automation)

| Context | `ESC` | `Q` | Notes |
|---|---|---|---|
| Inside a report/list (e.g. List of Masters) | returns one level up | leaves the screen | `40` |
| Gateway of Tally | raises `Quit? Yes or No` | raises `Quit? Yes or No` | `41` |
| `Quit?` dialog | inconsistent — `n` is reliable | — | `91` |
| Dropdown menu open | closes menu | closes menu | `84` |

**[OBSERVED]** Tally is a single window; all dialogs, menus and lists are drawn inside the same HWND (`Ganeshji`). There is no separate child-window per screen.

## 5. Keyboard contract (partial, verified)

| Key | Meaning | Evidence |
|---|---|---|
| `Alt+F` | global find | label on screen |
| `F2` | Date (Gateway) / Period (reports) | rail label |
| `F3` / `Alt+F3` / `Ctrl+F3` | Company / Select / Shut | Company menu |
| `F11` | Company Features | Company menu |
| `Ctrl+E` / `Ctrl+P` / `Ctrl+M` / `Ctrl+Alt+W` / `Ctrl+F1` | Export / Print / Email / WhatsApp / Help | menus |
| `ESC` | back | §4 |
| `Q` | quit screen | §4 |

**[UNVERIFIED]** Full accelerator table (arrows, PgUp/PgDn, Ctrl+Enter, Alt+C etc.) — needs a dedicated pass on a report screen.

## 6. Route table for future sessions (copy/paste coordinates)

Window is 1728×972 client pixels at 125% DPI (physical 1728×972; `GetWindowRect` in a DPI-unaware process reports 1382×778).

| Target | Click (x,y) |
|---|---|
| Command bar Company / Data / Exchange / Go To | 262 / 366 / 506 / 775, y=69 |
| Command bar Import / Export / Share / Print / Help | 1081 / 1208 / 1338 / 1464 / 1577, y=69 |
| Gateway: CHart of Accounts | 1122, 381 |
| Gateway: Display More Reports | 1151, 705 |
| Gateway: Balance Sheet | 1128, 613 |
| Gateway: BaNking | 1101, 547 |
