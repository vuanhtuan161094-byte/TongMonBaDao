extends Node2D
# Isolated 2.5D presentation consumer. No world/save/navigation dependency.
var config: Dictionary
var actors: Array[Sprite2D] = []
var depth_tex: ImageTexture
var beauty_tex: ImageTexture
var actor_tex: ImageTexture
func read_texture(path: String) -> ImageTexture:
	var im := Image.load_from_file(path)
	assert(im != null and not im.is_empty())
	return ImageTexture.create_from_image(im)
func load_pack(folder: String) -> void:
	config = JSON.parse_string(FileAccess.get_file_as_string(folder + "/registry.json"))
	assert(config["art_only"] and not config["physical_activation"])
	beauty_tex = read_texture(folder + "/" + str(config["beauty"]["file"]))
	depth_tex = read_texture(folder + "/" + str(config["depth"]["file"]))
	actor_tex = read_texture(folder + "/actor.png")
	assert(beauty_tex.get_size() == Vector2(1280,720) and depth_tex.get_size() == Vector2(1280,720))
	var bg := Sprite2D.new()
	bg.texture = beauty_tex
	bg.centered = false
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(bg)
func add_probes() -> void:
	var shader: Shader = load("res://golden_occlusion.gdshader")
	for probe: Dictionary in config["probes"]:
		var a := Sprite2D.new()
		a.texture = actor_tex
		a.centered = false
		a.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		a.position = Vector2(float(probe["x"]) - floorf(actor_tex.get_width() * 0.5), float(probe["y"]) - actor_tex.get_height())
		a.z_index = 1
		var m := ShaderMaterial.new()
		m.shader = shader
		m.set_shader_parameter("map_depth", depth_tex)
		m.set_shader_parameter("depth_near", float(config["depth_near"]))
		m.set_shader_parameter("depth_far", float(config["depth_far"]))
		m.set_shader_parameter("foot_depth", float(probe["depth"]))
		m.set_shader_parameter("foot_y", float(probe["y"]))
		m.set_shader_parameter("depth_slope", float(config["actor_depth_slope"]))
		a.material = m
		add_child(a)
		actors.append(a)
func set_occlusion(enabled: bool) -> void:
	for a in actors:
		(a.material as ShaderMaterial).set_shader_parameter("occlusion_enabled", enabled)
