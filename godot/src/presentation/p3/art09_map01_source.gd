extends RefCounted
## ART09 source-library import. All pixels are original, no new layout or gameplay.
## Actual source manifests give a ground anchor in 2x source pixel coordinates.
const ROOT := "res://art/art09_map01/"
const SOURCES := {
    "gate":{"file":"celestial_gate_r1.png","size":Vector2(474,428),"anchor":Vector2(236.999977,351.670418)},
    "medicine":{"file":"herbal_gallery_r0.png","size":Vector2(508,415),"anchor":Vector2(253.999977,301.450928)},
    "bamboo":{"file":"bamboo_court_r0.png","size":Vector2(370,321),"anchor":Vector2(171.999981,264.207413)},
    "pond":{"file":"moon_lotus_pond_r0.png","size":Vector2(406,204),"anchor":Vector2(203,110.000931)},
    "rock":{"file":"cloud_rockery_r0.png","size":Vector2(343,299),"anchor":Vector2(159.999981,232.538773)},
    "peach":{"file":"peach_blossom_grove_r0.png","size":Vector2(420,302),"anchor":Vector2(177.999977,270.624451)}
}
# The existing V4 perimeter accent sites, not additional scenic locations.
const ACCENTS := {
    Vector2i(64,60):"rock",Vector2i(65,76):"bamboo",
    Vector2i(65,94):"peach",Vector2i(64,108):"pond",
    Vector2i(132,61):"peach",Vector2i(131,72):"rock",
    Vector2i(132,101):"pond",Vector2i(130,112):"bamboo",
    Vector2i(77,50):"bamboo",Vector2i(92,51):"rock",
    Vector2i(108,50):"peach",Vector2i(121,51):"bamboo",
    Vector2i(74,118):"peach",Vector2i(88,117):"pond",
    Vector2i(103,118):"rock",Vector2i(119,117):"bamboo"
}
# CanvasItem retains draw commands, not the GDScript Texture2D reference.
# Keep the six immutable imported textures alive after _draw() returns.
# In #248 the two landmark draws went white while cached vegetation rendered.
static var _texture_cache: Dictionary = {}

static func texture_for(kind: String) -> Texture2D:
    if not SOURCES.has(kind):
        return null
    if _texture_cache.has(kind):
        return _texture_cache[kind] as Texture2D
    var spec: Dictionary = SOURCES[kind]
    var path := ROOT + str(spec["file"])
    if not ResourceLoader.exists(path,"Texture2D"):
        return null
    var tex := ResourceLoader.load(path) as Texture2D
    if tex == null or tex.get_size() != Vector2(spec["size"]):
        return null
    _texture_cache[kind] = tex
    return tex

static func anchor_for(kind: String) -> Vector2:
    return Vector2(SOURCES[kind]["anchor"])

static func fit_scale(kind: String, maximum: Vector2) -> float:
    var size := Vector2(SOURCES[kind]["size"])
    return minf(0.5,minf(maximum.x/size.x,maximum.y/size.y))
