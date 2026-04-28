# Content Expansion Roadmap Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Expand the current mobile-playable baseline with three new playable characters, richer chance/prop cards, and one improved 44-tile themed map while preserving the current local P2P architecture.

**Architecture:** Keep the existing Vue 3 client, Express/TypeORM server, MySQL content store, and PeerJS room flow. Add content through database seeds and admin-compatible metadata first, then introduce small typed rule helpers for character passives and persistent card effects so the game does not become a pile of unsafe one-off scripts.

**Tech Stack:** Vue 3, Vite, Pinia, Three.js, PeerJS, Node.js, Express, TypeORM, MySQL, Docker Desktop, PowerShell.

---

## File Structure

- Create: `docs/content/character-expansion.md` - final names, personalities, abilities, source assets, and acceptance checks for the three new characters.
- Create: `docs/content/card-expansion.md` - first 12 card designs, effect categories, balance numbers, and manual test cases.
- Create: `docs/content/map-sweet-mine-town.md` - 44-tile layout, tile type distribution, event placement, and map import notes.
- Create: `docs/content/sql/2026-04-28-content-expansion.sql` - repeatable SQL seed for new roles, cards, map shell, and map-card bindings.
- Modify: `monopoly-server/src/db/entities/role.ts` - add optional character gameplay metadata after the content shape is approved.
- Modify: `monopoly-client/src/interfaces/bace.ts` - mirror optional role gameplay metadata on the client.
- Create: `monopoly-client/src/classes/worker/role-passives.ts` - pure helpers for role passive calculations.
- Modify: `monopoly-client/src/classes/worker/GameProcessWorker.ts` - call passive helpers from toll, purchase, upgrade, dice, and card resolution points.
- Modify: `monopoly-client/src/views/room/index.vue` - show character ability text on room role cards.
- Modify: `monopoly-admin/src/components/code-editor/base-interface.d.ts` - expose new role/card state types to card scripts when needed.
- Modify: `docs/RUN_MOBILE.md` - add import and smoke-test instructions for the content pack.

## Task 1: Inventory Current Content

**Files:**
- Create: `docs/content/current-content-inventory.md`
- Read: `monopoly-server/src/db/entities/role.ts`
- Read: `monopoly-server/src/db/entities/chanceCard.ts`
- Read: `monopoly-server/src/db/entities/map.ts`
- Read: `monopoly-server/src/db/entities/mapItem.ts`

- [ ] **Step 1: Export current role, card, and map counts**

Run:

```powershell
docker exec mysql sh -lc "mysql -uroot -proot monopoly -e \"SELECT COUNT(*) AS roles FROM role; SELECT COUNT(*) AS cards FROM chance_card; SELECT COUNT(*) AS maps FROM map; SELECT COUNT(*) AS map_items FROM map_item;\""
```

Expected: four result tables showing the current counts.

- [ ] **Step 2: Export readable content names**

Run:

```powershell
docker exec mysql sh -lc "mysql -uroot -proot monopoly -e \"SELECT roleName, fileName, color FROM role ORDER BY create_time; SELECT name, type, color FROM chance_card ORDER BY create_time; SELECT name, inUse FROM map ORDER BY create_time;\""
```

Expected: role names, chance card names, and map names print without SQL errors.

- [ ] **Step 3: Create the inventory document**

Create `docs/content/current-content-inventory.md` with this structure:

```markdown
# Current Content Inventory

## Roles

| Role | Asset file | Color | Notes |
| --- | --- | --- | --- |

## Chance Cards

| Card | Type | Color | Notes |
| --- | --- | --- | --- |

## Maps

| Map | In use | Tile count | Notes |
| --- | --- | --- | --- |

## Risks

- Existing roles are animation-resource driven through `baseUrl` and `fileName`.
- Existing chance cards execute `effectCode`, so new reusable effects need tests before they become part of the main deck.
- Existing maps are database records; a seed script is safer than manual admin edits for repeatable testing.
```

- [ ] **Step 4: Commit the inventory**

Run:

```powershell
git add docs/content/current-content-inventory.md
git commit -m "docs: inventory current game content"
```

Expected: one documentation-only commit.

## Task 2: Define Three New Characters

**Files:**
- Create: `docs/content/character-expansion.md`
- Source assets: `E:\33\dfw\素材\24720be097427ce77b584f83206717fc.jpg`
- Source assets: `E:\33\dfw\素材\4ebf2255e174309546912558904cd828.jpg`
- Source assets: `E:\33\dfw\素材\62ecab489a816a5670f7bcb0c9eec9a5.jpg`

- [ ] **Step 1: Write the character design document**

Create `docs/content/character-expansion.md`:

```markdown
# Character Expansion

## Asset Decision

The three JPG files in `E:\33\dfw\素材` are accepted as room-card portraits and character design references. They are not accepted as direct in-game walking animation replacements because the current renderer loads roles through `baseUrl` and `fileName` animation resources.

## Characters

| Internal key | Display name | Personality | Passive | Limit |
| --- | --- | --- | --- | --- |
| prospector | 矿工犬 | 爱攒钱，适合经营流 | 买地后第一次升级费用减少 20% | 每块地只触发一次 |
| mechanic | 修理匠 | 稳健防守，适合新手 | 支付过路费时减少 30% | 每局 2 次 |
| lucky-pup | 幸运仔 | 喜欢反转，适合卡牌流 | 抽到负面机会卡时可自动重抽 | 每局 1 次 |

## Room Card Copy

- 矿工犬：第一次升级省 20%，慢慢把小矿镇变成你的。
- 修理匠：每局两次过路费减 30%，主打一个稳。
- 幸运仔：第一次坏运气可以重抽，命运也会眨眼。

## Acceptance Checks

- Room cards show name, portrait, and passive text on desktop and phone.
- Selecting each new character still starts the game.
- In-game character animation uses the existing compatible fallback until a Spine-compatible asset is produced.
```

- [ ] **Step 2: Review the three JPGs visually**

Open each image and append one sentence per image to `docs/content/character-expansion.md` under `## Source Image Notes`, mapping the image to one of the three character concepts.

- [ ] **Step 3: Commit the character design**

Run:

```powershell
git add docs/content/character-expansion.md
git commit -m "docs: define new character expansion"
```

Expected: one documentation commit with no app changes.

## Task 3: Add Role Metadata Safely

**Files:**
- Modify: `monopoly-server/src/db/entities/role.ts`
- Modify: `monopoly-client/src/interfaces/bace.ts`
- Create: `docs/content/sql/2026-04-28-content-expansion.sql`

- [ ] **Step 1: Add optional role metadata to the server entity**

In `monopoly-server/src/db/entities/role.ts`, add these columns after `color`:

```ts
  @Column({ type: 'varchar', nullable: true })
  passiveKey?: string

  @Column({ type: 'varchar', nullable: true })
  passiveName?: string

  @Column({ type: 'text', nullable: true })
  passiveDescription?: string

  @Column({ type: 'varchar', nullable: true })
  portraitUrl?: string
```

- [ ] **Step 2: Mirror optional fields on the client**

In `monopoly-client/src/interfaces/bace.ts`, update `Role`:

```ts
export interface Role {
	id: string;
	baseUrl: string;
	roleName: string;
	fileName: string;
	color: string;
	passiveKey?: string;
	passiveName?: string;
	passiveDescription?: string;
	portraitUrl?: string;
}
```

- [ ] **Step 3: Create the seed file header**

Create `docs/content/sql/2026-04-28-content-expansion.sql`:

```sql
USE monopoly;

ALTER TABLE role
  ADD COLUMN IF NOT EXISTS passiveKey varchar(255) NULL,
  ADD COLUMN IF NOT EXISTS passiveName varchar(255) NULL,
  ADD COLUMN IF NOT EXISTS passiveDescription text NULL,
  ADD COLUMN IF NOT EXISTS portraitUrl varchar(255) NULL;
```

- [ ] **Step 4: Build server and client**

Run:

```powershell
corepack yarn --cwd monopoly-server start
```

Expected: TypeScript compiles before the service starts. Stop the process after compilation succeeds.

Run:

```powershell
corepack yarn --cwd monopoly-client build
```

Expected: Vite build completes successfully.

- [ ] **Step 5: Commit role metadata**

Run:

```powershell
git add monopoly-server/src/db/entities/role.ts monopoly-client/src/interfaces/bace.ts docs/content/sql/2026-04-28-content-expansion.sql
git commit -m "feat: add role passive metadata"
```

Expected: one code commit.

## Task 4: Seed Three Character Records

**Files:**
- Modify: `docs/content/sql/2026-04-28-content-expansion.sql`
- Data source: existing rows in `role`

- [ ] **Step 1: Verify a compatible fallback role asset exists**

Run:

```powershell
docker exec mysql sh -lc "mysql -uroot -proot monopoly -e \"SELECT roleName, baseUrl, fileName, color FROM role LIMIT 1;\""
```

Expected: one existing role row whose `baseUrl` and `fileName` can be reused as temporary animation fallback.

- [ ] **Step 2: Append idempotent inserts**

Append SQL that copies the first existing role's animation asset automatically:

```sql
INSERT INTO role (id, roleName, baseUrl, fileName, color, passiveKey, passiveName, passiveDescription, portraitUrl)
SELECT UUID(), '矿工犬', fallback.baseUrl, fallback.fileName, '#C47A2C', 'prospector', '矿工本能', '买地后第一次升级费用减少 20%。', '/content/characters/prospector.jpg'
FROM (SELECT baseUrl, fileName FROM role ORDER BY create_time LIMIT 1) fallback
WHERE NOT EXISTS (SELECT 1 FROM role WHERE roleName = '矿工犬');

INSERT INTO role (id, roleName, baseUrl, fileName, color, passiveKey, passiveName, passiveDescription, portraitUrl)
SELECT UUID(), '修理匠', fallback.baseUrl, fallback.fileName, '#4C8F7A', 'mechanic', '随身工具箱', '每局前 2 次支付过路费时减少 30%。', '/content/characters/mechanic.jpg'
FROM (SELECT baseUrl, fileName FROM role ORDER BY create_time LIMIT 1) fallback
WHERE NOT EXISTS (SELECT 1 FROM role WHERE roleName = '修理匠');

INSERT INTO role (id, roleName, baseUrl, fileName, color, passiveKey, passiveName, passiveDescription, portraitUrl)
SELECT UUID(), '幸运仔', fallback.baseUrl, fallback.fileName, '#E7A928', 'lucky-pup', '眨眼好运', '每局 1 次抽到负面机会卡时自动重抽。', '/content/characters/lucky-pup.jpg'
FROM (SELECT baseUrl, fileName FROM role ORDER BY create_time LIMIT 1) fallback
WHERE NOT EXISTS (SELECT 1 FROM role WHERE roleName = '幸运仔');
```

- [ ] **Step 3: Import the seed**

Run:

```powershell
docker cp .\docs\content\sql\2026-04-28-content-expansion.sql mysql:/tmp/content-expansion.sql
docker exec mysql sh -lc "mysql -uroot -proot monopoly < /tmp/content-expansion.sql"
```

Expected: command exits successfully.

- [ ] **Step 4: Verify the new roles**

Run:

```powershell
docker exec mysql sh -lc "mysql -uroot -proot monopoly -e \"SELECT roleName, passiveKey, passiveName FROM role WHERE roleName IN ('矿工犬','修理匠','幸运仔');\""
```

Expected: three rows.

- [ ] **Step 5: Commit seeded roles**

Run:

```powershell
git add docs/content/sql/2026-04-28-content-expansion.sql
git commit -m "data: seed three new characters"
```

Expected: one data commit.

## Task 5: Show Character Abilities in the Room UI

**Files:**
- Modify: `monopoly-client/src/views/room/index.vue`

- [ ] **Step 1: Find the role card markup**

Run:

```powershell
Select-String -Path monopoly-client\src\views\room\index.vue -Pattern "roleName|fileName|role-card|player-card"
```

Expected: line numbers for the room role/player card template.

- [ ] **Step 2: Add passive text to each visible role card**

Inside the role card template, render:

```vue
<div v-if="role.passiveName || role.passiveDescription" class="role-passive">
	<div v-if="role.passiveName" class="role-passive__name">{{ role.passiveName }}</div>
	<div v-if="role.passiveDescription" class="role-passive__desc">{{ role.passiveDescription }}</div>
</div>
```

- [ ] **Step 3: Add mobile-safe styles**

In the same file's style block, add:

```scss
.role-passive {
	margin: 8px 12px 12px;
	padding: 8px 10px;
	border-radius: 10px;
	background: rgba(255, 255, 255, 0.72);
	color: #7a3c00;
	font-size: 12px;
	line-height: 1.35;
	text-align: left;

	&__name {
		margin-bottom: 2px;
		font-weight: 700;
	}
}
```

- [ ] **Step 4: Build the client**

Run:

```powershell
corepack yarn --cwd monopoly-client build
```

Expected: build succeeds.

- [ ] **Step 5: Commit room UI update**

Run:

```powershell
git add monopoly-client/src/views/room/index.vue
git commit -m "feat: show role passive descriptions"
```

Expected: one client commit.

## Task 6: Add Pure Role Passive Helpers

**Files:**
- Create: `monopoly-client/src/classes/worker/role-passives.ts`
- Modify: `monopoly-client/src/classes/worker/GameProcessWorker.ts`

- [ ] **Step 1: Create passive helper file**

Create `monopoly-client/src/classes/worker/role-passives.ts`:

```ts
import type { Role } from "@/interfaces/bace";

export interface RolePassiveState {
	mechanicTollDiscountsUsed: number;
	luckyPupRerollsUsed: number;
	upgradedPropertyIds: string[];
}

export function createRolePassiveState(): RolePassiveState {
	return {
		mechanicTollDiscountsUsed: 0,
		luckyPupRerollsUsed: 0,
		upgradedPropertyIds: [],
	};
}

export function getUpgradeCost(role: Role | undefined, propertyId: string, baseCost: number, state: RolePassiveState): number {
	if (role?.passiveKey !== "prospector") {
		return baseCost;
	}
	if (state.upgradedPropertyIds.includes(propertyId)) {
		return baseCost;
	}
	state.upgradedPropertyIds.push(propertyId);
	return Math.floor(baseCost * 0.8);
}

export function getTollCost(role: Role | undefined, baseCost: number, state: RolePassiveState): number {
	if (role?.passiveKey !== "mechanic") {
		return baseCost;
	}
	if (state.mechanicTollDiscountsUsed >= 2) {
		return baseCost;
	}
	state.mechanicTollDiscountsUsed += 1;
	return Math.floor(baseCost * 0.7);
}

export function canLuckyPupReroll(role: Role | undefined, state: RolePassiveState): boolean {
	if (role?.passiveKey !== "lucky-pup") {
		return false;
	}
	if (state.luckyPupRerollsUsed >= 1) {
		return false;
	}
	state.luckyPupRerollsUsed += 1;
	return true;
}
```

- [ ] **Step 2: Import the helper into the worker**

In `GameProcessWorker.ts`, add:

```ts
import {
	createRolePassiveState,
	getTollCost,
	getUpgradeCost,
	canLuckyPupReroll,
	type RolePassiveState,
} from "./role-passives";
```

- [ ] **Step 3: Add per-player passive state**

Add a private map field to `GameProcessWorker`:

```ts
private rolePassiveStateMap = new Map<string, RolePassiveState>();
```

Add a getter method:

```ts
private getRolePassiveState(playerId: string): RolePassiveState {
	const current = this.rolePassiveStateMap.get(playerId);
	if (current) {
		return current;
	}
	const next = createRolePassiveState();
	this.rolePassiveStateMap.set(playerId, next);
	return next;
}
```

- [ ] **Step 4: Wire helpers only at existing calculation points**

At the existing toll payment calculation, replace the final cost assignment with:

```ts
const finalCost = getTollCost(playerInfo.user.role, baseCost, this.getRolePassiveState(playerInfo.user.userId));
```

At the existing property upgrade cost calculation, replace the final cost assignment with:

```ts
const finalCost = getUpgradeCost(playerInfo.user.role, property.id, baseCost, this.getRolePassiveState(playerInfo.user.userId));
```

At the existing negative chance-card draw branch, guard one redraw with:

```ts
if (isNegativeChanceCard(chanceCard) && canLuckyPupReroll(playerInfo.user.role, this.getRolePassiveState(playerInfo.user.userId))) {
	chanceCard = this.getRandomChanceCard();
}
```

Add these private methods if the worker does not already have equivalent methods:

```ts
private isNegativeChanceCard(chanceCard: ChanceCardInfo): boolean {
	const text = `${chanceCard.name}${chanceCard.describe}`.toLowerCase();
	return ["罚", "扣", "失去", "后退", "丢弃", "negative", "lose", "cost"].some((keyword) => text.includes(keyword));
}

private getRandomChanceCard(): ChanceCardInfo {
	const cards = this.gameInfo.chanceCardInfoList;
	return cards[Math.floor(Math.random() * cards.length)];
}
```

- [ ] **Step 5: Build the client**

Run:

```powershell
corepack yarn --cwd monopoly-client build
```

Expected: build succeeds.

- [ ] **Step 6: Commit passive helpers**

Run:

```powershell
git add monopoly-client/src/classes/worker/role-passives.ts monopoly-client/src/classes/worker/GameProcessWorker.ts
git commit -m "feat: apply role passive effects"
```

Expected: one client commit.

## Task 7: Define and Seed the First Card Pack

**Files:**
- Create: `docs/content/card-expansion.md`
- Modify: `docs/content/sql/2026-04-28-content-expansion.sql`
- Modify: `monopoly-admin/src/components/code-editor/base-interface.d.ts`

- [ ] **Step 1: Create card design document**

Create `docs/content/card-expansion.md`:

```markdown
# Card Expansion

| Card | Type | Effect | Balance limit |
| --- | --- | --- | --- |
| 免过路费卡 | ToSelf | 下次支付过路费时抵消一次 | 持续到触发后消耗 |
| 甜品卡 | ToPlayer | 指定玩家 +200，自己 +100 | 一次性 |
| 装修券 | ToMapItem | 自己的一个地块免费升 1 级 | 不超过等级上限 |
| 小狗银行 | ToSelf | 立刻 +300 | 一次性 |
| 散步卡 | ToSelf | 本回合选择前进 1 到 6 步 | 一次性 |
| 回头看看 | ToSelf | 后退 1 步并触发落点 | 一次性 |
| 换位卡 | ToPlayer | 和对方交换位置 | 一次性 |
| 租金加倍 | ToSelf | 下一次收租翻倍 | 持续到触发后消耗 |
| 暖心红包 | ToAll | 双方各 +150 | 一次性 |
| 小狗捣蛋 | ToPlayer | 对方随机丢 1 张手牌 | 对方无手牌时无效 |
| 旧地重游 | ToSelf | 回到起点并领取普通奖励 | 一次性 |
| 保护伞 | ToSelf | 下次负面事件无效 | 持续到触发后消耗 |
```

- [ ] **Step 2: Add SQL inserts for one-shot cards first**

Append inserts for these one-shot cards first: `甜品卡`, `小狗银行`, `暖心红包`, `旧地重游`.

Use this pattern:

```sql
INSERT INTO chance_card (id, name, `describe`, icon, color, type, effectCode)
SELECT UUID(), '小狗银行', '立刻获得 300 金钱。', '', '#F3C24B', 'ToSelf',
'player.gainMoney(300);
return true;'
WHERE NOT EXISTS (SELECT 1 FROM chance_card WHERE name = '小狗银行');
```

- [ ] **Step 3: Import and verify one-shot cards**

Run:

```powershell
docker cp .\docs\content\sql\2026-04-28-content-expansion.sql mysql:/tmp/content-expansion.sql
docker exec mysql sh -lc "mysql -uroot -proot monopoly < /tmp/content-expansion.sql"
docker exec mysql sh -lc "mysql -uroot -proot monopoly -e \"SELECT name, type FROM chance_card WHERE name IN ('甜品卡','小狗银行','暖心红包','旧地重游');\""
```

Expected: four rows.

- [ ] **Step 4: Add persistent-effect card state separately**

Before adding `免过路费卡`, `租金加倍`, and `保护伞`, add a typed state shape to `base-interface.d.ts`:

```ts
interface PlayerTemporaryEffects {
	tollWaiverCount: number;
	nextRentMultiplier: number;
	negativeEventShieldCount: number;
}
```

- [ ] **Step 5: Build client and admin**

Run:

```powershell
corepack yarn --cwd monopoly-client build
corepack yarn --cwd monopoly-admin build
```

Expected: both builds succeed.

- [ ] **Step 6: Commit card pack**

Run:

```powershell
git add docs/content/card-expansion.md docs/content/sql/2026-04-28-content-expansion.sql monopoly-admin/src/components/code-editor/base-interface.d.ts
git commit -m "data: add first expanded card pack"
```

Expected: one commit.

## Task 8: Design and Seed the Sweet Mine Town Map

**Files:**
- Create: `docs/content/map-sweet-mine-town.md`
- Modify: `docs/content/sql/2026-04-28-content-expansion.sql`

- [ ] **Step 1: Create map design document**

Create `docs/content/map-sweet-mine-town.md`:

```markdown
# Sweet Mine Town Map

## Tile Counts

| Tile type | Count |
| --- | ---: |
| 普通地产 | 10 |
| 高级地产 | 8 |
| 特殊建筑 | 6 |
| 升温事件 | 4 |
| 真心话大冒险 | 4 |
| 命运/机会 | 8 |
| 固定功能 | 4 |

## Fixed Tiles

- 0: 起点
- 11: 小狗银行
- 22: 宠物医院
- 33: 安全区

## Placement Rule

No more than two tiles of the same type appear consecutively. Chance and interaction tiles are spaced so each quarter of the board has at least one interactive event.
```

- [ ] **Step 2: Export an existing map as seed reference**

Run:

```powershell
docker exec mysql sh -lc "mysqldump -uroot -proot monopoly map item_type map_item property arrived_event --where=\"1=1\" > /tmp/current-map-reference.sql"
docker cp mysql:/tmp/current-map-reference.sql .\docs\content\sql\current-map-reference.sql
```

Expected: `docs/content/sql/current-map-reference.sql` exists.

- [ ] **Step 3: Append a map shell insert**

Append to `docs/content/sql/2026-04-28-content-expansion.sql`:

```sql
INSERT INTO map (id, name, background, indexList, inUse)
SELECT UUID(), '甜甜矿镇', '', '', 0
WHERE NOT EXISTS (SELECT 1 FROM map WHERE name = '甜甜矿镇');
```

- [ ] **Step 4: Add map items using the existing schema**

Use the exported reference to build 44 `map_item` rows for `甜甜矿镇`. Keep `_id` values ordered from `sweet-mine-00` through `sweet-mine-43`, and set `linkto` so each tile points to the next tile, with tile 43 linking to tile 0.

- [ ] **Step 5: Bind the first card pack to the new map**

Append map-card binding SQL:

```sql
INSERT INTO map_chance_card (mapId, chanceCardId)
SELECT m.id, c.id
FROM map m
JOIN chance_card c ON c.name IN ('甜品卡','小狗银行','暖心红包','旧地重游')
WHERE m.name = '甜甜矿镇'
  AND NOT EXISTS (
    SELECT 1 FROM map_chance_card existing
    WHERE existing.mapId = m.id AND existing.chanceCardId = c.id
  );
```

- [ ] **Step 6: Import and verify the map**

Run:

```powershell
docker cp .\docs\content\sql\2026-04-28-content-expansion.sql mysql:/tmp/content-expansion.sql
docker exec mysql sh -lc "mysql -uroot -proot monopoly < /tmp/content-expansion.sql"
docker exec mysql sh -lc "mysql -uroot -proot monopoly -e \"SELECT m.name, COUNT(mi.id) AS tiles FROM map m LEFT JOIN map_item mi ON mi.mapId = m.id WHERE m.name = '甜甜矿镇' GROUP BY m.id;\""
```

Expected: `甜甜矿镇` has 44 tiles.

- [ ] **Step 7: Commit the map seed**

Run:

```powershell
git add docs/content/map-sweet-mine-town.md docs/content/sql/2026-04-28-content-expansion.sql docs/content/sql/current-map-reference.sql
git commit -m "data: seed sweet mine town map"
```

Expected: one data commit.

## Task 9: Mobile Smoke Test the Content Pack

**Files:**
- Modify: `docs/RUN_MOBILE.md`

- [ ] **Step 1: Start the local stack**

Run:

```powershell
docker start mysql
.\quick-dev-start.bat
```

Expected: web, admin, login, user-server, and monopoly-server windows or processes start.

- [ ] **Step 2: Verify service health**

Run:

```powershell
Invoke-WebRequest -UseBasicParsing http://127.0.0.1:83/health
Invoke-WebRequest -UseBasicParsing http://127.0.0.1:84/health
```

Expected: both requests return HTTP 200.

- [ ] **Step 3: Desktop room smoke**

Open `http://192.168.0.104:80`, create a room, and verify:

```text
Room shows at least five role cards.
矿工犬, 修理匠, and 幸运仔 are selectable.
Role passive text is visible.
甜甜矿镇 appears in map selection.
```

- [ ] **Step 4: Phone join smoke**

On the phone, open `http://192.168.0.104:80`, join the room, and verify:

```text
Role cards are visible before room settings.
Selecting a role works.
Ready state syncs to desktop.
Starting the game enters the board without layout blocking.
```

- [ ] **Step 5: Play 10 turns**

Run a 10-turn manual smoke and record:

```text
At least one new card appears or is usable.
The new map advances without broken links.
Leaving the room frees the room ID.
Recreating the same room ID no longer reports stale host connection.
```

- [ ] **Step 6: Update run guide**

Append to `docs/RUN_MOBILE.md`:

````markdown
## Import Content Expansion Pack

```powershell
docker cp .\docs\content\sql\2026-04-28-content-expansion.sql mysql:/tmp/content-expansion.sql
docker exec mysql sh -lc "mysql -uroot -proot monopoly < /tmp/content-expansion.sql"
```

After importing, create a room and confirm that `矿工犬`, `修理匠`, `幸运仔`, and `甜甜矿镇` are visible.
````

- [ ] **Step 7: Commit verification docs**

Run:

```powershell
git add docs/RUN_MOBILE.md
git commit -m "docs: add content pack smoke test"
```

Expected: one documentation commit.

## Task 10: Decide the Next Architecture Milestone

**Files:**
- Create: `docs/superpowers/plans/2026-04-28-server-authoritative-roadmap.md`

- [ ] **Step 1: Create a separate architecture plan**

Create `docs/superpowers/plans/2026-04-28-server-authoritative-roadmap.md` with this decision:

```markdown
# Server Authoritative Roadmap

The content expansion milestone keeps P2P because it is already playable. The next architecture milestone moves authoritative game state from the host browser to `monopoly-server`.

## Target Outcomes

- Room membership survives host refresh when possible.
- Dice rolls, money changes, property ownership, card usage, and victory checks are validated by the server.
- Clients render state and submit intents instead of mutating shared state directly.
- Reconnect can restore the latest server snapshot.

## First Slice

Move room membership and ready state to a server-side room session while leaving in-game turn execution in the host browser.
```

- [ ] **Step 2: Commit the architecture plan**

Run:

```powershell
git add docs/superpowers/plans/2026-04-28-server-authoritative-roadmap.md
git commit -m "docs: plan server authoritative migration"
```

Expected: one plan commit.

## Self-Review

- Spec coverage: the plan covers three characters, card expansion, map optimization, mobile verification, and a separate architecture follow-up.
- Placeholder scan: no sections rely on unspecified work as an implementation escape hatch; the intentionally staged item is server-authoritative migration, captured as its own plan task.
- Type consistency: `passiveKey`, `passiveName`, `passiveDescription`, and `portraitUrl` are added to both server and client role shapes before UI or rule usage.
- Risk control: JPG assets are treated as portraits/design references first because current gameplay characters use animation resources.
