extends SceneTree
func _initialize() -> void:
    var source:=FileAccess.get_file_as_string("res://source/jian.svg")
    var im:=Image.new()
    var rc:=im.load_svg_from_string(source,1.0)
    if rc!=OK or im.get_size()!=Vector2i(512,192):
        push_error("JIAN_SOURCE_RASTER_FAILED"); quit(2); return
    im.convert(Image.FORMAT_RGBA8)
    if im.save_png(ProjectSettings.globalize_path("res://source/jian.png"))!=OK:
        push_error("JIAN_SOURCE_WRITE_FAILED"); quit(3); return
    print("JIAN_ORIGINAL_RASTER 512x192 RGBA")
    quit(0)
