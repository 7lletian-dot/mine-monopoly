# Card Expansion

## Balance Direction

The current Web version starts players at `20000` money and uses property prices and card effects in the hundreds-to-thousands range. New cards therefore use the current-version scale instead of the PRD's smaller `1000` starting-money scale.

## First Pack

| Card | Type | Effect | Notes |
| --- | --- | --- | --- |
| 小狗银行券 | ToSelf | Gain `2000` money. | One-shot money card. |
| 甜品分享 | ToOtherPlayer | Target gains `1500`, user gains `800`. | Friendly transfer-style card. |
| 暖心红包 | ToOtherPlayer | Both players gain `1200`. | Does not take money away. |
| 奶茶补给 | ToSelf | Gain `1000 * currentMultiplier`. | Scales with the existing multiplier. |
| 散步卡 | ToSelf | Move forward 3 steps and trigger arrival. | Uses existing movement handling. |
| 回头看看 | ToSelf | Move back 1 step and trigger arrival. | Uses existing movement handling. |
| 换位卡 | ToOtherPlayer | Swap positions and trigger both arrivals. | Mirrors an existing card pattern. |
| 装修券 | ToProperty | Upgrade a selected property by 1 level if not maxed. | Mirrors existing property upgrade card behavior. |

## Out Of Scope

- No persistent new state is added.
- No role passive effects are added.
- No new targeting UI is added.
