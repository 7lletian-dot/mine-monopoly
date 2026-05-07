# Character Expansion

## Asset Decision

The three role deliveries from `E:\33\dfw\素材` are imported as lightweight Spine runtime assets under `monopoly-server/public/roles`. The larger GLB source files remain out of the gameplay load path so role selection and in-game rendering stay responsive.

## Characters

| Display name | Portrait | Room description | Gameplay impact |
| --- | --- | --- | --- |
| 皮皮 | `/content/characters/pipi.jpg` | 皮皮带着小旗子冲在前面，负责把气氛变热闹。 | None |
| 33 | `/content/characters/33.jpg` | 33拿着相机和地图，适合一起慢慢探索甜甜矿镇。 | None |
| 77 | `/content/characters/77.jpg` | 77戴着墨镜拿相机，主打一个潇洒出发。 | None |

## Runtime Assets

| Display name | Base URL in SQL | File name |
| --- | --- | --- |
| 皮皮 | `/static/roles/pipi` | `pipi` |
| 33 | `/static/roles/33` | `33` |
| 77 | `/static/roles/77` | `77` |

## Acceptance Checks

- Room cards can show `皮皮`, `33`, and `77`.
- Each new role can be selected without changing turn, money, property, rent, or card rules.
- Each new role uses its imported `json`, `atlas`, and `png` Spine assets in-game.
- The portrait and description are presentation-only fields.
