# Swiftclaw: a dinosaur from Blender

A new hunt species for Carnivores: Dinosaur Hunter HD, made entirely in Blender and loaded by the game as a glTF
model ([Models from Blender: glTF](https://dinohunter213.github.io/Carnivores-Modding-API/guides/gltf.html)).

| File | What |
|---|---|
| `swiftclaw.glb` | the model: mesh, skeleton, texture and the eight animations (Blender: File → Export → glTF Binary) |
| `swiftclaw.blend` | its Blender source: open it, change the model, the texture or an action, export again |
| `swiftclaw.cat` | the character: which animation plays in which slot of the Velociraptor's AI, and its sounds (the game's own) |
| `content/species/swiftclaw.json` | the content pack: a copy of the Velociraptor with this model, its name, card, price and menu picture |
| `swiftclaw_icon.tga`, `swiftclaw_icon_locked.tga` | the hunt-menu cell, licensed and locked (180 x 200, like the game's own) |

**Changing it.** Open `swiftclaw.blend`, edit, then File → Export → glTF 2.0: format glTF Binary, Animation mode
Actions, Images PNG, save over `swiftclaw.glb`. Start a hunt (or press Apply in the Mods screen): the game reads the
new file. The actions must keep their names (`run`, `walk`, `slide`, `swim`, `jump`, `die`, `eat`, `sleep`): the
`.cat` lists them in the order the Velociraptor's AI plays them.

Everything in it was made from scratch in Blender; its `.blend` has every action.
