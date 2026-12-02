"""Import a Carnivores character into Blender and export it as glTF binary (.glb).

Part of the glTF tools of the Carnivores Mod API (tools/gltf/). It reads a
character the way the game does (.cat -> .3dn model, .ani animations, texture)
and rebuilds it in Blender:

* the mesh, with UVs and its texture (decoded from .pkm / .tga / .crthd / .crt)
  in a material per face-flag combination;
* one shape key per animation frame, and one action per animation slot that
  keys the shape keys frame by frame: at frame i only key i has weight 1, with
  linear interpolation, at the file's frame rate (kps). The scene runs at
  30 fps, so the keys sit at frame i * 30 / kps (fractional frames).

Then it exports a .glb with Blender's glTF exporter (actions, shape keys, PNG
texture embedded). The engine turns that .glb back into the game's data.

Usage (Blender 4.4 or newer, headless):

    blender -b --factory-startup -P tools/gltf/carnivores_to_blender.py -- \\
        DATA_DIR CAT OUT.glb [--cat] [--names run,walk,...] [--blend OUT.blend]

    DATA_DIR    the game's data folder or a mod folder; files are found by
                their bare name in any sub-folder, like the game finds them
    CAT         the character: velo2, velo2.cat or a path to a .cat file
    OUT.glb     the glTF binary to write (absolute path recommended)
    --cat       also write OUT.cat next to the .glb: the source .cat with the
                model renamed to OUT.3dn and the animations to OUT_<action>;
                the sound slots stay as they are
    --names     comma separated action names, one per animation slot, instead
                of the automatic ones
    --blend     also save the Blender scene to this .blend file

Action names: the suffix of the .ani file when it means something
(utahraptor_walk -> "walk"), else "anim<slot>" (velo2_animation_3 -> "anim3").
The engine names each animation's .ani "<glb name>_<action name>".

Conventions (glTF <-> game file space). 1 model unit = 1/128 m. Creature
files are +Y up, feet at Y = 0, facing -Z, file +X = the creature's left side.

    glTF     (x, y, z)  = (x_file, y_file, -z_file) / 128
    Blender  (x, y, z)  = (x_file, z_file,  y_file) / 128   (faces -Y, Z up)
    faces    (a, b, c) -> (a, c, b)    the mapping is a mirror: winding flips
    UV       u = u_file / 255,  v_blender = 1 - v_file / 255
    flags    1 (double-sided) -> material without backface culling
             16 (instant kill) -> material name contains "[kill]"
             4 or 8 (shots pass through) -> material name contains "[nohit]"
             (the other bits have no effect in the game and are dropped)

The same module is imported by the other scripts of this folder
(make_rigdino.py, make_rock.py, check_glb.py) for its readers and helpers.
"""

import argparse
import os
import re
import struct
import sys

import numpy as np

try:
    import bpy
except ImportError:  # the file readers also work outside Blender
    bpy = None

UNITS_PER_METRE = 128.0
ANI_UNIT = 1.0 / 8.0             # .ani coordinates are in 1/8 model units
SCENE_FPS = 30                   # the engine samples glTF animations at 30 fps
FLAG_DOUBLE_SIDED = 1
FLAG_NO_HIT = 4 | 8             # ignored by shots and collision traces
FLAG_INSTANT_KILL = 16
KILL_TAG = "[kill]"
NO_HIT_TAG = "[nohit]"
ALPHA_CUTOFF = 0.6               # world models cut out texels with alpha < 0.6
TEXTURE_EXTENSIONS = (".pkm", ".tga", ".crthd", ".crt")   # the game's search order
MAX_ANI_NAME = 31                # .cat "file" values: max 31 characters

# ---------------------------------------------------------------------------
# Data folder and file readers (plain Python + numpy)
# ---------------------------------------------------------------------------


def index_data(root):
    """Map every bare file name under root (symlinks followed) to its path.

    Like the game: names are exact (case included) and when two files share a
    name the first path in sorted order wins.
    """
    paths = []
    for dirpath, dirnames, filenames in os.walk(root, followlinks=True):
        for name in filenames:
            paths.append(os.path.join(dirpath, name))
    index = {}
    for path in sorted(paths, key=lambda p: os.path.relpath(p, root)):
        index.setdefault(os.path.basename(path), path)
    return index


_CAT_DELIMITERS = re.compile(r'[ \t\r\n=",]+')


def parse_cat(text):
    """Parse a .cat character file with the game's token rules.

    Returns {"title", "model", "animations": [{"file", "sound_index"}], "sounds": [file]}
    with the animation and sound slots 0 .. count-1 in order.
    """
    tokens = [t for t in _CAT_DELIMITERS.split(text) if t][1:]   # header word skipped
    result = {"title": None, "model": None}
    anims, sounds = {}, {}
    anim_count = sound_count = 0
    section, anim_id, sound_id = None, None, None
    pos = 0

    def take():
        nonlocal pos
        value = tokens[pos] if pos < len(tokens) else ""
        pos += 1
        return value

    while pos < len(tokens):
        key = take()
        if key.startswith("["):
            section = key.lower()
            continue
        if section == "[general]" and key in ("model", "title"):
            result[key] = take()
        elif section == "[animations]" and key == "count":
            anim_count = int(take())
        elif section == "[animations]" and key == "animation_id":
            anim_id = int(take())
            anims.setdefault(anim_id, {"file": "", "sound_index": None})
        elif section == "[animations]" and key == "file" and anim_id is not None:
            anims[anim_id]["file"] = take()
        elif section == "[animations]" and key == "sound_index" and anim_id is not None:
            anims[anim_id]["sound_index"] = int(take())
        elif section == "[sounds]" and key == "count":
            sound_count = int(take())
        elif section == "[sounds]" and key == "sound_id":
            sound_id = int(take())
            sounds.setdefault(sound_id, "")
        elif section == "[sounds]" and key == "file" and sound_id is not None:
            sounds[sound_id] = take()
        else:
            take()   # unknown key: the game skips exactly one token
    result["animations"] = [anims.get(i, {"file": "", "sound_index": None}) for i in range(anim_count)]
    result["sounds"] = [sounds.get(i, "") for i in range(sound_count)]
    return result


_FACE_DTYPE = np.dtype([("idx", "<i4", 3), ("uv", "<i2", 6), ("flags", "<u4"), ("unknown", "V24")])


def read_3dn(path):
    """Read a .3dn model: texture name, points (V, 3), faces (F, 3), uv (F, 3, 2), flags (F)."""
    with open(path, "rb") as f:
        data = f.read()
    point_count, face_count, _bones = struct.unpack_from("<3i", data, 0)
    texture = data[12:44].split(b"\0", 1)[0].decode("latin-1")
    has_sprite, = struct.unpack_from("<i", data, 44)
    offset = 48 + (32 if has_sprite else 0)
    points = np.frombuffer(data, "<f4", point_count * 4, offset).reshape(point_count, 4)[:, :3]
    offset += 16 * point_count
    faces = np.frombuffer(data, _FACE_DTYPE, face_count, offset)
    return {
        "texture": texture,
        "points": points.astype(np.float64),
        "faces": faces["idx"].astype(np.int64),
        "uv": faces["uv"].reshape(face_count, 3, 2).astype(np.float64),
        "flags": faces["flags"].astype(np.int64),
    }


def read_ani(path):
    """Read a .ani animation: (kps, frames (N, P, 3) in model units)."""
    with open(path, "rb") as f:
        data = f.read()
    kps, frame_count, point_count = struct.unpack_from("<3i", data, 0)
    frames = np.frombuffer(data, "<i2", frame_count * point_count * 3, 12)
    return kps, frames.reshape(frame_count, point_count, 3).astype(np.float64) * ANI_UNIT


def file_to_blender(points):
    """Model file coordinates (..., 3) -> Blender metres: (x, z, y) / 128."""
    p = np.asarray(points, dtype=np.float64)
    return np.stack([p[..., 0], p[..., 2], p[..., 1]], axis=-1) / UNITS_PER_METRE


def blender_to_file(points):
    """Blender metres (..., 3) -> model file coordinates: (x, z, y) * 128."""
    p = np.asarray(points, dtype=np.float64)
    return np.stack([p[..., 0], p[..., 2], p[..., 1]], axis=-1) * UNITS_PER_METRE


# --- textures ---------------------------------------------------------------

_ETC1_TABLES = np.array([[2, 8], [5, 17], [9, 29], [13, 42],
                         [18, 60], [24, 80], [33, 106], [47, 183]], dtype=np.int64)


def decode_etc1(blocks, width, height):
    """Decode ETC1 RGB blocks (row-major, top row first) to an (h, w, 3) uint8 array."""
    bw, bh = width // 4, height // 4
    words = np.frombuffer(blocks, ">u4", bw * bh * 2).reshape(bh, bw, 2).astype(np.int64)
    hi, lo = words[..., 0], words[..., 1]
    diff = (hi >> 1) & 1
    flip = hi & 1
    codeword = [(hi >> 5) & 7, (hi >> 2) & 7]

    def ext4(c):
        return (c << 4) | c

    def ext5(c):
        return (c << 3) | (c >> 2)

    base = [[None] * 3, [None] * 3]
    for ch, (s4a, s4b, s5, sd) in enumerate([(28, 24, 27, 24), (20, 16, 19, 16), (12, 8, 11, 8)]):
        c1 = (hi >> s5) & 31
        delta = (hi >> sd) & 7
        delta = np.where(delta >= 4, delta - 8, delta)
        c2 = np.clip(c1 + delta, 0, 31)
        base[0][ch] = np.where(diff == 1, ext5(c1), ext4((hi >> s4a) & 15))
        base[1][ch] = np.where(diff == 1, ext5(c2), ext4((hi >> s4b) & 15))

    out = np.zeros((bh, 4, bw, 4, 3), dtype=np.uint8)
    for x in range(4):
        for y in range(4):
            i = x * 4 + y
            msb = (lo >> (i + 16)) & 1
            lsb = (lo >> i) & 1
            second = np.where(flip == 1, y >= 2, x >= 2)
            table = np.where(second, codeword[1], codeword[0])
            magnitude = np.where(lsb == 1, _ETC1_TABLES[table, 1], _ETC1_TABLES[table, 0])
            modifier = np.where(msb == 1, -magnitude, magnitude)
            for ch in range(3):
                colour = np.where(second, base[1][ch], base[0][ch]) + modifier
                out[:, y, :, x, ch] = np.clip(colour, 0, 255)
    return out.reshape(height, width, 3)


def decode_texture(path):
    """Decode a game texture file to (rgba (h, w, 4) uint8 top row first, has_alpha)."""
    with open(path, "rb") as f:
        data = f.read()
    ext = os.path.splitext(path)[1].lower()
    if ext == ".pkm":
        if data[:4] != b"PKM ":
            raise ValueError(f"{path}: not a PKM file")
        width, height = struct.unpack_from(">HH", data, 8)
        rgb = decode_etc1(data[16:], width, height)
        alpha = np.full(rgb.shape[:2] + (1,), 255, np.uint8)
        return np.concatenate([rgb, alpha], axis=2), False
    if ext == ".tga":
        id_length, colour_map_type, image_type = data[0], data[1], data[2]
        width, height = struct.unpack_from("<HH", data, 12)
        bpp, descriptor = data[16], data[17]
        if colour_map_type or image_type not in (2, 3) or bpp not in (8, 24, 32):
            raise ValueError(f"{path}: the game reads only uncompressed 8/24/32-bit TGA")
        px = np.frombuffer(data, np.uint8, width * height * (bpp // 8), 18 + id_length)
        px = px.reshape(height, width, bpp // 8)
        if not descriptor & 0x20:      # bottom-up
            px = px[::-1]
        if bpp == 8:
            rgb, alpha = np.repeat(px, 3, axis=2), np.full((height, width, 1), 255, np.uint8)
        else:
            rgb = px[..., 2::-1]
            alpha = px[..., 3:4] if bpp == 32 else np.full((height, width, 1), 255, np.uint8)
        return np.concatenate([rgb, alpha], axis=2), bool((alpha < 255).any())
    if ext in (".crt", ".crthd", ".crtlm"):
        width, height, bpp = struct.unpack_from("<HHB", data, 0)
        if bpp not in (8, 24, 32):
            raise ValueError(f"{path}: CRT with bpp {bpp} (PVRTC) is not supported")
        px = np.frombuffer(data, np.uint8, width * height * (bpp // 8), 5).reshape(height, width, bpp // 8)
        if bpp == 8:
            px = np.repeat(px, 3, axis=2)
        alpha = px[..., 3:4] if bpp == 32 else np.full((height, width, 1), 255, np.uint8)
        return np.concatenate([px[..., :3], alpha], axis=2), bool((alpha < 255).any())
    raise ValueError(f"{path}: unknown texture format")


def find_texture(index, base):
    """The game's texture lookup: <base>.pkm, .tga, .crthd, then .crt."""
    for ext in TEXTURE_EXTENSIONS:
        if base + ext in index:
            return index[base + ext]
    return None


# --- naming -----------------------------------------------------------------

_GENERIC_SUFFIX = re.compile(r"^(anim(ation)?)?_?\d*$")


def sanitize(name):
    """Lowercase, every non-alphanumeric character turned into '_' (the engine's rule)."""
    return re.sub(r"[^a-z0-9]", "_", name.lower())


def action_names(files, prefixes):
    """Action name per animation slot from the .ani base names.

    The suffix after one of the prefixes (the .cat / model base name) is used
    when it is meaningful; "animation_3", "anim3" and empty suffixes become
    "anim<slot>". Names are made unique by appending the slot.
    """
    names = []
    prefixes = sorted({p.lower() for p in prefixes if p}, key=len, reverse=True)
    for slot, file in enumerate(files):
        base = file.lower()
        suffix = None
        for prefix in prefixes:
            if base.startswith(prefix + "_"):
                suffix = base[len(prefix) + 1:]
                break
        if suffix is None:
            suffix = base.split("_", 1)[1] if "_" in base else ""
        suffix = sanitize(suffix).strip("_")
        name = suffix if suffix and not _GENERIC_SUFFIX.match(suffix) else f"anim{slot}"
        if name in names:
            name = f"{name}_{slot}"
        names.append(name)
    return names


def write_cat(path, base, actions, sound_indices, sounds, title=None):
    """Write a .cat: model <base>.3dn, animation slots <base>_<action>, the given sound slots."""
    lines = ["carnivores_character", "", "[general]",
             f'title = "{title or base}"', f'model = "{base}.3dn"', "",
             "[animations]", f"count = {len(actions)}", ""]
    for slot, (action, sound) in enumerate(zip(actions, sound_indices)):
        file = f"{base}_{action}"
        if len(file) > MAX_ANI_NAME:
            print(f"WARNING: {file} is longer than {MAX_ANI_NAME} characters")
        lines.append(f"animation_id {slot}")
        lines.append(f'\tfile = "{file}"')
        if sound is not None:
            lines.append(f"\tsound_index = {sound}")
    lines += ["", "[sounds]", f"count = {len(sounds)}", ""]
    for slot, sound in enumerate(sounds):
        lines += [f"sound_id {slot}", f'\tfile = "{sound}"']
    with open(path, "w", encoding="cp1252", newline="\n") as f:
        f.write("\n".join(lines) + "\n")


# ---------------------------------------------------------------------------
# Blender side
# ---------------------------------------------------------------------------


def reset_scene(fps=SCENE_FPS):
    """Empty the scene (factory startup has a cube, a camera and a light)."""
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)
    for collection in (bpy.data.meshes, bpy.data.materials, bpy.data.actions,
                       bpy.data.armatures, bpy.data.images, bpy.data.cameras, bpy.data.lights):
        for block in list(collection):
            if block.users == 0:
                collection.remove(block)
    scene = bpy.context.scene
    scene.render.fps = fps
    scene.render.fps_base = 1.0
    return scene


def make_image(name, rgba):
    """A packed Blender image from an (h, w, 4) uint8 array, top row first."""
    height, width = rgba.shape[:2]
    image = bpy.data.images.new(name, width, height, alpha=True)
    image.pixels.foreach_set((rgba[::-1].astype(np.float32) / 255.0).ravel())
    image.file_format = "PNG"
    image.pack()
    return image


def make_material(name, image, double_sided=False, alpha=False):
    """Principled material with the image as base colour (what the glTF exporter writes)."""
    mat = bpy.data.materials.new(name)
    if not mat.node_tree:   # Blender < 5 needs use_nodes
        mat.use_nodes = True
    nodes, links = mat.node_tree.nodes, mat.node_tree.links
    bsdf = next(n for n in nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Roughness"].default_value = 1.0
    bsdf.inputs["Metallic"].default_value = 0.0
    if image is not None:
        tex = nodes.new("ShaderNodeTexImage")
        tex.image = image
        tex.interpolation = "Linear"      # the game: linear filtering, repeat wrap
        tex.extension = "REPEAT"
        tex.location = (-420, 260)
        links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
        if alpha:
            # alpha < cutoff -> 0: the exporter writes alphaMode MASK, alphaCutoff 0.6
            less = nodes.new("ShaderNodeMath")
            less.operation = "LESS_THAN"
            less.inputs[1].default_value = ALPHA_CUTOFF
            less.location = (-200, -100)
            invert = nodes.new("ShaderNodeMath")
            invert.operation = "SUBTRACT"
            invert.inputs[0].default_value = 1.0
            invert.location = (-40, -100)
            links.new(tex.outputs["Alpha"], less.inputs[0])
            links.new(less.outputs[0], invert.inputs[1])
            links.new(invert.outputs[0], bsdf.inputs["Alpha"])
    mat.use_backface_culling = not double_sided
    return mat


def split_shared_faces(faces, point_count):
    """Give faces that reuse another face's three points their own copies of them.

    The game's models have back-to-back face pairs (one thin part seen from
    both sides: the same three points, opposite winding). A Blender mesh
    cannot hold two faces on one vertex set, so the second face gets
    duplicates of its points. Returns (faces, point_map): point_map[i] is the
    model point of Blender vertex i (the first point_count are the points).
    """
    faces = faces.copy()
    point_map = list(range(point_count))
    seen = set()
    for i, face in enumerate(faces):
        key = frozenset(face.tolist())
        if key in seen:
            for corner in range(3):
                point_map.append(int(face[corner]))
                faces[i, corner] = len(point_map) - 1
        seen.add(key)
    return faces, np.array(point_map, dtype=np.int64)


def build_mesh(name, model, image, has_alpha=False):
    """A mesh object from a read_3dn() model, with UVs and flag materials.

    Returns (object, point_map); see split_shared_faces().
    """
    faces, point_map = split_shared_faces(model["faces"], len(model["points"]))
    verts = file_to_blender(model["points"][point_map])
    faces = faces[:, [0, 2, 1]]                          # mirrored mapping: flip winding
    uv = model["uv"][:, [0, 2, 1], :] / 255.0
    uv[..., 1] = 1.0 - uv[..., 1]                        # file v = 0 is the top row

    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts.tolist(), [], faces.tolist())
    uv_layer = mesh.uv_layers.new(name="UVMap")
    uv_layer.data.foreach_set("uv", uv.astype(np.float32).ravel())

    # one material per used (double-sided, instant-kill, no-hit) combination
    tex_name = model["texture"] or name
    keys = [(bool(f & FLAG_DOUBLE_SIDED), bool(f & FLAG_INSTANT_KILL), bool(f & FLAG_NO_HIT))
            for f in model["flags"]]
    slots = {}
    for key in sorted(set(keys)):
        double_sided, kill, no_hit = key
        mat_name = (tex_name + ("_2side" if double_sided else "") + (" " + KILL_TAG if kill else "")
                    + (" " + NO_HIT_TAG if no_hit else ""))
        slots[key] = len(mesh.materials)
        mesh.materials.append(make_material(mat_name, image, double_sided, has_alpha))
    mesh.polygons.foreach_set("material_index", [slots[k] for k in keys])
    mesh.polygons.foreach_set("use_smooth", [True] * len(mesh.polygons))
    mesh.update()
    if mesh.validate(verbose=True):
        print(f"WARNING: mesh {name} needed repairs: {len(mesh.vertices)} vertices, {len(mesh.polygons)} faces")

    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    return obj, point_map


def _new_action(name, id_type, target_name):
    """An action with one slot and its channelbag (Blender 4.4+ slotted actions)."""
    action = bpy.data.actions.new(name)
    slot = action.slots.new(id_type=id_type, name=target_name)
    strip = action.layers.new("Layer").strips.new(type="KEYFRAME")
    return action, slot, strip.channelbag(slot, ensure=True)


def push_to_nla(anim_data, action, slot, name):
    """Put an action on its own NLA track so the glTF exporter finds it.

    The track is muted (the viewport shows the rest pose), the strip is not
    (the exporter skips muted strips).
    """
    anim_data.action = action
    anim_data.action_slot = slot
    track = anim_data.nla_tracks.new()
    track.name = name
    strip = track.strips.new(name, int(action.frame_range[0]), action)
    if hasattr(strip, "action_slot"):
        strip.action_slot = slot
    track.mute = True
    anim_data.action = None


def add_vertex_animations(obj, animations, fps=SCENE_FPS):
    """Shape keys and actions for vertex animations.

    animations: list of (action name, kps, frames (N, V, 3) in Blender metres).
    Every frame becomes the shape key "<action>_fNN"; the action keys them so
    that at time i / kps only key i has weight 1 (linear in between).
    """
    obj.shape_key_add(name="Basis", from_mix=False)
    key = obj.data.shape_keys
    key.use_relative = True
    anim_data = key.animation_data_create()
    for name, kps, frames in animations:
        blocks = []
        for i, frame in enumerate(frames):
            block = obj.shape_key_add(name=f"{name}_f{i:02d}", from_mix=False)
            block.data.foreach_set("co", frame.astype(np.float32).ravel())
            block.value = 0.0
            blocks.append(block)
        action, slot, channelbag = _new_action(name, "KEY", key.name)
        times = np.arange(len(frames), dtype=np.float64) * fps / kps
        for i, block in enumerate(blocks):
            fcurve = channelbag.fcurves.new(f'key_blocks["{block.name}"].value')
            co = np.zeros((len(frames), 2))
            co[:, 0] = times
            co[i, 1] = 1.0
            fcurve.keyframe_points.add(len(frames))
            fcurve.keyframe_points.foreach_set("co", co.ravel())
            for point in fcurve.keyframe_points:
                point.interpolation = "LINEAR"
            fcurve.update()
        action["kps"] = kps
        action["frames"] = len(frames)
        push_to_nla(anim_data, action, slot, name)


def import_character(data_dir, cat, names=None, animations=True, fps=SCENE_FPS, index=None):
    """Build a game character in the current scene.

    Returns (object, info) where info holds the parsed .cat ("cat"), the
    action names per slot ("actions"), the kps per slot ("kps"), the
    texture file used ("texture_path") and the model point of each mesh
    vertex ("point_map").
    """
    index = index or index_data(data_dir)
    if os.path.isfile(cat):
        cat_path = cat
    else:
        cat_file = cat if cat.endswith(".cat") else cat + ".cat"
        cat_path = index.get(cat_file)
        if cat_path is None:
            raise FileNotFoundError(f"{cat_file} not found under {data_dir}")
    cat_base = os.path.splitext(os.path.basename(cat_path))[0]
    with open(cat_path, encoding="cp1252", errors="replace") as f:
        info = {"cat": parse_cat(f.read())}
    model_file = info["cat"]["model"]
    if model_file not in index:
        raise FileNotFoundError(f"model {model_file} not found")
    model = read_3dn(index[model_file])
    model_base = os.path.splitext(model_file)[0]

    image, has_alpha = None, False
    texture_path = find_texture(index, model["texture"]) if model["texture"] else None
    if texture_path:
        rgba, has_alpha = decode_texture(texture_path)
        image = make_image(model["texture"], rgba)
    elif model["texture"]:
        print(f"WARNING: texture {model['texture']} not found")
    info["texture_path"] = texture_path

    obj, point_map = build_mesh(cat_base, model, image, has_alpha)
    info["point_map"] = point_map

    files = [a["file"] for a in info["cat"]["animations"]]
    actions = names or action_names(files, [cat_base, model_base])
    if len(actions) != len(files):
        raise ValueError(f"{len(actions)} names given for {len(files)} animation slots")
    info["actions"] = [sanitize(a) for a in actions]
    info["kps"] = []
    if animations:
        anims = []
        for slot, (file, name) in enumerate(zip(files, info["actions"])):
            kps, frames = read_ani(index[file + ".ani"])
            if frames.shape[1] != len(model["points"]):
                raise ValueError(f"{file}.ani has {frames.shape[1]} points, the model {len(model['points'])}")
            anims.append((name, kps, file_to_blender(frames[:, point_map])))
            info["kps"].append(kps)
        add_vertex_animations(obj, anims, fps)
    return obj, info


def export_glb(path, sampled=True):
    """Export the whole scene as .glb: every action, shape keys / skin, PNG textures.

    sampled=False keeps the action keyframes as they are (needed for the
    fractional-frame shape key actions); sampled=True bakes every frame
    (armature actions).
    """
    os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=path, export_format="GLB", check_existing=False,
        use_selection=False, export_yup=True, export_apply=False,
        export_texcoords=True, export_normals=True, export_tangents=False,
        export_materials="EXPORT", export_image_format="AUTO",
        export_cameras=False, export_lights=False, export_extras=False,
        export_animations=True, export_animation_mode="ACTIONS",
        export_force_sampling=sampled, export_optimize_animation_size=False,
        export_frame_range=False, export_anim_slide_to_zero=False,
        export_morph=True, export_morph_normal=False, export_morph_tangent=False,
        export_morph_animation=True, export_try_sparse_sk=False,
        export_skins=True, export_def_bones=True, export_leaf_bone=False,
        export_rest_position_armature=True, export_reset_pose_bones=True)


def script_args():
    """The arguments after '--' on the Blender command line."""
    return sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []


def main(argv):
    parser = argparse.ArgumentParser(
        prog="carnivores_to_blender.py",
        description="Import a Carnivores character into Blender and export it as .glb.")
    parser.add_argument("data_dir", help="the game's data folder (or a mod folder)")
    parser.add_argument("cat", help="character name (velo2), file name (velo2.cat) or path")
    parser.add_argument("out", help="the .glb to write")
    parser.add_argument("--cat", dest="write_cat", action="store_true",
                        help="also write <out>.cat with renamed model and animations")
    parser.add_argument("--names", help="comma separated action names, one per slot")
    parser.add_argument("--blend", help="also save the scene as this .blend")
    args = parser.parse_args(argv)

    out = os.path.abspath(args.out)
    reset_scene()
    names = [n.strip() for n in args.names.split(",")] if args.names else None
    obj, info = import_character(args.data_dir, args.cat, names=names)
    export_glb(out, sampled=False)
    print(f"wrote {out}: {len(obj.data.vertices)} vertices ({int(info['point_map'].max()) + 1} model points), "
          f"{len(obj.data.polygons)} faces, texture {info['texture_path']}")
    for slot, (name, kps) in enumerate(zip(info["actions"], info["kps"])):
        print(f"  slot {slot}: action {name} ({kps} kps)")

    base = os.path.splitext(os.path.basename(out))[0]
    if args.write_cat:
        cat = info["cat"]
        cat_out = os.path.splitext(out)[0] + ".cat"
        write_cat(cat_out, base, info["actions"], [a["sound_index"] for a in cat["animations"]],
                  cat["sounds"])
        print(f"wrote {cat_out}")
    if args.blend:
        bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(args.blend))


if __name__ == "__main__":
    main(script_args())
