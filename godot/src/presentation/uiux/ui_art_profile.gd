extends Resource
## Presentation data only. Host owns commands, interaction and game state.
@export var style_id: String = ""
@export var modules: Dictionary = {}

func section(key: String) -> Dictionary:
    return modules.get(key,{})

func texture_path(key: String) -> String:
    var frames: Dictionary = section("frames").get("textures",{})
    var icons: Dictionary = section("iconography").get("textures",{})
    var items: Dictionary = section("item_presentation").get("textures",{})
    var ornaments: Dictionary = section("ornaments").get("textures",{})
    for mapping in [frames,icons,items,ornaments]:
        if mapping.has(key):
            return str(mapping[key])
    return ""

func tint(key: String, fallback: String = "ffffff") -> Color:
    var palette: Dictionary = section("materials").get("colors",{})
    return Color(str(palette.get(key,fallback)))

func font_path(role: String) -> String:
    var faces: Dictionary = section("typography").get("faces",{})
    return str(faces.get(role,""))
