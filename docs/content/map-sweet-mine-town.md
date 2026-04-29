# Sweet Mine Town Map

## Intent

`甜甜矿镇` is a new selectable 44 格 map built on current game mechanics. It adds a themed board and content density without changing the existing room flow, movement, buying, upgrading, rent, or chance-card systems.

## Tile Plan

The map uses a closed 44 格 rectangular loop:

| Segment | Count | Coordinates |
| --- | ---: | --- |
| Top edge | 12 | `sweet-mine-00` to `sweet-mine-11` |
| Right edge | 10 | `sweet-mine-12` to `sweet-mine-21` |
| Bottom edge | 12 | `sweet-mine-22` to `sweet-mine-33` |
| Left edge | 10 | `sweet-mine-34` to `sweet-mine-43` |

The first seed includes 18 purchasable properties, 8 existing arrived-event bindings, and normal road tiles between them. This keeps the board compatible with the current renderer and game process.

## Economy

Property prices follow the current Web version scale:

| Tier | Buy price range | Build price range | Toll scale |
| --- | ---: | ---: | ---: |
| Early | `900-1300` | `500-700` | Starts around `630` |
| Middle | `1600-2000` | `900-1100` | Starts around `1120` |
| Late | `2400-2800` | `1300-1500` | Starts around `1680` |

## Acceptance Checks

- `甜甜矿镇` appears in the room map selector after importing the SQL seed.
- The map has 44 linked tiles.
- The map uses only existing gameplay systems.
- Existing maps remain unchanged.
