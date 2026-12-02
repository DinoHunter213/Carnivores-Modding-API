# Extra Guns

Four new weapons for Carnivores: Dinosaur Hunter HD: an **Auto Shotgun**, a **Lever-Action Rifle**, a **Harpoon Gun**
and a **.577 Express Rifle**. Each has its own model with the hunter's hands, its own animations (taking it out,
firing, reloading, putting it away), sounds, stats, card and hunt-menu picture. Everything is made from scratch (the
models in Blender, the sounds synthesized), so you can share it and change it freely. No script: a content
pack.

<img src="../../screenshots/extra_guns.jpg" alt="The Harpoon Gun in the hunter's hands: he slides a new harpoon into the barrel, a Concavenator on the ridge ahead" width="640">

Needs version 2.4.0 or newer (the models are glTF files:
[Models from Blender](https://dinohunter213.github.io/Carnivores-Modding-API/guides/gltf.html)).

## Installing

- **Windows and Linux**: copy the `extra_guns` folder into the `mods` folder next to the game, and switch it on in
  **MODS**.
- **Android**: zip the folder (or use the zip you downloaded) and import it: **MODS** → **Installed** → **Import mod
  (.zip)**, then **Apply**. *Use a folder...* in the same tab works too.

The guns are on the hunt menu's **second weapon page** (the arrows above the cells): buy the licence, then pick the
gun for a hunt like the game's own. Each one takes the slot of one of the game's weapons (its place among the weapons,
its reload and recoil, how its shots fly): picking it puts that weapon back, and in the hunt the new gun is where that
one would be. As each uses a different slot, you can take all four on one hunt. Switched off, they are gone from the
menu.

## The guns

| | Auto Shotgun | Lever-Action Rifle | Harpoon Gun | .577 Express Rifle |
|---|---|---|---|---|
| Slot of | the shotgun | the rifle | the crossbow | the double-barrelled shotgun |
| Power | 1.2 per pellet, 6 pellets (shotgun 1.0) | 5 (rifle 4) | 12 (crossbow 6) | 12 (double-barrel 1.0 per pellet) |
| Precision | 0.35 (shotgun 0.3) | 1.7 (rifle 1.8) | 1.4 (crossbow 1.0) | 2.0 |
| Loudness | 1.6 (shotgun 1.5) | 1.3 (rifle 1.5) | 0.25 (crossbow 0.4) | 2.2, the loudest |
| Rate | 2.6 (shotgun 1.2) | 1.6 | 0.45 (crossbow 1.0) | 0.7 |
| Rounds per hunt | 32 | 24 | 10 | 12 |
| Magazine | 8 | 8 | 1 | 4 |
| Licence, ammunition | 700, 30 | 900, 35 | 1100, 45 | 2400, 90 |

Power is the damage of one hit (a Velociraptor has 6 health, the Giganotosaurus of Extra Dinos 40), precision how
tightly the shots group (2: no spread), loudness how far the creatures hear a shot (1: about 114 m), rate the shots a
second at most. When the magazine is empty the gun reloads with its own animation.

**Auto Shotgun**: a semi-automatic 12-gauge. The bolt cycles itself after every shot and throws the red hull out, so
it fires more than twice as fast as the pump gun: eight shells as fast as you can aim, then the hunter rolls it over
and pushes new shells into the loading port one by one. A little harder hitting and a little louder than the shotgun.
Black alloy receiver with an engraved hunting scene on its left side (a T. rex under a volcano), a ventilated rib with
a brass bead, walnut stock.

**Lever-Action Rifle**: a big-bore 1886-style lever action with an octagonal barrel and a colour case-hardened
receiver. One throw of the lever loads the next of the eight rounds in the tube under the barrel; reloading feeds
them one by one through the gate on the receiver's side, which takes time. It hits harder than the game's rifle and is
a little quieter. You look over a semi-buckhorn rear sight to a brass bead.

**Harpoon Gun**: a heavy pneumatic launcher for big game. Its barbed harpoon hits as hard as the Express Rifle's
bullet, and the shot is the quietest of all, quieter than the crossbow's; the harpoon flies like the crossbow's bolts
and drops with distance. But it holds one harpoon: after every shot the hunter slides a new one into the barrel and
pumps the air tank up again (the brass gauge's needle climbs), so it fires slowly. Aim with the harpoon's tip: it
points at where the shot goes.

**.577 Express Rifle**: a heavy bolt-action rifle for dangerous game, with open express sights: the gold bead in the
rear sight's wide V. Each of its four rounds hits hard enough to stop a charging carnivore, and it is the most precise
of the four, but the bolt is slow (the hunter works it after every shot and the spent case flies out) and the blast
carries for miles. The view while it is out is a little closer than the rifle's.

## What is in it

| File | What |
|---|---|
| `mod.json` | the mod: Dinosaur Hunter only, API 4 |
| `content/weapons/<id>.json` | each weapon ([Content packs](https://dinohunter213.github.io/Carnivores-Modding-API/guides/content.html#weapons-contentweaponsjson)): the game's weapon whose slot it takes, its model file, name and card in four languages, stats, prices and menu pictures |
| `<id>/<id>.glb` | the model the game loads: the gun and the hunter's arms on one skeleton, the 512 x 512 texture, and the animations (take, fire, put away, reload) |
| `<id>/<id>.blend` | its Blender source, to open and change |
| `<id>/<id>.cat` | the weapon's character: its model, its animations in the order of the slot's own weapon, and their sounds |
| `<id>/sounds/` | its sounds: taking it out, the shot (with the action that follows it), putting it away, the reload |
| `<id>/<id>_icon.tga`, `<id>_icon_locked.tga` | the hunt-menu pictures, licensed and locked (180 x 200, like the game's own) |

## How it was made, and how to change it

**Models.** Each gun was made in Blender: the parts modelled at their real size and painted (the light is painted
into the texture: the game draws weapons unlit), rigged with a bone per moving part, and every animation keyed to
a timeline the sounds follow. The hunter's hands and arms are the same for every gun. A weapon model is seen from
the eye: its origin is the eye and it points along Blender's +Y. Its `.blend` is next to its `.glb`.

**Changing a model in Blender.** Open `<id>/<id>.blend`, change it, then File → Export → glTF 2.0: glTF Binary,
Animation mode Actions, Images PNG, saved over `<id>/<id>.glb`. Keep the actions' names: the `.cat` names them in
the order of the slot's weapon (take, fire, put away, and reload for those that have one). Before you share a
`.blend`, run `tools/gltf/clean_blend.py` on it (Blender keeps your home folder in the file).

**Hunt-menu pictures.** `<id>_icon.tga` and `<id>_icon_locked.tga` are 180 x 200 TGA pictures (licensed, locked) in
the look of the game's gun pictures (the gun alone, lying diagonally). Replace them with pictures of your own.

**Sounds.** Every sound is synthesized (no recordings) and is a plain WAV in `<id>/sounds/`, each event (a shot, a
clack, a latch, a shell) timed to its animation; the `.cat` says which plays with which. Replace any of them with
your own.

**Stats.** Change the numbers in `content/weapons/<id>.json` (power, precision, loudness, rate, rounds, magazine,
prices) and press **Apply** in MODS; the card's bars are part of its `info` text. To make a new gun from one of these,
copy its folder and its JSON, give them a new id, and point `base` at the game's weapon whose slot it should take.

## License

MIT, like the other examples: use it, copy it into your own mods, change it.
