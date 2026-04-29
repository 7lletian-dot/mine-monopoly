# Content Model

## Current Storage Shape

Server entities live in `monopoly-server/src/db/entities/`:

- `role.ts`: `roleName`, `baseUrl`, `fileName`, `color`, plus display-only fields such as `description` and `portraitUrl`.
- `chanceCard.ts`: card name, description, icon, color, type, and dynamic `effectCode`.
- `map.ts`: map shell, models, background, index list, and relations.
- `mapItem.ts`: board tile coordinates, item type, link target, property, arrived event, and map relation.

Client shared types live in `monopoly-client/src/interfaces/bace.ts`.

Admin card scripting type hints live in `monopoly-admin/src/components/code-editor/base-interface.d.ts`.

## Content-Only Expansion Mode

When the user says existing gameplay should not change, keep the expansion additive:

- New roles are selectable presentation content. Add names, portraits, and descriptions, but do not add passive fields, passive hooks, rent changes, movement changes, or turn-rule changes.
- New maps should reuse existing tile types, properties, arrived events, chance cards, and room map selection.
- New cards should use existing one-shot `effectCode` capabilities. Avoid persistent status cards unless the current rule layer already supports the same state.
- Keep current room creation, phone joining, settlement, buying, upgrading, rent, and draw-card flows untouched unless the task explicitly asks otherwise.

## Character Expansion Pitfall

Portrait JPGs are not drop-in animated roles. Existing in-game characters load walking animation resources through `baseUrl` and `fileName`.

For roles such as `皮皮`, `33`, and `77`, use JPGs first as room-card portraits/design references. For gameplay animation, copy or reuse a compatible existing role animation until matching sprite/Spine assets are produced.

Prefer neutral display fields:

- `description`
- `portraitUrl`

Avoid gameplay-sounding fields for display-only roles:

- `passiveKey`
- `passiveName`
- `passiveDescription`

## Economy Scale

The current Web version is not on the PRD's 1000-coin scale. Existing setup is closer to:

- Initial money: `20000`
- Target/over money: `100000`
- Common property/card values: hundreds to thousands

When importing PRD-inspired cards or maps, rescale rewards and penalties to the current Web economy. A card that gives only 50-150 coins may feel invisible unless it is intentionally tiny.

## Card Expansion Pitfall

One-shot effects can stay in `effectCode` when they only use existing APIs and fields.

Good content-only card shapes:

- Self gains or loses money in the current economy scale.
- Target gains or loses money in the current economy scale.
- Move to start or a normal map item using existing movement helpers.
- Trigger existing draw/arrived behavior without adding new state.

Avoid for content-only packs:

- Next rent waived.
- Next rent multiplied.
- Protection from a future negative event.
- Turn skip, hospital pause, safety-zone immunity, long-press heat, or truth-or-dare-only systems.

Those require durable rule state or new gameplay systems.

## Map Expansion Pitfall

Seed maps with SQL instead of manual admin clicks when repeatability matters.

Recommended SQL pattern:

- Make the SQL idempotent.
- Use deterministic fixed IDs for maps, map items, and linked properties/events when follow-up rows need stable references.
- Use a temporary table to define the 44 tile rows, then insert `map_items` and linked property/event rows from it.
- Update `linktoId` after linked rows exist.
- Update `map.indexList` from the ordered tile IDs.
- Bind the new map to existing item types and cards through the existing join tables, such as `itemtype_map` and `map_chance_card`.
- Reuse current map model/background refs by copying a known-good map, such as `小镇富翁`, unless new assets are already ready.

For schema changes, avoid relying on `ALTER TABLE ... ADD COLUMN IF NOT EXISTS` if portability matters. A safer MySQL-compatible pattern is checking `information_schema.COLUMNS` and executing a prepared conditional `ALTER`.

Static validation is useful before Docker/MySQL is available. For example, `tools/validate-content-expansion.mjs` can check that IDs such as `sweet-mine-00` through `sweet-mine-43` exist and that card/role/map docs stay internally consistent.

## Useful Existing Docs

- Version snapshot: `docs/2026-04-28-mobile-playable-summary.md`
- Content design: `docs/superpowers/specs/2026-04-28-content-expansion-design.md`
- Implementation plan: `docs/superpowers/plans/2026-04-28-content-expansion-roadmap.md`
- Mobile run guide: `docs/RUN_MOBILE.md`
- Current content expansion docs: `docs/content/`
