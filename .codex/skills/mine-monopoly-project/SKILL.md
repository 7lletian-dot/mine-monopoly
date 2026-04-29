---
name: mine-monopoly-project
description: Use when modifying, testing, debugging, or documenting this mine-monopoly repo, especially Docker/MySQL setup, LAN mobile play, PeerJS room flow, submodule commits, role/card/map content expansion, or stale room/mobile layout regressions.
---

# Mine Monopoly Project

## Overview

Use this as the project runbook before touching code in `E:\33\dfw\mine-monopoly`. The repo is a multi-service FatPaper Monopoly fork with nested Git repos, Docker/MySQL data, LAN mobile testing, and dynamic database-driven content.

## First Checks

1. Work from `E:\33\dfw\mine-monopoly`.
2. Check root and submodule status before edits:

```powershell
git status --short
git -C monopoly-client status --short
git -C monopoly-server status --short
git -C monopoly-admin status --short
```

3. Do not revert unrelated dirt. Known recurring dirt: generated `monopoly-admin/auto-imports.d.ts`, untracked planning docs, and submodule pointer changes after client/server commits.
4. Prefer `docs/RUN_MOBILE.md` for the current startup path.

## What To Read

- Local startup, Docker, WSL, LAN, ports, and health checks: read `references/local-runbook.md`.
- Role, card, map, and PRD-inspired content expansion: read `references/content-model.md`.
- Git/submodule commit handling and common workspace traps: read `references/git-and-submodules.md`.

## Project-Specific Pitfalls

- Phone browsers cannot use `127.0.0.1` for desktop services. Keep `global.config.ts` hostname-derived unless intentionally changing deployment mode.
- The room host is still browser/P2P authoritative. Host refresh, close, or stale room IDs are room-flow bugs, not just CSS bugs.
- Existing role animation uses `baseUrl + fileName` resources. JPGs from `E:\33\dfw\素材` are good portraits/design references, not direct walking-animation replacements.
- When the user says gameplay should stay unchanged, treat content expansion as additive data/display work: add selectable roles/maps/cards, but avoid passive hooks and rule changes.
- Chance cards use database `effectCode`; add tests or small typed helpers before expanding persistent effects.
- Current Web economy is closer to `initMoney=20000` and `overMoney=100000`; do not copy PRD-scale 1000-coin numbers without rescaling.
- MySQL data comes from `monopoly.sql`; Docker Desktop must show engine running, and WSL 2 is required on Windows.
- If Docker is down, run static validators/builds and clearly report SQL import/live room smoke as unverified.
- If `rg` fails with access errors on this Windows workspace, fall back to PowerShell file enumeration and `Select-String`.

## Completion Checklist

- Build the touched frontend package with `corepack yarn --cwd <package> build`.
- For content packs, run `node tools/validate-content-expansion.mjs` when present.
- Check server health with `http://127.0.0.1:83/health` and `http://127.0.0.1:84/health` when startup behavior changes.
- Import SQL and run an actual room smoke only when Docker/MySQL is available.
- For mobile changes, verify desktop create-room plus phone join-room on the LAN IP.
- Commit submodule changes inside the submodule first, then commit the updated pointer in the root repo.
