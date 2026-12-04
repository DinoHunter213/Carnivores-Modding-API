# Nightfall: design notes

A horror hunt for Dinosaur Hunter, built only on the Mod API: weather, shaders, sounds, the camera (the hunter's
view) for cutscenes, and a Lua brain. Its own map and species, so every other hunt plays exactly as before.

## The run

- Pick the map **Nightfall** (Manya Jungle, night only) and the species **the Caller** (only licensable there).
- Drop-off at dusk (cutscene): the ship leaves, the radio says pickup is at dawn. A watch counts the night
  (21:00 to 06:00 in about 12 minutes).
- The wildlife goes quiet, the fog closes in, a storm comes and goes. Something is out there.
- **Survive till dawn.** At dawn the fog lifts and the Caller makes its last stand: kill it for the trophy, or
  reach the pickup.

## The Caller

An original creature (no skull head, no antlers): too tall, gaunt, pale and hairless, bird-like legs that bend
backward, very long arms with three thin fingers that drag in the grass, a long narrow eyeless head, and a throat
sac that swells when it imitates a sound. Hunched while it stalks; it unfolds to full height when it stands.

## Its brain: stages that escalate through the night

1. **Glimpses**: a shape at the edge of the fog or in a lightning flash, gone when you look.
2. **Stalking**: follows out of sight, moves only while you look away; footsteps that stop when you stop.
3. **Mimicry**: the game's own sounds from where nothing is: your footsteps behind you, rustling bushes, a
   dinosaur call, your own decoy call answered, a hunter's scream far away. Its throat sac swells.
4. **Testing**: comes closer, backs off when you aim at it.
5. **Attack**: when you are vulnerable (reloading, running, in the open, flashlight off). Shot, it flees,
   wounded and angrier. It cannot die before dawn.
6. **Dawn**: the last stand. Now it can be killed.

Dread: a hidden value that rises with its closeness and what you saw or heard; it drives the heartbeat, the
picture (grain, vignette, afterimages) and how bold the Caller gets.

## Atmosphere

Night only, black fog, cold desaturated grade, grain and vignette; storms whose lightning reveals; a flashlight
(post shader: a warm cone over a crushed-dark world; F, or a button on the phone) that lights the way but makes you
easier to see; heartbeat when it is near; carcasses as signs.

## Camera feel

The hunter's view moved by the script on top of the mouse (each frame adds only its change, so aiming is never
fought): a step bob while walking (a nod and a sway, faster at a run), breathing while standing, a tremble that
grows with dread, a flinch (a jolt and a short world shake) on scares, shake when something heavy is close.

## How the look works

The night textures are almost black, so: `shader.world.exposure` lifts the world (a little: moonlight; a lot: the
flashlight), the weather's fog (its colour is the black sky, `cover = 1`) sets how far you see (near with the light),
a post shader darkens everything outside the beam, and `sunColor` / `shadowColor` give a cold moon that lights the
creatures (the map's own night light leaves them black). Lightning: the game's flash is lost in this dark, so the
script strobes the exposure and the fog on the `lightning` event.

## Cutscenes (the hunter's view driven by the script, HUD hidden, letterbox)

Drop-off at dusk; the first sighting; death (it drags you into the fog); dawn (the last stand); pickup.

## Build order

1. Atmosphere: map, look, fog, storm cycles, flashlight, watch, radio text. (Stand-in Caller: a pale raptor.)
2. The brain with the stand-in.
3. The Caller's model and animations (Blender generator), menu picture and card.
4. Sounds of our own (heartbeat, breathing, throat sac) next to the game's.
5. Cutscenes.
6. Tests, docs, a trailer.
