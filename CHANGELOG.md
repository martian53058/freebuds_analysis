# Changelog

## 2026-12-04 — Source recovery and revalidation
- Recovered exact update_accessory_fw.zip locally and revalidated its SHA-256.
- Re-extracted components 03/04/05 and 06/07/09/0A; all seven payload hashes match the package component table.
- Reclassified the repeated 9C F1 11 CB pattern as SBC audio frames; CRC scan and FFmpeg sample decoding passed.
- Identified component 07 as LittleFS v2.0.
- Revalidated component-05 ARM ELF mapping, task/module strings, predictor arithmetic, quaternion helper cluster and LiteAIRotationPredict descriptor.
- Corrected component-09 FSB Debug UART device ID from the earlier provisional 0 to 4; 115200 baud and /sss path are confirmed. MTS UART binding remains unknown.
- Updated project status, evidence ledger, open questions, firmware manifest and machine-readable research state.

## 2026-12-04 — Initial archive bootstrap
- Created cross-agent entry point and evidence/contribution rules.
- Recovered prior FreeBuds Pro 3 BTFT0018 head-tracking and AT^TSENSOR findings.
- Preserved uncertainty around task entrypoints, address mapping, UART wiring, physical units, live hardware behavior, and phone-side control.
- Added a read-only UART probe and host-side tests.
