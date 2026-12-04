# Nightfall: a horror hunt

A horror mode for Carnivores: Dinosaur Hunter HD, built only on the Mod API: weather, shaders, sounds, the hunter's
view, a HUD of its own and a Lua brain. Pick the map **Nightfall** (Manya Jungle, night only) and the species **The
Caller** in the hunt menu. You are dropped off at 21:00 in an empty jungle, alone; the pickup comes at dawn. Every
other hunt plays exactly as the game does.

**The night.** The survey team left four radio beacons around the landing zone, the first right by the drop-off:
find the others by their red light and beam (and, close, their beep), and switch them all on, or the ship cannot find
you. Be back at the landing zone at dawn. Something out there is in no hurry: first you only hear it.

**Controls.** F: the flashlight (phone: the flashlight button in the binoculars' place); its battery charges while it
is off. C: crouch and hide (PC); crouched, still and dark you are hard to find. E at a beacon: switch it on; by a page
on the ground: read it (phone: USE, shown when there is something to use). Enter or Space skips the drop-off. The map, the binoculars, the call and the supply drop do not work on
Nightfall. The mod menu (F1, Settings) sets the night's length (2 to 20 minutes, 12 by default) and can turn the head
bob off.

**Game versions.** It needs the Mod API 4 (2.4.0) and plays the same on newer games. From API 5 (2.5.0) it also
silences the map's own jungle ambience for the night (`sound.ambience`) and lets it come back at dawn; on 2.4.0 the
jungle keeps its sounds. From 2.5.0 the map also starts straight away when you press NEXT on it, with only the pistol
(the map's `loadout`); on 2.4.0 you pick The Caller and your weapons in the hunt menu as usual.

| File | What |
|---|---|
| `main.lua` | the night: the look (moonlight, black fog, storms and lightning), the flashlight and its battery, stamina, hiding, fear (heartbeat, panic, adrenaline), the hunter's view and thoughts, the watch, the radio, dawn |
| `beacons.lua` | the four radio beacons: where they stand each night, their light, beam and beep, switching them on, the survey team's notes beside them |
| `scenes.lua` | the drop-off, the pickup at dawn and the end (it drags you off), played with the hunter's own view |
| `stalker.lua` | the Caller's brain and the night's events: from far sounds to peeks from cover, sightings, stalking, mimicry, searching for a hidden hunter and the last stand at dawn |
| `caller/` | the Caller: model, animations and menu pictures (made in Blender: its `.blend` is the source) |
| `content/dinohunter/` | the map and the species (content packs) |
| `sounds/` | the mod's sounds (see Credits) |
| `DESIGN.md` | how it is meant to play, and how the look works |

## Credits

Recorded sounds, all CC0 (public domain) from [OpenGameArt](https://opengameart.org), cut and processed for the mod:

| Sounds | From | Author |
|---|---|---|
| `nf_heartbeat` | [Heartbeat sounds](https://opengameart.org/content/heartbeat-sounds) | bart |
| `nf_pant1`, `nf_pant2`, `nf_exhale` | [Breathing Tired](https://opengameart.org/content/breathing-tired) | mikeask |
| `nf_shriek`, `nf_roar`, `nf_snarl1`-`3` | [Monster snarls](https://opengameart.org/content/monster-snarls) | Darsycho |
| `nf_growl1`-`4`, `nf_breath` | [Silent beast growls](https://opengameart.org/content/silent-beast-growls4) | pauliuw |
| `nf_hurt1`, `nf_hurt2`, `nf_death` | [Monster Sound Effects Pack](https://opengameart.org/content/monster-sound-effects-pack) | Ogrebane |
| `nf_beep` | [Sound Blip Echo](https://opengameart.org/content/sound-blip-echo) | Jetxp |
| `nf_write` | [Pencil Sounds](https://opengameart.org/content/pencil-sounds) | AntumDeluge (from NachtmahrTV's recording) |
| `nf_paper` | [Opening and Closing a Map Sounds](https://opengameart.org/content/opening-and-closing-a-map-sounds) | Spring Spring |
| `nf_paper_down` | [Various Paper Sound Effects](https://opengameart.org/content/various-paper-sound-effects) | Luckius |

The flashlight clicks, the beacons' static, the Caller's throat clicks, its footfalls and the snapping branch are
synthesized for the mod. The night's other sounds (the hunter's steps, rustling, the dinosaur calls, the drop ship) are
the game's own, played by name.
