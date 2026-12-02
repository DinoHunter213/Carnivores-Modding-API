#!/usr/bin/env python3
"""Print what a glTF binary (.glb) holds, without Blender.

Part of the glTF tools of the Carnivores Mod API (tools/gltf/). Plain
Python 3, no third-party modules. For each .glb given it prints:

* the meshes: per primitive the vertex and triangle counts, the attributes,
  the morph target count (and the target names Blender writes);
* whether a node is skinned, and the joint count of each skin;
* the animations: per channel the target (node and path) and the duration;
* the images: name, MIME type, byte size and pixel size (PNG / JPEG);
* the materials (double-sided, alpha mode).

Usage:
    python3 tools/gltf/inspect_glb.py FILE.glb [FILE.glb ...]
    python3 tools/gltf/inspect_glb.py --json FILE.glb     (the JSON chunk, pretty-printed)
"""

import json
import struct
import sys

GLB_MAGIC = 0x46546C67      # "glTF"
CHUNK_JSON = 0x4E4F534A
CHUNK_BIN = 0x004E4942
COMPONENT = {5120: ("b", 1), 5121: ("B", 1), 5122: ("h", 2), 5123: ("H", 2), 5125: ("I", 4), 5126: ("f", 4)}
TYPE_SIZE = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT2": 4, "MAT3": 9, "MAT4": 16}
MODES = {0: "points", 1: "lines", 2: "line loop", 3: "line strip", 4: "triangles", 5: "strip", 6: "fan"}


def read_glb(path):
    """Return (gltf JSON dict, BIN chunk bytes)."""
    with open(path, "rb") as f:
        data = f.read()
    magic, version, length = struct.unpack_from("<III", data, 0)
    if magic != GLB_MAGIC:
        raise ValueError(f"{path}: not a .glb file")
    if version != 2:
        raise ValueError(f"{path}: glTF version {version}")
    gltf, binary, offset = None, b"", 12
    while offset < min(length, len(data)):
        chunk_length, chunk_type = struct.unpack_from("<II", data, offset)
        chunk = data[offset + 8: offset + 8 + chunk_length]
        if chunk_type == CHUNK_JSON:
            gltf = json.loads(chunk.decode("utf-8"))
        elif chunk_type == CHUNK_BIN:
            binary = chunk
        offset += 8 + chunk_length
    if gltf is None:
        raise ValueError(f"{path}: no JSON chunk")
    return gltf, binary


def read_accessor(gltf, binary, index):
    """The accessor's values as a list of tuples (sparse accessors resolved)."""
    acc = gltf["accessors"][index]
    fmt, size = COMPONENT[acc["componentType"]]
    n = TYPE_SIZE[acc["type"]]
    count = acc["count"]
    values = [(0,) * n] * count
    if "bufferView" in acc:
        view = gltf["bufferViews"][acc["bufferView"]]
        stride = view.get("byteStride", size * n)
        base = view.get("byteOffset", 0) + acc.get("byteOffset", 0)
        values = [struct.unpack_from("<" + fmt * n, binary, base + i * stride) for i in range(count)]
    sparse = acc.get("sparse")
    if sparse:
        ifmt, isize = COMPONENT[sparse["indices"]["componentType"]]
        iview = gltf["bufferViews"][sparse["indices"]["bufferView"]]
        ibase = iview.get("byteOffset", 0) + sparse["indices"].get("byteOffset", 0)
        vview = gltf["bufferViews"][sparse["values"]["bufferView"]]
        vbase = vview.get("byteOffset", 0) + sparse["values"].get("byteOffset", 0)
        for k in range(sparse["count"]):
            i, = struct.unpack_from("<" + ifmt, binary, ibase + k * isize)
            values[i] = struct.unpack_from("<" + fmt * n, binary, vbase + k * size * n)
    return values


def image_size(blob, mime):
    """(width, height) of a PNG or JPEG blob, or None."""
    if mime == "image/png" and blob[:8] == b"\x89PNG\r\n\x1a\n":
        return struct.unpack_from(">II", blob, 16)
    if mime == "image/jpeg" and blob[:2] == b"\xff\xd8":
        i = 2
        while i + 9 < len(blob):
            marker, seg = blob[i + 1], struct.unpack_from(">H", blob, i + 2)[0]
            if marker in (0xC0, 0xC1, 0xC2):
                h, w = struct.unpack_from(">HH", blob, i + 5)
                return w, h
            i += 2 + seg
    return None


def describe(path):
    gltf, binary = read_glb(path)
    out = []
    p = out.append
    asset = gltf.get("asset", {})
    p(f"== {path}")
    p(f"glTF {asset.get('version')} by {asset.get('generator', '?')}; binary chunk {len(binary)} bytes")
    nodes = gltf.get("nodes", [])
    meshes = gltf.get("meshes", [])
    skins = gltf.get("skins", [])

    p(f"meshes: {len(meshes)}")
    for mi, mesh in enumerate(meshes):
        users = [n.get("name", str(i)) for i, n in enumerate(nodes) if n.get("mesh") == mi]
        p(f"  mesh {mi} '{mesh.get('name', '')}' (node {', '.join(users) or '-'})")
        verts = tris = 0
        targets = 0
        for pi, prim in enumerate(mesh["primitives"]):
            attrs = prim["attributes"]
            nv = gltf["accessors"][attrs["POSITION"]]["count"]
            mode = prim.get("mode", 4)
            ni = gltf["accessors"][prim["indices"]]["count"] if "indices" in prim else nv
            nt = ni // 3 if mode == 4 else 0
            verts += nv
            tris += nt
            targets = max(targets, len(prim.get("targets", [])))
            mat = prim.get("material")
            mat_name = gltf["materials"][mat].get("name", mat) if mat is not None else "-"
            p(f"    primitive {pi}: {nv} vertices, {nt} triangles ({MODES.get(mode, mode)}), "
              f"material '{mat_name}', attributes {', '.join(sorted(attrs))}")
            if prim.get("targets"):
                target_attrs = sorted({k for t in prim["targets"] for k in t})
                sparse = sum(1 for t in prim["targets"] for a in t.values()
                             if "sparse" in gltf["accessors"][a])
                p(f"      {len(prim['targets'])} morph targets ({', '.join(target_attrs)}"
                  f"{', %d sparse accessors' % sparse if sparse else ''})")
        p(f"    total: {verts} vertices, {tris} triangles, {targets} morph targets")
        names = mesh.get("extras", {}).get("targetNames")
        if names:
            shown = ", ".join(names[:4]) + (f", ... {names[-1]}" if len(names) > 4 else "")
            p(f"    target names: {shown}")

    skinned = [n for n in nodes if "skin" in n]
    p(f"skinned: {'yes' if skinned else 'no'}")
    for si, skin in enumerate(skins):
        joint_names = [nodes[j].get("name", str(j)) for j in skin["joints"]]
        users = [n.get("name", "?") for n in nodes if n.get("skin") == si]
        p(f"  skin {si} (mesh node {', '.join(users)}): {len(skin['joints'])} joints, "
          f"inverse bind matrices {'yes' if 'inverseBindMatrices' in skin else 'no'}")
        p(f"    joints: {', '.join(joint_names)}")

    anims = gltf.get("animations", [])
    p(f"animations: {len(anims)}")
    for ai, anim in enumerate(anims):
        start, end = None, None
        targets = []
        for ch in anim["channels"]:
            sampler = anim["samplers"][ch["sampler"]]
            acc = gltf["accessors"][sampler["input"]]
            lo, hi = acc.get("min", [None])[0], acc.get("max", [None])[0]
            if lo is None:
                times = [t[0] for t in read_accessor(gltf, binary, sampler["input"])]
                lo, hi = min(times), max(times)
            start = lo if start is None else min(start, lo)
            end = hi if end is None else max(end, hi)
            node = ch["target"].get("node")
            node_name = nodes[node].get("name", str(node)) if node is not None else "-"
            targets.append((node_name, ch["target"]["path"], acc["count"], sampler.get("interpolation", "LINEAR")))
        p(f"  {ai}: '{anim.get('name', '')}' {len(anim['channels'])} channels, "
          f"{start:.4f} .. {end:.4f} s (duration {end - start:.4f} s)")
        by_path = {}
        for node_name, path_, count, interp in targets:
            by_path.setdefault((path_, count, interp), []).append(node_name)
        for (path_, count, interp), names in sorted(by_path.items()):
            shown = ", ".join(names[:8]) + (f" (+{len(names) - 8})" if len(names) > 8 else "")
            p(f"      {path_:<11} {count:4d} keys {interp:<6} -> {shown}")

    images = gltf.get("images", [])
    p(f"images: {len(images)}")
    for ii, image in enumerate(images):
        mime = image.get("mimeType", "?")
        if "bufferView" in image:
            view = gltf["bufferViews"][image["bufferView"]]
            blob = binary[view.get("byteOffset", 0): view.get("byteOffset", 0) + view["byteLength"]]
            size = image_size(blob, mime)
            dims = f", {size[0]} x {size[1]} px" if size else ""
            p(f"  {ii}: '{image.get('name', '')}' {mime}, {len(blob)} bytes embedded{dims}")
        else:
            p(f"  {ii}: '{image.get('name', '')}' external uri {image.get('uri', '')[:60]}")

    mats = gltf.get("materials", [])
    p(f"materials: {len(mats)}")
    for mat in mats:
        pbr = mat.get("pbrMetallicRoughness", {})
        tex = pbr.get("baseColorTexture", {}).get("index")
        src = gltf["textures"][tex].get("source") if tex is not None else None
        p(f"  '{mat.get('name', '')}': base colour image {src if src is not None else '-'}, "
          f"double-sided {mat.get('doubleSided', False)}, alpha {mat.get('alphaMode', 'OPAQUE')}"
          + (f" cutoff {mat.get('alphaCutoff', 0.5)}" if mat.get("alphaMode") == "MASK" else ""))
    return "\n".join(out)


def main(argv):
    if not argv or argv[0] in ("-h", "--help"):
        print(__doc__)
        return 0 if argv else 1
    if argv[0] == "--json":
        for path in argv[1:]:
            print(json.dumps(read_glb(path)[0], indent=2))
        return 0
    status = 0
    for path in argv:
        try:
            print(describe(path))
        except (OSError, ValueError, KeyError) as error:
            print(f"== {path}\nERROR: {error}")
            status = 1
    return status


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
