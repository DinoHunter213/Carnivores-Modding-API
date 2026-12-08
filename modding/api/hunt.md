# hunt

*This hunt: credits, cooldowns, resupplies, the call, trophies, statistics, ships, rules (since API 3).*

Counters of the hunt being played (they end with it), read-outs of its trophies, statistics and ships, and
`hunt.rules` ([HuntRules](../types.md#HuntRules)): session versions of the hunt and score rules, undone when your mod
unloads. Getters return nothing outside a hunt; setters raise an error there.

## Fields

| Field | Type | Access | |
|---|---|---|---|
| `hunt.rules` | `HuntRules` | read | Session rules: relocation and evacuation delays, the resupply threshold and water rule, the score rules and the equipment bonuses. |

## Functions

### `hunt.credits(n?)` &rarr; `integer`

*Hunt only.*

*Since API 3.*

Credits earned this hunt (paid when he evacuates alive).

| Parameter | Type | |
|---|---|---|
| `n` *(optional)* | `integer` |  |

| Returns | |
|---|---|
| `integer` |  |

### `hunt.relocateCooldown(s?)` &rarr; `number`

*Hunt only.*

*Since API 3.*

Seconds before the next relocation.

| Parameter | Type | |
|---|---|---|
| `s` *(optional)* | `number` |  |

| Returns | |
|---|---|
| `number` |  |

### `hunt.resupplies(n?)` &rarr; `integer`

*Hunt only.*

*Since API 3.*

Resupplies left (Dinosaur Hunter: the profile's count; Ice Age: one per hunt).

| Parameter | Type | |
|---|---|---|
| `n` *(optional)* | `integer` |  |

| Returns | |
|---|---|
| `integer` |  |

### `hunt.relocations(n?)` &rarr; `integer?`

*Hunt only.*

*Since API 3.*

Relocations left (Dinosaur Hunter: the profile's count).

| Parameter | Type | |
|---|---|---|
| `n` *(optional)* | `integer` |  |

| Returns | |
|---|---|
| `integer?` | nil in Ice Age (not counted) |

### `hunt.call(species?)` &rarr; `string?`

*Hunt only.*

*Since API 3.*

The call (decoy): which species it imitates.

| Parameter | Type | |
|---|---|---|
| `species` *(optional)* | `Species` | one of hunt.licensed() |

| Returns | |
|---|---|
| `string?` | the call's species |

### `hunt.callCooldown(s?)` &rarr; `number`

*Hunt only.*

*Since API 3.*

Seconds before the next call (3 after one).

| Parameter | Type | |
|---|---|---|
| `s` *(optional)* | `number` |  |

| Returns | |
|---|---|
| `number` |  |

### `hunt.trophyCount()` &rarr; `integer`

*Hunt only.*

*Since API 3.*

Trophies taken this hunt.

| Returns | |
|---|---|
| `integer` |  |

### `hunt.trophies()` &rarr; `table`

*Hunt only.*

*Since API 3.*

This hunt's trophies.

| Returns | |
|---|---|
| `table` | {species, weapon, pose, points, scale, distance}... |

### `hunt.stats()` &rarr; `table`

*Hunt only.*

*Since API 3.*

This hunt's statistics.

| Returns | |
|---|---|
| `table` | {shots, hits, hunted, mapOpened, binoculars, calls, relocations, resupplies, timeAlive, distanceWalked, distanceSwum, weapons = {{shots, hits}...}, bySpecies} |

### `hunt.licensed()` &rarr; `table`

*Hunt only.*

*Since API 3.*

The species licensed for this hunt, and (since API 7) its hunt choices (content.md "Hunt choices": entries of the species page that are no creature; `content.species(id).choice` tells them apart).

| Returns | |
|---|---|
| `table` | species ids |

### `hunt.ship()` &rarr; `table`

*Hunt only.*

*Since API 3.*

The trophy drop ship.

| Returns | |
|---|---|
| `table` | {state = "idle" \| "approaching" \| "lowering" \| "lifting" \| "leaving", carrying, queue, x, y, z} |

### `hunt.supply()` &rarr; `table`

*Hunt only.*

*Since API 3.*

The supply ship and its bag.

| Returns | |
|---|---|
| `table` | {state = "none" \| "approaching" \| "dropped", bag = "none" \| "falling" \| "ground", inProgress, x, y, z} |

### `hunt.survive()` &rarr; `table?`

*Hunt only.*

*Since API 3.*

Survive mode's state (Dinosaur Hunter; nil otherwise).

| Returns | |
|---|---|
| `table?` | {wave, score, kills, killScore, accuracyBonus, time, nextWave} |

### `hunt.balance(key, value?)` &rarr; `number?`

*Since API 3.*

A balance value of the game for this session (content.setBalance is the permanent one). Only values the game reads when used act at once (SCORE_BONUS_*, RESUPPLIES_COST, RELOCATIONS_COST, PLAYER_FORWARD_SPEED_SCALE); undone when your mod unloads.

| Parameter | Type | |
|---|---|---|
| `key` | `string` | a balance value ("SCORE_BONUS_CAMOUFLAGE") |
| `value` *(optional)* | `number` | nil = the game's |

| Returns | |
|---|---|
| `number?` |  |

### `hunt.fields()` &rarr; `table`

*Since API 3.*

Every member of the hunt state (Game, the characters manager, the hunt GUI: the raw layer).

| Returns | |
|---|---|
| `table` | FieldInfo list |

### `hunt.get(name)` &rarr; `any`

*Since API 3.*

One member.

| Parameter | Type | |
|---|---|---|
| `name` | `string` |  |

| Returns | |
|---|---|
| `any` |  |

```lua
print(hunt.get("ship.state"), hunt.get("supply.bag"))
```

### `hunt.set(name, value)`

*Hunt only.*

*Since API 3.*

One member.

| Parameter | Type | |
|---|---|---|
| `name` | `string` |  |
| `value` | `any` |  |

---
[All of the API](../README.md#lua-api-reference)
