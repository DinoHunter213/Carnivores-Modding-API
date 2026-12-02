# Extra Dinos

Six new dinosaurs to hunt in Carnivores: Dinosaur Hunter HD: the **Compsognathus**, the **Therizinosaurus**, the
**Diplodocus**, the **Giganotosaurus**, the **Baryonyx** and the **Concavenator**. Each has its own model, skeleton,
animations, texture, sounds, hunt-menu picture and card, and a behaviour of its own written in Lua. Everything is made
from scratch (the models in Blender, the sounds synthesized), so you can share it and change it freely.

<img src="../../screenshots/extra_dinos.jpg" alt="A Giganotosaurus, a Concavenator, a Diplodocus, a Baryonyx, a Therizinosaurus and three Compsognathus on open ground" width="640">

Needs version 2.4.0 or newer (the models are glTF files:
[Models from Blender](https://dinohunter213.github.io/Carnivores-Modding-API/guides/gltf.html)).

## Installing

- **Windows and Linux**: copy the `extra_dinos` folder into the `mods` folder next to the game, and switch it on in
  **MODS**.
- **Android**: zip the folder (or use the zip you downloaded) and import it: **MODS** → **Installed** → **Import mod
  (.zip)**, then **Apply**. *Use a folder...* in the same tab works too.

The six dinosaurs are on the hunt menu's **second dinosaur page** (the arrows above the cells). License them like the
game's own and they live on every map: the game places them as it places its own species, the Compsognathus in packs
of 4 to 7, the Diplodocus alone or in herds of two or three, the others alone (the Giganotosaurus, like the T-Rex, not
in every hunt). Switched off, they are gone from the menu and the maps.

| Dinosaur | Length | Licence | Score | Built on (the AI whose animation slots it uses) |
|---|---|---|---|---|
| Compsognathus | 2.5 m | 120 | 8 | Coelophysis |
| Therizinosaurus | 9 m | 700 | 40 | Gigantoraptor |
| Diplodocus | 24 m | 600 | 35 | Amargasaurus |
| Giganotosaurus | 12-15 m | 1400 | 65 | T-Rex |
| Baryonyx | 9 m | 800 | 45 | Carnotaurus |
| Concavenator | 6.5 m | 650 | 38 | Ceratosaurus |

## The dinosaurs and how to hunt them

Every dinosaur notices you the way the game's own do: by sight and smell, with the wind, cover, camouflage and cover
scent counting, and it hears your shots as far as each weapon's noise carries. What it does then is its own. The
header of each `<id>/brain.lua` describes every state in detail.

**Compsognathus**: a skittish pack scavenger (shown 2.5 m long, bigger than the real animal, so that it is not lost
in the grass). The pack forages and moves on together, chirping to each other. When one of them notices you, they all
stop and stare, then shadow you 12-22 m off, keeping to your back. A member you look at freezes and stares back;
stand still for a few seconds (or be wounded) and the best-placed one darts in at a run and nips at your heel (8
health), then runs off. A shot nearby, a hit or a kill scatters the pack; it regroups a few seconds later, chirping,
and comes back. They feed on bodies they find, and on you when you die near them.
*Hunting it*: keep moving and turn to face the one that darts in; any weapon kills one (health 2). The decoy call
brings a roaming pack to you.

**Therizinosaurus**: a solitary plant eater that guards a home range of 60 m around the place where it appeared. A
hunter outside its range is watched, then left alone. Inside it, you are warned: it rears up, spreads its scythe
claws and hisses, again and again; come closer, stay deep in its range or walk within 20 m, and it charges (from far
off, a bluff charge first). A hit makes it charge at once, wherever you stand, and stay enraged for 25 s. After a chase
it walks back home.
*Hunting it*: shoot from outside its range with a rifle, or slip away when it warns you: it chases you only until you
are 20 m beyond its range (90 m while enraged).

**Diplodocus**: a gentle giant in small herds. The oldest one leads, the others follow at its flanks; they graze for
a long time in one place, raise their necks to look round, and move on. It sees poorly, so you can get close. A herd
that notices you looks up and walks away together. Come within 24 m and it rumbles and turns its tail to you; stay
close behind it or beside its flank and it lashes its whip tail (70 of your 128 health: one lash is survived from full
health). A shot close by or a hit makes it rear up with a bellow and the herd stampedes.
*Hunting it*: approach from the front, never along its flanks or behind it; it takes a lot of hits (health 30), so
bring a heavy gun.

**Giganotosaurus**: the apex stalker. It roams far, stopping to scent the air: a hunter upwind is smelled 60-115 m
away. Once it has your scent it stalks you, creeping closer and drifting round to your downwind side, sniffing every
few seconds, and freezes while you look its way. When it sees you within 50 m, finds you within 24 m by scent, sees
you run, or is shot, it roars and charges: relentless, it never flees, and every hit makes it faster and angrier. It
calls, and comes to the decoy call and to a kill. Unlike the T-Rex it dies from body shots (health 40); a shot into an
eye still kills it at once.
*Hunting it*: keep the wind in your face, use cover scent, and look round often: a stalking Giganotosaurus freezes
for a few seconds when you face it. Take the shot from far off with the heaviest gun you have.

**Baryonyx**: a river ambusher. It finds shallows near a bank and lurks there crouched, its snout at the surface,
fishing now and then, rising to look round, or basking on the bank. When it notices you it stays down and watches,
and bursts out of the water at you when you come within 14 m, look away within 28 m, or turn your back within 40 m;
linger near its water and it glides closer through the water while you are not looking. On land it gives up 55 m
from the water and walks back. Shot from beyond 90 m, it slips away through the water to another place. Away from
water it prowls and stalks like a land predator.
*Hunting it*: scan the shallows before you walk along a shore, and keep your eyes on it once you have found it. Hit
within 90 m, it bursts out and charges: shoot from far enough to finish it before it reaches you, or run inland, away
from its water.

**Concavenator**: a big, aggressive patroller with a hump on its back. It walks a beat of five posts round the place
where it appeared, marking each one. Its nose does more than the game's test: a faint scent on the wind makes it stop
and sniff, and it follows your trail on the ground (where you walked in the last 90 s; 35 s with cover scent; water
and a relocation break it). It comes running to a shot and to a kill. Noticing you, it rears and arches its back
under the hump, roaring; run, come within 10 m or shoot and it charges, relentless; lost, it searches the place and
follows your trail. Every hit makes it faster; badly hurt it weaves as it comes in.
*Hunting it*: cover scent, and cross water to break your trail; take your shot during its display.

## What is in it

| File | What |
|---|---|
| `mod.json` | the mod: Dinosaur Hunter only, API 4 |
| `content/species/<id>.json` | each species ([Content packs](https://dinohunter213.github.io/Carnivores-Modding-API/guides/content.html)): the AI it is built on, its model file, card in four languages, price, score, health, size, senses, group size, menu pictures and calls |
| `<id>/<id>.glb` | the model the game loads: mesh, skeleton, the 512 x 512 texture and every animation (one action each) |
| `<id>/<id>.blend` | its Blender source, to open and change |
| `<id>/<id>.cat` | the character: its animations in the order of the AI it is built on, then the extra ones its brain plays, and its sounds |
| `<id>/sounds/` | its sounds: the ones the `.cat` names, the brain's (threat, alert, attack and one of its own) and three decoy calls |
| `<id>/<id>_icon.tga`, `<id>_icon_locked.tga` | the hunt-menu pictures, licensed and locked (180 x 200, like the game's own) |
| `<id>/brain.lua` | its behaviour, a Lua brain |
| `brains/common.lua` | the brain module all six are built on |
| `main.lua` | gives every creature of the six species its brain when it appears (and again after **F9**, the reload) |

## How it was made, and how to change it

**Models.** Each dinosaur was made in Blender: a body grown on an edge skeleton, a painted texture, an armature, and
every animation keyed with the legs placed by IK and the feet planted; the game version has about as many points as
the game's own creatures of its size (360-1300). Its `.blend`, with every action, is next to its `.glb`.

**Changing a model in Blender.** Open `<id>/<id>.blend`, change the mesh, the texture or an action, then File →
Export → glTF 2.0: glTF Binary, Animation mode Actions, Images PNG, saved over `<id>/<id>.glb`. Keep the actions'
names: the `.cat` names them in the order the AI plays them. Start a hunt (or press **Apply** in MODS) and the game
reads the new file. Before you share a `.blend`, run `tools/gltf/clean_blend.py` on it (Blender keeps your home
folder in the file).

**Hunt-menu pictures.** `<id>_icon.tga` and `<id>_icon_locked.tga` are 180 x 200 TGA pictures (licensed, locked),
rendered from the model in the look of the game's own cells. Replace them with pictures of your own of that size.

**Sounds.** Every sound is synthesized (no recordings) and is a plain WAV in `<id>/sounds/`; the `.cat` says which
plays with which animation. Replace any of them with your own; the footsteps are timed to the walk and run
animations.

**Behaviour.** Each `<id>/brain.lua` replaces the species' AI with states (graze, stalk, charge ...), each with a time
limit, built on `brains/common.lua`. Its numbers (distances in game units, 128 = 1 m; times in seconds) are named at
the top of the file. Change them, save, and press **F9** in a hunt: the creatures get the new brain at once.

**Your own brain.** `brains/common.lua` does the work every brain needs: the game's senses and noticing, shots, hits,
calls and alarms turned into handlers, states with time limits and a watchdog for a creature that gets stuck, and
helpers that hand single frames to the game's own movement (its walk with the way round trees, its chase and its kill
with the death camera). Its header documents every field and helper. A small brain for a species `mydino` (add
`"mydino"` to the list in `main.lua`):

```lua
-- mydino/brain.lua: grazes with its species' own calm AI; when it notices the hunter (or is hurt) it runs 40 m away
-- from him, then grazes again
local B = require("brains.common")

local function away(c, d, metres)   -- a point away from where it last knew the hunter to be
  local dx, dz = c.x - d.lastX, c.z - d.lastZ
  local l = math.sqrt(dx * dx + dz * dz) + 1
  return c.x + dx / l * metres * B.M, c.z + dz / l * metres * B.M
end

return B.define{
  species = "mydino",
  start = "graze",
  states = {
    graze = {limit = 120, run = function(c, d, dt) B.stockCalm(c, d) end},
    flee = {mode = "aware", limit = 15, stuck = 3, next = "graze",
            enter = function(c, d) d.tx, d.tz = away(c, d, 40) end,
            run = function(c, d, dt)
              local left = B.goTo(c, d, d.tx, d.tz, true)
              if left and left < 400 then B.set(c, d, "graze", "safe") end
            end},
  },
  onNotice = function(c, d, cause) B.set(c, d, "flee", cause) end,
  onHit = function(c, d, hit) B.set(c, d, "flee", "hit") end,
}
```

The guide [Creature behaviour](https://dinohunter213.github.io/Carnivores-Modding-API/guides/behaviour.html) explains
brains and the movement functions they use.

## License

MIT, like the other examples: use it, copy it into your own mods, change it.
