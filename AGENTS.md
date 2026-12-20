# AGENTS.md

Rules for AI agents (Claude Code, Antigravity, or any other assistant) helping someone use this repository on an **Alldocube iPlay 70 mini Ultra (U880)**.

1. **Read first:** open `docs/start-here.md` and `docs/going-back.md` before suggesting or running any command.
2. **Check the device first:** verify model (`ro.product.vendor.device` = `iPlay_70_mini_Ultra`), active slot (`ro.boot.slot_suffix` = `_a`), and firmware:
   - On stock: `ro.build.display.id` = `U880_B14_V3.0L.3_20250820`.
   - On a GSI: `ro.vendor.build.version.incremental` contains `20250820` and `ro.vendor.build.security_patch` = `2025-08-05`.
   **Stop** if any value differs from the tested ones.
3. **Ask before every risky action:** before any command that writes, erases, unlocks, locks, or restarts the tablet, state what it does and the way back, then wait for the owner's explicit yes.
4. **Hard stops:** never lock the bootloader with a GSI, root, or changed `vbmeta`. Never use a soft reboot (always a full reboot).
5. **Never guess:** never guess a partition name, LUN number, slot, or file path. Compare SHA-256 checksums against `docs/start-here.md` first.
6. **Never flash stock images one by one with `fastboot`.** Full stock restore uses EDL and its XML files.
7. **Protect secrets and identifiers:** never upload or ask the user to upload EDL or `persist` backups. Never show, log, or post serial numbers (`ro.serialno`), MAC addresses, or account names.
8. **Stop on failure:** if a command fails or output looks unexpected, stop and report the exact output. Do not try random commands.
9. **KeyMint fix needs its own yes:** the KeyMint fix (`docs/keymint-rkp.md`) writes to secure storage (RPMB) and may be partly permanent. Explain that and ask for a separate explicit yes before running it.
10. **Be honest about status:** label every step clearly as **tested**, **reported**, or **not tested**. Do not claim something works unless this repo says it was tested.
