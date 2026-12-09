# Source custody audit and private recovery — 2026-12-09

## 2026-12-09 source custody checkpoint (newest)
- Audited public main at `dcaa1ac684fa463b13be2f80724638e68fc8a8ab`: 201 Git blobs, 100 analysis/disassembly files, only component05 raw and XZ among the 31 expected private source-layer members. Do not equate a local copy with an uploaded copy.
- Recovered the existing 03/04/05 copies and required missing sibling layers privately; verified the archive and package digests, all eight component table hashes, 17 reconstructed LittleFS resources (FFmpeg decode 17/17), and all 31 private bundle members. The private archive `freebuds_pro3_private_source_layers_2026-12-09.zip` (11,075,959 bytes, sha256 `dc25fc862171355379cb6a0b249a4ccdcce6ab9ed9d4cebf17dfdf5f4fa08254`) is retained for the authorized owner. It is not uploaded to public main, nor are access links published.
- Exact paths, lengths, SHA-256 and public presence are in [source custody audit](artifacts/source-custody-audit-2026-12-09.json). `tools/verify_handoff_artifacts.py` refuses missing/mismatched stage artifacts. Verify the private checkout before use. Public raw publication was rejected; do not attempt alternate public upload routes.
- Full local regression with hash-verified 03/04/05: 25 modules, 75 tests, 0 failures/skips/timeouts. [Log](../research/logs/2026-12-09-handoff-full-regression.txt). Hardware status unchanged: actual paired device and capture absent.

## Reproducibility
- Current input SHA-256 values matched historical source-layer manifest; exact 03/04/05 were preserved, and the committed extraction tool reproduced missing sibling layers. LittleFS reader produced 17 root files. The source ZIP was not modified. See the audit for every member's SHA-256.
- Python 3.12.16, Capstone 5.0.6. Host suite: `FBPRO3_COMPONENT05=firmware/components/component_05.bin FBPRO3_COMPONENT04=firmware/components/component_04.bin python tools/run_tests_with_timeout.py --per-module-timeout 60 --overall-timeout 720`.
- Verify an authorized extracted archive using `python tools/verify_handoff_artifacts.py --root /path/to/private-source`.
- Reported source availability is based on private bytes plus public recursive Git tree. It does not increase the real-device completion rate or establish new radio routing. The next hardware stage requires a paired device and official feature-toggle/motion capture.
