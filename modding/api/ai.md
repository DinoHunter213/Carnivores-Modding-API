# ai

*The AI toolkit: brains, Ice Age's AI helpers for any creature, species brains.*

Creature AI for scripts, in three levels (the guide [Creature behaviour](../behaviour.md) has complete
examples):

1. **Brains.** `c.brain` runs something else in place of a creature's AI: another species' AI (when the animations line
   up: `ai.compatible`), one of the Ice Age-style brains `"prey"`, `"predator"`, `"defender"` (for any species of both
   games), or your own `function(c, dt)`. `ai.setSpeciesBrain` does it for a whole species.
2. **The game's creature functions** on the creature: `c:walkTo`, `c:runTo`, `c:idle`, `c:sees`, `c:attackHunter`,
   `c:attack`, `c:jump`, `c:roar` ... (world: Creature methods).
3. **Ice Age's AI helpers** (`AIGen_*`, the building blocks of every Ice Age animal), here for every creature of both
   games. They work on one creature's AI frame: `ai.begin(c)` first, then the helpers in the order an Ice Age AI calls
   them (animate, pick the animation, phaseChanging, rotate, thinkSpeed). Speeds are the game's own: units per
   millisecond, times the creature's scale (the Wolf walks at 0.32 and runs at 2.048).

`ai.anims(c)` gives a species' walk, run, idle, attack (`kill`), jump and roar animations and its idles, as in the species
tables on the world page.

## Functions

### `ai.brains()` &rarr; `table`

*Since API 3.*

What `c.brain` takes besides a function.

| Returns | |
|---|---|
| `table` | the brain names: "prey", "predator", "defender" and every species id of this game |

### `ai.compatible(c, brain)` &rarr; `boolean, string?`

*Since API 3.*

Whether the creature can run that species' AI: its model needs at least as many animations (the species is loaded when the hunt did not), and flyers and walkers do not mix. The generic brains fit every creature.

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |
| `brain` | `Species` \| `string` | a species or a brain name |

| Returns | |
|---|---|
| `boolean` |  |
| `string?` | why not |

### `ai.setBrain(c, brain, force?)`

*Since API 3.*

`c.brain = brain`, with a way past the compatibility check.

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |
| `brain` | `any` | as c.brain |
| `force` *(optional)* | `boolean` | skip the animation check (at your own risk) |

### `ai.setSpeciesBrain(species, brain, force?)`

*Since API 3.*

Every creature of the species runs this brain (a creature's own `c.brain` comes first).

| Parameter | Type | |
|---|---|---|
| `species` | `Species` |  |
| `brain` | `any` | as c.brain; nil = the species' own again |
| `force` *(optional)* | `boolean` | skip the animation check |

```lua
-- T-Rexes graze and flee like deer
ai.setSpeciesBrain("trex", "prey")
```

### `ai.run(c, brain)`

*Hunt only.*

*Since API 3.*

One frame of a brain, from inside your own: mix behaviours.

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |
| `brain` | `Species` \| `string` | a species, "prey", "predator" or "defender" |

### `ai.anims(c)` &rarr; `table?`

*Since API 3.*

A species' animations and speeds as its AI uses them.

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` \| `Species` |  |

| Returns | |
|---|---|
| `table?` | {walk, run, idle, roar, kill, jump (missing = none), walkSpeed, runSpeed (units per second, x scale), idles (a list), predator, attacks, flyer} |

### `ai.setIdles(species, anims)`

*Since API 3.*

The calm idles `c:idle` plays for this species (and `ai.anims(...).idles`, the possession's standing) instead of its AI's list. Species whose AI never stands (Dinosaur Hunter's raptors, the Allosaurus) have none; their models often have spare animations. A content pack's species uses its AI species' list unless it has its own. Undone when the scripts unload (listed in `game.changes()`).

| Parameter | Type | |
|---|---|---|
| `species` | `Species` |  |
| `anims` | `table` \| `nil` | animation numbers; nil = its AI's own list again |

```lua
-- the Velociraptor stands with its spare animations 2, 3 and 7 instead of holding a step
ai.setIdles("velociraptor", {2, 3, 7})
```

### `ai.state(c)` &rarr; `string, integer, number`

*Since API 3.*

Its AI's raw state (`c.mood` is the readable one).

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |

| Returns | |
|---|---|
| `string` | "calm", "alarmed", "noticed" or "looking" |
| `integer` | the raw state |
| `number` | fear seconds |

### `ai.begin(c, front?)` &rarr; `number, number`

*Hunt only.*

*Since API 3.*

Starts an AI frame: remembers its animation and time (for phaseChanging) and the distances the helpers read. Call it once per frame before the other helpers.

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |
| `front` *(optional)* | `number` | where the hunter is measured from, ahead of its feet |

| Returns | |
|---|---|
| `number` | distance to its walk target |
| `number` | distance to the hunter |

### `ai.animate(c)` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

The blend and the clock of its current animation (the AIs' loop flag).

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |

| Returns | |
|---|---|
| `boolean` | the animation looped (time to pick the next one) |

### `ai.phaseChanging(c, phase?, blend?, soundChance?)`

*Hunt only.*

*Since API 3.*

AIGen_PhaseChanging: switches to the animation with the game's blend and plays its sound.

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |
| `phase` *(optional)* | `integer` | the animation to play from now |
| `blend` *(optional)* | `boolean` | carry the step over (walk <-> run) |
| `soundChance` *(optional)* | `number` | -1 = its sound every time |

### `ai.rotate(c, rotate?, slowPhase?, minSpeed?, k?, afraidK?, mode?)` &rarr; `number`

*Hunt only.*

*Since API 3.*

AIGen_RotationToTargetAlpha: turns it toward its target heading (selectWay sets it).

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |
| `rotate` *(optional)* | `boolean` | default true |
| `slowPhase` *(optional)* | `integer` | it turns slower in this animation |
| `minSpeed` *(optional)* | `number` | default 0.4 |
| `k` *(optional)* | `number` | default 1.5 |
| `afraidK` *(optional)* | `number` | default 1.5 |
| `mode` *(optional)* | `integer` | 0-3: how quickly it gets into the turn |

| Returns | |
|---|---|
| `number` | degrees still to turn |

### `ai.thinkSpeed(c, speed, phase?, gammaK?, gammaK2?, glim?)`

*Hunt only.*

*Since API 3.*

AIGen_ThinkSpeed: speeds up or slows down to `speed`, moves it along its heading with the terrain collision and tilts it to the ground.

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |
| `speed` | `number` | units per ms (x scale): the Wolf walks 0.32, runs 2.048 |
| `phase` *(optional)* | `integer` | its walk animation (it leans in turns) |
| `gammaK` *(optional)* | `number` |  |
| `gammaK2` *(optional)* | `number` |  |
| `glim` *(optional)* | `number` |  |

### `ai.selectWay(c, playerR?, wobble?, wobbleFreq?, wobbleAmp?, water?, maxTries?, waitBase?, waitRnd?)`

*Hunt only.*

*Since API 3.*

AIGen_SelectWay: its heading toward its walk target, around obstacles and water.

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |
| `playerR` *(optional)* | `number` | default 2048 |
| `wobble` *(optional)* | `boolean` |  |
| `wobbleFreq` *(optional)* | `number` |  |
| `wobbleAmp` *(optional)* | `number` |  |
| `water` *(optional)* | `boolean` | avoid water (default true) |
| `maxTries` *(optional)* | `integer` |  |
| `waitBase` *(optional)* | `integer` |  |
| `waitRnd` *(optional)* | `number` |  |

### `ai.exploreArea(c, radius?)` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

AIGen_ExploreArea: wandering.

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |
| `radius` *(optional)* | `number` | default 8048 |

| Returns | |
|---|---|
| `boolean` | false when it reached its target and picked a new one |

### `ai.eat(c, stop?, state?, phase?, deadPhase?)`

*Hunt only.*

*Since API 3.*

AIGen_Eat: kills the hunter when he is within reach of its mouth (AddDeadBody).

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |
| `stop` *(optional)* | `boolean` |  |
| `state` *(optional)* | `integer` |  |
| `phase` *(optional)* | `integer` | its attack animation |
| `deadPhase` *(optional)* | `integer` | the hunter's death animation |

### `ai.lookForAWay(c, water?, objects?)` &rarr; `number`

*Hunt only.*

*Since API 3.*

LookForAWay: turns its target heading away from obstacles.

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |
| `water` *(optional)* | `boolean` | avoid water |
| `objects` *(optional)* | `boolean` | avoid trees and rocks |

| Returns | |
|---|---|
| `number` | the free heading it found (yaw) |

### `ai.moveCharacter(c, dx, dz, water?)`

*Hunt only.*

*Since API 3.*

MoveCharacter: a step with the terrain collision (it slides along steep slopes).

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |
| `dx` | `number` |  |
| `dz` | `number` |  |
| `water` *(optional)* | `boolean` |  |

### `ai.tilt(c, blook?, glook?, blim?, glim?)`

*Hunt only.*

*Since API 3.*

ThinkY_Beta_Gamma: its height on the ground and its tilt along the slope.

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |
| `blook` *(optional)* | `number` |  |
| `glook` *(optional)* | `number` |  |
| `blim` *(optional)* | `number` |  |
| `glim` *(optional)* | `number` |  |

### `ai.goodPlace(x, z, species?)` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

IsGoodPlaceForCharacter: a place its AI would walk to (no steep slope, water or trees).

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `z` | `number` |  |
| `species` *(optional)* | `Species` |  |

| Returns | |
|---|---|
| `boolean` |  |

---
[All of the API](../README.md#lua-api-reference)
