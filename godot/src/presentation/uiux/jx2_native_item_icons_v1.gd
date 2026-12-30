extends RefCounted
## Exact staged source identities, private visual-equivalent pilot only.
## No inventory/stat writes. Disabled in the canonical project by default.
const ENABLE := "runtime/jx2_native_item_icons"
const ROOT := "res://private_jx2_icons/"
const ALLOWED := ["huyen_thiet", "spirit_stone"]
const MAX_BYTES := 4194304
static var _page: Texture2D
static var _page_sha := ""

static func _hex_digest(value: String) -> bool:
    if value.length() != 64:
        return false
    for i in range(value.length()):
        if not "0123456789abcdef".contains(value.substr(i, 1)):
            return false
    return true

static func _integers(raw: Variant, count: int) -> bool:
    if not raw is Array or raw.size() != count:
        return false
    for value in raw:
        if not (value is int or value is float):
            return false
        if not is_finite(float(value)) or float(value) != floorf(float(value)) or float(value) < 0 or float(value) > 4096:
            return false
    return true

static func texture_for(resource_id: StringName) -> Texture2D:
    if not bool(ProjectSettings.get_setting(ENABLE, false)):
        _page = null
        _page_sha = ""
        return null
    if not ALLOWED.has(str(resource_id)):
        return null
    var manifest := FileAccess.open(ROOT + "catalog.json", FileAccess.READ)
    if manifest == null or manifest.get_length() > 65536:
        return null
    var raw: Variant = JSON.parse_string(manifest.get_as_text())
    if not raw is Dictionary or raw.get("schema") != "jx2-private-item-icons-v1" or not raw.get("entries") is Dictionary:
        return null
    var row: Variant = raw["entries"].get(str(resource_id))
    if not row is Dictionary or row.get("selection") != "PRIVATE_VISUAL_EQUIVALENT_CANDIDATE":
        return null
    var sha := str(row.get("page_sha256", ""))
    if not _hex_digest(sha) or not _hex_digest(str(row.get("source_sha256", ""))) or str(row.get("source_path", "")).is_empty():
        return null
    if row.get("file") != "pages/" + sha + ".bin":
        return null
    var size: Variant = row.get("size")
    var rect: Variant = row.get("region")
    if not _integers(size, 2) or not _integers(rect, 4):
        return null
    if size[0] <= 0 or size[1] <= 0 or rect[2] <= 0 or rect[3] <= 0:
        return null
    if rect[0]+rect[2] > size[0] or rect[1]+rect[3] > size[1]:
        return null
    if _page == null or _page_sha != sha:
        _page = null
        _page_sha = ""
        var file := FileAccess.open(ROOT + str(row["file"]), FileAccess.READ)
        if file == null or file.get_length() <= 0 or file.get_length() > MAX_BYTES or file.get_length() != int(row.get("encoded_bytes", -1)):
            return null
        var data := file.get_buffer(file.get_length())
        var hashing := HashingContext.new()
        if hashing.start(HashingContext.HASH_SHA256) != OK or hashing.update(data) != OK:
            return null
        if hashing.finish().hex_encode() != sha:
            return null
        var image := Image.new()
        if image.load_webp_from_buffer(data) != OK or image.get_width() != int(size[0]) or image.get_height() != int(size[1]):
            return null
        _page = ImageTexture.create_from_image(image)
        _page_sha = sha
    if _page.get_width() != int(size[0]) or _page.get_height() != int(size[1]):
        return null
    var result := AtlasTexture.new()
    result.atlas = _page
    result.region = Rect2(float(rect[0]), float(rect[1]), float(rect[2]), float(rect[3]))
    result.filter_clip = true
    return result
