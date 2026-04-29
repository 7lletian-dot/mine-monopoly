# Content Model

## Current Storage Shape

Server entities live in `monopoly-server/src/db/entities/`:

- `role.ts`: `roleName`, `baseUrl`, `fileName`, `color`. Add optional passive metadata carefully.
- `chanceCard.ts`: card name, description, icon, color, type, and dynamic `effectCode`.
- `map.ts`: map shell, models, background, index list, and relations.
- `mapItem.ts`: board tile coordinates, item type, link target, property, arrived event, and map relation.

Client shared types live in `monopoly-client/src/interfaces/bace.ts`.

Admin card scripting type hints live in `monopoly-admin/src/components/code-editor/base-interface.d.ts`.

## Character Expansion Pitfall

The three JPGs in `E:\33\dfw\素材` are not drop-in animated roles. Existing in-game characters load animation resources through `baseUrl` and `fileName`. Use JPGs first as room-card portraits/design references, and keep an existing animation as fallback until compatible role assets are produced.

Recommended first three roles:

| Key | Name | Passive |
| --- | --- | --- |
| `prospector` | 矿工犬 | First upgrade after buying a property costs 20% less |
| `mechanic` | 修理匠 | First 2 toll payments per game cost 30% less |
| `lucky-pup` | 幸运仔 | First negative chance card per game rerolls once |

## Card Expansion Pitfall

One-shot effects can stay in `effectCode`. Persistent effects should move into typed state/helpers before adding many cards.

Good first one-shot cards:

- `小狗银行`: self gains 300.
- `暖心红包`: both players gain 150.
- `旧地重游`: move to start and take normal reward.
- `甜品卡`: target gains 200, self gains 100.

Persistent cards need state:

- `免过路费卡`: next toll is waived.
- `租金加倍`: next rent received is multiplied.
- `保护伞`: next negative event is blocked.

## Map Expansion Pitfall

Seed maps with SQL instead of manual admin clicks when repeatability matters. For the PRD-inspired 44-tile map, use:

| Type | Count |
| --- | ---: |
| 普通地产 | 10 |
| 高级地产 | 8 |
| 特殊建筑 | 6 |
| 升温事件 | 4 |
| 真心话大冒险 | 4 |
| 命运/机会 | 8 |
| 固定功能 | 4 |

Keep no more than two same-type tiles consecutive. Fixed tiles: 0 起点, 11 小狗银行, 22 宠物医院, 33 安全区.

## Useful Existing Docs

- Version snapshot: `docs/2026-04-28-mobile-playable-summary.md`
- Content design: `docs/superpowers/specs/2026-04-28-content-expansion-design.md`
- Implementation plan: `docs/superpowers/plans/2026-04-28-content-expansion-roadmap.md`
- Mobile run guide: `docs/RUN_MOBILE.md`
