# Changelog

All notable changes to the Grabit Launcher plugin.

## [2.0.1] - 2026-12-04

### Fixed

- Menu panel: the gap between the header and the options no longer stretches, so the options start directly under the header and the scroll only appears when the content exceeds `max_height`.

## [2.0.0] - 2026-12-02

Requires Noctalia plugin API 47. grabit 0.9.0 or newer is recommended; core capture and recording still work on 0.8.0.

### Added

- Capability probe: reads `grabit -V` and publishes `version` plus a `caps` map (settings, history, upload page, tray, all-monitor capture, OCR show), so the menu and settings hub only offer supported entries. Users below 0.9.0 get a one-time update notification.
- Expanded mode menu: window copy/upload, delayed region (3s), all monitors, OCR + show, OCR + translate + show, pin window, and a pin interactivity toggle (clickable/click-through).
- Context-aware recording controls: start, record monitor, and record without upload while idle; pause/stop while recording; resume/stop while paused.
- History and upload shortcuts: upload files, history, OCR history, copy last link/file, open last, test upload service, and a persistent tray toggle.
- Native settings hub with pages for General, Capture, Region, Editor, Recording, OCR, Uploads, Keybinds, Plugins, Appearance, and Cards, plus config folder and log file access.
- New IPC events: `settings-native`, `history`, `history-ocr`, `history-copy`, `history-open`, `upload-file`, `sxcu`, `test-upload`, and `tray`.
- Table payloads for `capture` and `record` with `delay_ms`, `delay_secs`, `service`, `monitor`, `format`, `filename`, `cursor`, `no_last`, `edit`, `chunked`, `show`, `no_copy`, `no_upload`, and `no_tray`.
- PID fallback to `/tmp/grabit-<uid>/grabit_recording.pid` when `XDG_RUNTIME_DIR` is unset.

### Changed

- The settings panel is now a hub that opens `grabit settings <page>`; the plugin no longer reads or writes grabit's TOML config.
- Middle-click and scroll captures now work while a recording is active; only the pending state blocks them.
- Menu and settings panels size to their content, with a scroll fallback, and the menu uses a gear icon in the header instead of a Settings row.
- Panels close before opening native settings, history, upload, tray, or tool windows.
- The settings hub shows an install link and a download-page button when grabit is missing, and the README now explains what grabit is and where to install it.
- Plugin API raised to 47; panel `max_height` is 690 for the menu and 650 for settings, fitting a 768 px screen with a 28 px bar.
- Tags updated for history, upload, and tray.

### Removed

- The built-in config editor (`grabit set`/`grabit unset` mirroring). grabit's native settings is the single source of truth.
- The `indicator` service and recording overlay layer. grabit 0.9.0 renders its own recording border, control bar, and tray icon.

### Fixed

- The settings hub no longer pushes the third button in a row past the panel edge.
- The menu and settings panels no longer cut through the last row or show a half-height hover highlight.
- Captures are no longer dropped while a recording is running.

Earlier 1.x releases were published before this changelog existed.
