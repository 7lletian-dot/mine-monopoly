# Character Expansion

## Asset Decision

The three JPG files from `E:\33\dfw\素材` are used as room-card portraits and character references. They are not used as gameplay walking animations because the current game renderer loads role animation resources through `baseUrl` and `fileName`.

## Characters

| Display name | Portrait | Room description | Gameplay impact |
| --- | --- | --- | --- |
| 皮皮 | `/content/characters/pipi.jpg` | 皮皮带着小旗子冲在前面，负责把气氛变热闹。 | None |
| 33 | `/content/characters/33.jpg` | 33拿着相机和地图，适合一起慢慢探索甜甜矿镇。 | None |
| 77 | `/content/characters/77.jpg` | 77戴着墨镜拿相机，主打一个潇洒出发。 | None |

## Acceptance Checks

- Room cards can show `皮皮`, `33`, and `77`.
- Each new role can be selected without changing turn, money, property, rent, or card rules.
- Each new role uses the existing compatible animation fallback in-game.
- The portrait and description are presentation-only fields.
