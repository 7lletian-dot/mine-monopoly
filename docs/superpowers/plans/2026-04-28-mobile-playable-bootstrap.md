# Mobile Playable Bootstrap Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Get the current open-source `mine-monopoly` project running locally and playable from phones on the same WiFi, with mobile gameplay matching the current desktop project level before character/art expansion.

**Architecture:** Keep the original five-service P2P architecture for this first milestone so we can reach a working game quickly, but do not downgrade the actual game experience. The server-authoritative WebSocket rewrite remains the next milestone after the baseline is playable and testable on mobile.

**Tech Stack:** Vue 3, Vite, Pinia, Three.js, PeerJS, Node.js, Express, TypeORM, MySQL, PowerShell, Docker Desktop or local MySQL.

---

## Context Snapshot

- Local root: `E:\33\dfw\mine-monopoly`
- Requirements source: `E:\33\dfw\清单.md`
- Character images: `E:\33\dfw\素材\*.jpg`; explicitly out of scope for this milestone.
- Current branch: `main-p2p`
- Submodules now initialized: `monopoly-client`, `monopoly-server`, `monopoly-admin`, `fatpaper-login`, `fatpaper-user-server`
- Current machine has Node `v24.15.0`, but no `yarn`, no `docker`, and no `mysql` command available.
- `monopoly-client/index.html` already has a viewport meta tag.
- Root `global.config.ts` currently hardcodes `FATPAPER_DOMAIN = "localhost"`, which blocks phone access unless changed.
- The current game logic still runs inside the room host browser through `monopoly-client/src/classes/worker/GameProcessWorker.ts`.
- `monopoly-server/src/classes/RoomRouter.ts` uses WebSocket only to map room IDs to host PeerJS IDs; it is not yet server-authoritative gameplay.

## File Structure

- Modify `global.config.ts`: make browser clients use the current page hostname so phones can call APIs on the computer's LAN IP.
- Modify `monopoly-client/src/views/room/room.vue`: make the room/lobby page usable on narrow screens.
- Modify `monopoly-client/src/views/game/game.vue`: reposition in-game HUD for mobile.
- Modify `monopoly-client/src/views/game/components/dices.vue`: shrink the dice canvas on mobile.
- Modify `monopoly-client/src/views/game/components/chance-card-container.vue`: make cards horizontally scrollable on mobile.
- Modify `monopoly-client/src/views/game/components/player-container.vue`: show player cards as a compact horizontal strip on mobile.
- Modify `monopoly-client/src/components/utils/fp-message-box/fp-message-box.vue`: make buy/upgrade/confirm dialogs fit mobile screens.
- Create `docs/RUN_MOBILE.md`: document the exact local and LAN startup path after the project is proven runnable.

## Milestone Boundary

This plan intentionally does not merge the five services, does not remove PeerJS, and does not move gameplay into `monopoly-server`. Those are larger architecture changes and should start only after the current game can be launched, observed, and tested on mobile.

## Mobile Parity Bar

The mobile version is considered acceptable only if it keeps the same current project level:

- 3D board renders and can be rotated/zoomed/tapped on phone.
- Existing Spine role animations load and play in-game.
- Dice animation and dice result flow work on phone.
- Room creation, room joining, role/color selection, ready state, map selection, and game start work.
- Core gameplay loop works: roll dice, move, trigger arrival event, buy/skip property, build house, pay rent, use existing chance cards, switch turns, and finish/leave room.
- Existing music/chat/status overlays must not block the main mobile flow; they may be collapsed or moved, but not removed as features.
- Mobile changes must be responsive layout and touch improvements, not a simplified replacement UI.

---

### Task 1: Tooling And Dependency Baseline

**Files:**
- Modify: none
- Create: none
- Test: terminal checks only

- [ ] **Step 1: Verify submodules are present**

Run from `E:\33\dfw\mine-monopoly`:

```powershell
git submodule status
```

Expected: every line starts with a commit hash, not `-`.

- [ ] **Step 2: Enable Yarn 1 through Corepack**

Run:

```powershell
corepack enable
corepack prepare yarn@1.22.22 --activate
yarn.cmd -v
```

Expected: `1.22.22`. Use `yarn.cmd` on Windows so PowerShell execution policy does not block `yarn.ps1`.

- [ ] **Step 3: Install dependencies in all five subprojects**

Run:

```powershell
$projects = @(
  "fatpaper-login",
  "fatpaper-user-server",
  "monopoly-admin",
  "monopoly-client",
  "monopoly-server"
)

foreach ($project in $projects) {
  Push-Location $project
  yarn.cmd install --frozen-lockfile
  Pop-Location
}
```

Expected: each project finishes with `Done` and has a `node_modules` directory.

- [ ] **Step 4: Check Node compatibility before debugging app code**

Run:

```powershell
node -v
```

Expected: Node 18, 20, or 24. If dependency install or Vite startup fails on Node 24, install Node 20 LTS and rerun Step 3 before changing source code.

---

### Task 2: Database Startup And Demo Data

**Files:**
- Modify: none
- Create: none
- Test: `fatpaper_user` and `monopoly` schemas exist, and `monopoly` contains demo maps/cards/models.

- [ ] **Step 1: Start MySQL**

Recommended route for this repo on Windows is Docker Desktop because `docker-compose-local.yml` already contains MySQL wiring.

After Docker Desktop is installed and running, run:

```powershell
docker compose -f docker-compose-local.yml up -d mysql
```

Expected: `mysql` container starts and becomes healthy.

- [ ] **Step 2: Create databases**

Run:

```powershell
docker exec -i mysql mysql -uroot -proot -e "CREATE DATABASE IF NOT EXISTS monopoly; CREATE DATABASE IF NOT EXISTS fatpaper_user;"
```

Expected: command exits without error.

- [ ] **Step 3: Import demo game data**

Run:

```powershell
Get-Content .\monopoly.sql -Raw | docker exec -i mysql mysql -uroot -proot monopoly
```

Expected: command exits without error. This imports the demo map, model, role, event, property, and chance-card data used by the client/admin.

- [ ] **Step 4: Verify demo data is present**

Run:

```powershell
docker exec -i mysql mysql -uroot -proot -e "SELECT COUNT(*) AS maps FROM monopoly.map; SELECT COUNT(*) AS roles FROM monopoly.role; SELECT COUNT(*) AS cards FROM monopoly.chance_card;"
```

Expected: all three counts are greater than `0`.

---

### Task 3: LAN Host Configuration

**Files:**
- Modify: `global.config.ts`
- Test: phone can request `http://<computer-ip>:84/health` and open `http://<computer-ip>:80`

- [ ] **Step 1: Replace the hardcoded host with browser hostname detection**

Replace the first line of `global.config.ts`:

```ts
export const FATPAPER_DOMAIN = "localhost"; //域名: 登录跳转的时候会用到
```

with:

```ts
const browserHost =
	typeof window !== "undefined" && window.location.hostname ? window.location.hostname : "localhost";

export const FATPAPER_DOMAIN = browserHost; //域名: 登录跳转的时候会用到
```

Expected: desktop `localhost` still works, and phone visits to `http://192.168.x.x:80` make the client call `192.168.x.x:83`, `192.168.x.x:84`, and `192.168.x.x:85` instead of `localhost`.

- [ ] **Step 2: Find the computer LAN IP**

Run:

```powershell
Get-NetIPAddress -AddressFamily IPv4 |
  Where-Object { $_.IPAddress -like "192.168.*" -or $_.IPAddress -like "10.*" -or $_.IPAddress -like "172.*" } |
  Select-Object IPAddress, InterfaceAlias
```

Expected: one WiFi or Ethernet address, for example `192.168.1.100`.

- [ ] **Step 3: Verify LAN health endpoints after services are running**

Replace `192.168.1.100` with the IP from Step 2:

```powershell
Invoke-WebRequest http://192.168.1.100:83/health -UseBasicParsing
Invoke-WebRequest http://192.168.1.100:84/health -UseBasicParsing
```

Expected: both return HTTP `200`.

- [ ] **Step 4: Commit the hostname detection change**

Run:

```powershell
git add global.config.ts
git commit -m "fix: derive dev host from browser location"
```

Expected: one commit containing only `global.config.ts`.

---

### Task 4: Start The Original Game Stack

**Files:**
- Modify: none
- Create: none
- Test: all local services respond from the computer

- [ ] **Step 1: Start user server**

Run:

```powershell
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\33\dfw\mine-monopoly\fatpaper-user-server'; yarn.cmd dev"
```

Expected: user server logs `数据库连接成功` and `API服务启动成功 83端口`.

- [ ] **Step 2: Start monopoly server**

Run:

```powershell
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\33\dfw\mine-monopoly\monopoly-server'; yarn.cmd dev"
```

Expected: monopoly server logs `API服务启动成功 84端口` and `ICE服务启动成功 85端口`.

- [ ] **Step 3: Start login, client, and admin**

Run:

```powershell
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\33\dfw\mine-monopoly\fatpaper-login'; yarn.cmd dev"
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\33\dfw\mine-monopoly\monopoly-client'; yarn.cmd dev"
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\33\dfw\mine-monopoly\monopoly-admin'; yarn.cmd dev"
```

Expected:

```text
fatpaper-login: http://localhost:81
monopoly-client: http://localhost:80
monopoly-admin: http://localhost:82
```

- [ ] **Step 4: Verify desktop flow**

Open:

```text
http://localhost:80
```

Expected flow: register or log in, enter lobby, create a room, select an existing map, and see player/room controls without console-blocking errors.

---

### Task 5: Mobile Room Page Layout

**Files:**
- Modify: `monopoly-client/src/views/room/room.vue`
- Test: room page works at 390x844 and 844x390 viewports

- [ ] **Step 1: Add responsive room layout styles**

Append this block at the end of the existing `<style lang="scss" scoped>` in `monopoly-client/src/views/room/room.vue`:

```scss
@media (max-width: 768px), (pointer: coarse) {
	.room-page {
		width: 100vw;
		height: 100dvh;
		padding: max(0.6rem, env(safe-area-inset-top)) 0.6rem max(0.6rem, env(safe-area-inset-bottom));
		flex-direction: column;
		gap: 0.6rem;
		overflow-y: auto;
	}

	.room-page > .left-container {
		width: 100%;
		margin-right: 0;
		flex: 0 0 auto;
		min-height: min-content;
	}

	.room-page > .right-container {
		width: 100%;
		min-height: 12rem;
		flex: 0 0 auto;
	}

	.room-page > .right-container > .player-list-container {
		grid-template-columns: repeat(2, minmax(0, 1fr));
		grid-template-rows: none;
	}

	.room-topbar,
	.room-footbar {
		min-height: 2.8rem;
		height: auto;
		line-height: 1.2;
	}

	.room-topbar > .leave-room-button,
	.room-footbar > .ready-button {
		min-height: 2.8rem;
	}

	.room-Id {
		flex-wrap: wrap;
		gap: 0.4rem;
	}

	.map-preview-inroom {
		height: min(42vh, 15rem);
	}

	.map-option {
		max-height: 34vh;
		overflow-y: auto;
	}

	.map-option > .options {
		align-items: flex-start;
		gap: 0.5rem;
		padding: 0 0.4rem;
	}

	.map-option > .options > span {
		width: 5rem;
		flex: 0 0 5rem;
	}
}

@media (max-width: 480px) {
	.room-page > .right-container > .player-list-container {
		grid-template-columns: 1fr;
	}
}
```

- [ ] **Step 2: Run client build check**

Run:

```powershell
cd E:\33\dfw\mine-monopoly\monopoly-client
yarn.cmd build
```

Expected: Vite build completes without Sass or TypeScript errors.

- [ ] **Step 3: Commit room mobile layout**

Run:

```powershell
git add monopoly-client/src/views/room/room.vue
git commit -m "fix: adapt room page for mobile screens"
```

Expected: one commit containing only `monopoly-client/src/views/room/room.vue`.

---

### Task 6: Mobile Game HUD Layout

**Files:**
- Modify: `monopoly-client/src/views/game/game.vue`
- Modify: `monopoly-client/src/views/game/components/dices.vue`
- Modify: `monopoly-client/src/views/game/components/chance-card-container.vue`
- Modify: `monopoly-client/src/views/game/components/player-container.vue`
- Modify: `monopoly-client/src/components/utils/fp-message-box/fp-message-box.vue`
- Test: game HUD remains usable without covering the 3D board or dice controls on mobile

- [ ] **Step 1: Add mobile HUD positioning**

Append this block to `monopoly-client/src/views/game/game.vue`:

```scss
@media (max-width: 768px), (pointer: coarse) {
	.game-page {
		height: 100dvh;
		overflow: hidden;
		touch-action: none;
	}

	.ui-container .ui-item.progress-bar {
		display: none;
	}

	.ui-container .ui-item.round-info {
		top: env(safe-area-inset-top);
		max-width: calc(100vw - 7rem);
	}

	.ui-container .ui-item.player-contianer {
		top: max(3.2rem, calc(env(safe-area-inset-top) + 3.2rem));
		left: 0.5rem;
		right: 0.5rem;
	}

	.ui-container .ui-item.chance-card-container {
		left: 0;
		right: 0;
		bottom: calc(env(safe-area-inset-bottom) + 0.35rem);
		width: 100%;
		transform: none;
		display: flex;
		justify-content: center;
	}

	.ui-container .ui-item.dice {
		right: max(0.45rem, env(safe-area-inset-right));
		bottom: calc(env(safe-area-inset-bottom) + 0.45rem);
	}
}
```

- [ ] **Step 2: Shrink the dice canvas on mobile**

Append this block to `monopoly-client/src/views/game/components/dices.vue`:

```scss
@media (max-width: 768px), (pointer: coarse) {
	.dice-button {
		width: min(42vw, 9rem) !important;
		height: min(26vw, 5.8rem) !important;
		border-width: 0.3rem;
		border-radius: 1.2rem;
	}
}
```

- [ ] **Step 3: Make chance cards horizontally scrollable on mobile**

Append this block to `monopoly-client/src/views/game/components/chance-card-container.vue`:

```scss
@media (max-width: 768px), (pointer: coarse) {
	.chance-card-container-vue {
		width: 100vw;
		height: 8.5rem;
		justify-content: flex-start;
		overflow-x: auto;
		overflow-y: hidden;
		padding: 0.4rem 5.8rem 0.4rem 0.6rem;
		scroll-snap-type: x proximity;
		box-sizing: border-box;
	}

	.chance-card-container-vue .chance-card-item {
		position: relative;
		flex: 0 0 auto;
		margin-right: -3rem;
		transform: none !important;
		transform-origin: center !important;
		scroll-snap-align: start;
	}

	.chance-card-container-vue > .tips {
		left: 0.6rem;
		right: 6.2rem;
		bottom: 0;
		max-width: calc(100vw - 6.8rem);
		overflow: hidden;
		text-overflow: ellipsis;
	}
}
```

- [ ] **Step 4: Make player cards a top horizontal strip**

Append this block to `monopoly-client/src/views/game/components/player-container.vue`:

```scss
@media (max-width: 768px), (pointer: coarse) {
	.player-container {
		max-width: 100%;
		flex-direction: row;
		justify-content: flex-start;
		align-items: stretch;
		gap: 0.35rem;
		overflow-x: auto;
		padding: 0.25rem 0.4rem;
		box-sizing: border-box;
	}

	.player-container > .tips {
		display: none;
	}
}
```

- [ ] **Step 5: Make confirm dialogs fit mobile**

Append this block to `monopoly-client/src/components/utils/fp-message-box/fp-message-box.vue`:

```scss
@media (max-width: 768px), (pointer: coarse) {
	.fp-message-box__overlay > .fp-message-box {
		width: calc(100vw - 1.2rem);
		min-width: 0;
		min-height: 0;
		max-height: calc(100dvh - 1.2rem);
	}

	.fp-message-box__content {
		overflow-y: auto;
	}

	.fp-message-box__footer {
		display: flex;
		gap: 0.5rem;
	}

	.fp-message-box__footer > button {
		float: none;
		flex: 1;
		min-height: 2.8rem;
		margin-left: 0;
	}
}
```

- [ ] **Step 6: Run client build check**

Run:

```powershell
cd E:\33\dfw\mine-monopoly\monopoly-client
yarn.cmd build
```

Expected: Vite build completes without Sass or TypeScript errors.

- [ ] **Step 7: Commit mobile game HUD changes**

Run:

```powershell
git add `
  monopoly-client/src/views/game/game.vue `
  monopoly-client/src/views/game/components/dices.vue `
  monopoly-client/src/views/game/components/chance-card-container.vue `
  monopoly-client/src/views/game/components/player-container.vue `
  monopoly-client/src/components/utils/fp-message-box/fp-message-box.vue
git commit -m "fix: adapt game controls for mobile play"
```

Expected: one commit containing only the mobile HUD files.

---

### Task 7: Mobile Parity Smoke Test

**Files:**
- Modify: none
- Create: none
- Test: one computer host and at least one phone client complete the same core game flow as the current desktop project

- [ ] **Step 1: Open desktop client**

Open:

```text
http://localhost:80
```

Expected: desktop can log in, create a room, and select a map.

- [ ] **Step 2: Open phone client on the same WiFi**

Replace `192.168.1.100` with the computer LAN IP:

```text
http://192.168.1.100:80
```

Expected: phone loads the client page and does not try to call `localhost` in network requests.

- [ ] **Step 3: Join the desktop-created room from phone**

Use the room ID shown on desktop.

Expected: phone enters the same room, appears in the player list, can choose a role/color, and can toggle ready.

- [ ] **Step 4: Start a game with desktop as host**

Expected: the game scene loads on both desktop and phone, the phone can rotate/zoom the board, and the dice button is tappable.

- [ ] **Step 5: Verify first playable loop**

Expected loop:

```text
start game -> roll dice -> move character -> land on map item -> buy or skip property -> next player turn
```

- [ ] **Step 6: Verify current-feature parity on phone**

Expected checks:

```text
3D board visible and interactive
existing role animation visible
dice animation visible
room player list visible
map preview usable
property buy/skip dialog usable
house/build action dialog usable when conditions allow
chance card strip visible and tappable when cards exist
music/chat/status controls do not cover dice or dialogs
```

- [ ] **Step 7: Record blockers**

Create or update `docs/RUN_MOBILE.md` with exact failures and fixes. Use this format:

````markdown
# Mobile Run Notes

## Verified Environment

- Windows:
- Node:
- Yarn:
- MySQL route:
- Computer LAN IP:

## Startup Commands

```powershell
# commands that worked on this machine
```

## Mobile Test Result

- Desktop URL:
- Phone URL:
- Room flow:
- First game loop:

## Known Blockers

- Issue:
- Fix:
```
````

---

### Task 8: Write The Mobile Run Guide

**Files:**
- Create: `docs/RUN_MOBILE.md`
- Test: a fresh terminal can follow the guide and reach the client URLs

- [ ] **Step 1: Create the guide**

Create `docs/RUN_MOBILE.md`:

````markdown
# Mobile Run Guide

## Goal

Run FatPaper Monopoly on a computer and join from phones on the same WiFi.

## Services

- Client: `http://<computer-ip>:80`
- Login: `http://<computer-ip>:81`
- Admin: `http://<computer-ip>:82`
- User server: `http://<computer-ip>:83`
- Monopoly server: `http://<computer-ip>:84`
- PeerJS server: `<computer-ip>:85`
- MySQL: `localhost:3306`

## First-Time Setup

```powershell
corepack enable
corepack prepare yarn@1.22.22 --activate

$projects = @(
  "fatpaper-login",
  "fatpaper-user-server",
  "monopoly-admin",
  "monopoly-client",
  "monopoly-server"
)

foreach ($project in $projects) {
  Push-Location $project
  yarn.cmd install --frozen-lockfile
  Pop-Location
}
```

## Database With Docker Desktop

```powershell
docker compose -f docker-compose-local.yml up -d mysql
docker exec -i mysql mysql -uroot -proot -e "CREATE DATABASE IF NOT EXISTS monopoly; CREATE DATABASE IF NOT EXISTS fatpaper_user;"
Get-Content .\monopoly.sql -Raw | docker exec -i mysql mysql -uroot -proot monopoly
```

## Start Services

```powershell
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\33\dfw\mine-monopoly\fatpaper-user-server'; yarn.cmd dev"
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\33\dfw\mine-monopoly\monopoly-server'; yarn.cmd dev"
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\33\dfw\mine-monopoly\fatpaper-login'; yarn.cmd dev"
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\33\dfw\mine-monopoly\monopoly-client'; yarn.cmd dev"
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\33\dfw\mine-monopoly\monopoly-admin'; yarn.cmd dev"
```

## Find Computer IP

```powershell
Get-NetIPAddress -AddressFamily IPv4 |
  Where-Object { $_.IPAddress -like "192.168.*" -or $_.IPAddress -like "10.*" -or $_.IPAddress -like "172.*" } |
  Select-Object IPAddress, InterfaceAlias
```

## Phone Test

Open `http://<computer-ip>:80` on the phone.

Use the computer as the room creator for the first test. The original P2P version is most stable when the desktop browser acts as host.
```
````

- [ ] **Step 2: Commit the guide**

Run:

```powershell
git add docs/RUN_MOBILE.md
git commit -m "docs: add mobile run guide"
```

Expected: one documentation commit.

---

## Self-Review

**Spec coverage:** This plan covers the immediate request: initialize the open-source repo, run the current project, make it reachable from phones, and apply the first mobile layout fixes. It intentionally excludes the three new character images, new card content, repository consolidation, and server-authoritative gameplay migration.

**Placeholder scan:** The plan uses concrete commands, exact file paths, and explicit code blocks for every proposed source change.

**Type consistency:** The only TypeScript change in this milestone is `global.config.ts`, where `FATPAPER_DOMAIN` remains a string export consumed by existing client/server imports.

## Next Milestone After This Plan

After mobile smoke testing passes, write a second plan for the architecture migration: user-server merge, login merge, shared interfaces, server-side room/game state, and replacing PeerJS gameplay traffic with WebSocket messages.
