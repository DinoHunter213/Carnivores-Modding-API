# camera

*A follow camera on any creature.*

## Functions

### `camera.follow(creature, distance?)`

The camera follows a creature; the mouse orbits around it. The hunter moves with the camera, so creatures may notice him: combine with world.invisible. When it ends (`camera.follow(nil)`, the creature is gone, the scripts unload), the hunter stays where the camera took him: move him back yourself (`player.teleport`) if he should be where he was.

| Parameter | Type | |
|---|---|---|
| `creature` | `Creature` \| `nil` | nil = the hunter's own view again |
| `distance` *(optional)* | `number` | distance behind it |

```lua
camera.follow(world.nearest("trex"), 2500)
```

### `camera.following()` &rarr; `Creature|nil`

The creature the camera follows.

| Returns | |
|---|---|
| `Creature` \| `nil` |  |

### `camera.distance(distance?)` &rarr; `number`

Distance of the follow camera (default 1500 plus the creature's size).

| Parameter | Type | |
|---|---|---|
| `distance` *(optional)* | `number` | new distance |

| Returns | |
|---|---|
| `number` | the distance |

### `camera.orbit(degreesPerSecond)`

Slowly circles the followed creature (for showcases).

| Parameter | Type | |
|---|---|---|
| `degreesPerSecond` | `number` | 0 = off |

---
[All of the API](../README.md#lua-api-reference)
