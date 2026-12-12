# Limitations

## 1. Tooling limitations (this environment)

### 1.1 REA native-UI observation is unavailable on Windows
- `observe_native_ui` and `capture_native_ui_scenario` report `unsupported_host`: *"Native macOS utilities require macOS."*
- `capture_process_scenario`, `inspect_binary_layout`, `start_gdb_session` are likewise macOS/Linux-only here.
- **Consequence:** no accessibility tree, no REA-managed screenshots, no element-level selectors.

### 1.2 No accessibility tree in the target
- Tally exposes **one** UIA node for the entire application (custom-drawn surface).
- **Consequence:** every screen must be interpreted visually; text extraction is OCR/vision-only; there are no stable element IDs.

### 1.3 Input delivery is fragile
- Synthetic `PostMessage` keys are partially ignored; `SendKeys` requires the window to be foreground and can leak to other apps if focus changes.
- **Mitigation adopted:** verified mouse clicks (`WindowFromPoint` must resolve to PID 760) + `PrintWindow` capture; keystroke guard refuses `ENTER` and requires explicit `-ConfirmOkay` for `y`/`n`.

### 1.4 Coordinate coupling
- All click coordinates are tied to a 1728×972 client area at 125% DPI. Resizing or DPI change invalidates the route table in `Navigation_Map.md`.

## 2. Scope limitations (deliberate)

| Limitation | Reason |
|---|---|
| No master or voucher was created/altered/deleted | Safety rules in the brief |
| No company configuration was changed (F11 untouched) | "Do not alter existing company configurations" |
| Internal data files were **not** parsed | Brief: do not assume DB access; only names/sizes inspected |
| No ODBC/HTTP payload was sent to port 9000 | Would be a data-access operation, not observation |
| Payroll, cost centres, budgets, interest, multi-currency not explored | Not reachable from observed menus yet |
| Reports not opened | Session 1 scope was structural reconnaissance |

## 3. Evidence limitations

- Screenshots are captured via `PrintWindow(PW_RENDERFULLCONTENT)`. This reliably captures the Tally canvas, but **transient tooltips, hover highlights and caret positions** may be omitted.
- Two captures (`11_goto_menu.png`, `12_back_from_goto.png`) were produced by a keystroke method that Tally partially ignored; they are retained as *negative evidence* but must not be used as feature evidence.
- The About dialog / exact release name was not captured, so **"TallyPrime 7.0" remains unverified**.
- No OCR pass was run; all text was read visually by the agent. Long lists scrolled off-screen (e.g. List of Reports shows "19 ▼") are **incomplete**.

## 4. Interpretive limitations

- Menu labels use Tally's idiosyncratic capitalisation to mark accelerators (e.g. `StatutOry Reports`). These were transcribed verbatim; the capital letter is an accelerator hint, not a typo.
- Presence of a menu item does **not** prove a feature is usable in this edition/company (e.g. `Disconnect` and `ProFile` are greyed out).
- "Educational" edition behaviour (limits, watermarks) was not tested.

## 5. What would remove these limitations

1. A **sandbox company** dedicated to reverse engineering, with written approval to create vouchers → unlocks the entire transaction and report evidence base.
2. Running the capture harness on the **same resolution/DPI** each session, or adding an automatic scale factor to the click helper.
3. Reading the **official Tally documentation** for nomenclature cross-checking (must be labelled `[EXTERNAL]`).
4. An **OCR post-processor** over the PNG corpus to build a searchable text index for long lists.

---

## 6. Session-2 method notes

### 6.1 OCR is a locator, not a transcriber
- Windows OCR returns text plus bounding boxes, which is enough to *find* a UI element and click it.
- It misreads small-font labels (`Day 800K`, `Fl: Help`, `Profit & Loss Alc`).
- **Rule:** verbatim labels in documentation come from visually verified screenshots; OCR is used for navigation and corroboration.

### 6.2 The HTTP/XML gateway is a partial evidence channel
- `POST http://localhost:9000` with `TALLYREQUEST=Export Data` returns real, text-searchable data.
- It works **only when a company is loaded**; on the Licence screen every collection is empty with all counts `0`.
- Collections return **minimal fields** — e.g. `List of Ledgers` gives names only, not parent or balance.
- Some requests (`List of Units`, `Trial Balance`, `Balance Sheet`) **time out** and can wedge the export worker until the app restarts.
- Report content therefore still has to be captured from the UI.

### 6.3 Window geometry is not stable
- Session 1 ran at 1728 × 972; session 2 at 1920 × 1080.
- Hard-coded click coordinates from one session are invalid in the other.
- Mitigation: re-survey on launch, or compute click points from OCR boxes.

### 6.4 Licence screen is part of the observable product
- A relaunch with the Gateway Server (`:9999`) down shows a Licence/EDU screen before the Gateway.
- This is useful evidence for edition behaviour, but it also means automation must wait for, and handle, this screen.

### 6.5 Additional limitations introduced in session 2
- The Read-only export cannot see **inactive** masters if the collection filters them (unverified).
- No export yet proves **balances** or **voucher data**; the collection definitions used were inventory-only.
- A partially interrupted HTTP request can leave Tally's export worker unresponsive without affecting the UI — a restart is the recovery.
