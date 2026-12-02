"""clean_blend.py: rewrites .blend files without what Blender keeps of the session that saved them.

    blender -b --factory-startup -P tools/gltf/clean_blend.py -- <file.blend> [<file.blend> ...]

A .blend saved the usual way also holds Blender's window manager: among other things the file browser's last folder,
which is the home folder of the computer it was made on. Each file is opened and written again over itself:
every data-block of the scene (objects, meshes, armatures, actions, materials, packed images ...), compressed, without
the window manager, screens and workspaces. Blender opens it in its current layout."""
import os
import sys

import bpy


# the window manager, screens and workspaces stay out of a shared .blend: Blender keeps the session in them (the file
# browser's last folder, i.e. the home folder of the computer it was made on, and the operators run)
SESSION_DATA = {"window_managers", "screens", "workspaces"}


def save_blend(path):
    """path: every data-block of the scene (objects, meshes, armatures, actions, materials, packed images ...),
    compressed, and nothing of the session that made it; Blender opens it in its current layout. A render output
    left on an absolute path (a render's temporary folder) goes back to "//", next to the file."""
    for scene in bpy.data.scenes:
        if os.path.isabs(scene.render.filepath):
            scene.render.filepath = "_" * 1000  # (the field has a fixed size: the old path's bytes would stay behind
            scene.render.filepath = "//"        # a shorter new one in the file)
    blocks = set()
    for attr in dir(bpy.data):
        coll = getattr(bpy.data, attr, None)
        if attr not in SESSION_DATA and isinstance(coll, bpy.types.bpy_prop_collection) and len(coll) \
                and isinstance(coll[0], bpy.types.ID):
            blocks.update(block for block in coll if block.library is None and not isinstance(block, bpy.types.Library))
    if os.path.exists(path):
        os.remove(path)  # (written in place: no .blend1 backup)
    bpy.data.libraries.write(path, blocks, path_remap="NONE", fake_user=False, compress=True)


for path in sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []:
    path = os.path.abspath(path)
    bpy.ops.wm.open_mainfile(filepath=path, load_ui=False)
    save_blend(path)
    print("clean_blend: %s" % path)
