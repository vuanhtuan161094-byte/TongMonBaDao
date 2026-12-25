extends Control
## Opt-in reference in the existing VFX Batch Lab, never a production skill.
## Local private assets only, no HTTP, no simulation/Save changes.
const P := Vector2(460,444)
const Q := Vector2(640,537)
const EXPECTED_BLOB := "0b76e3339bb8e8be9388bfe5c8da0b45543eee9a"
var elapsed: float = 0.0
var paused: bool = false
var map_tex: Texture2D
var caster_tex: Texture2D
var target_tex: Texture2D
var charge_tex: Texture2D
var smoke_tex: Texture2D
var impact_tex: Texture2D
var frames: Array[Texture2D] = []
var message: String = "Load private reference assets and exact SPR."
var picker: FileDialog

func _load_tex(path: String) -> Texture2D:
    if not FileAccess.file_exists(path):
        return null
    var im: Image = Image.new()
    if im.load(path) != OK:
        return null
    return ImageTexture.create_from_image(im)

func _ready() -> void:
    custom_minimum_size = Vector2(1280,720)
    var directory: String = OS.get_environment("TMB_BAT_QUAI_ASSETS")
    if directory.is_empty():
        directory = "user://bat_quai_reference"
    map_tex = _load_tex(directory.path_join("map.webp"))
    caster_tex = _load_tex(directory.path_join("caster.webp"))
    target_tex = _load_tex(directory.path_join("target.webp"))
    charge_tex = _load_tex(directory.path_join("fx11.webp"))
    smoke_tex = _load_tex(directory.path_join("fx15.webp"))
    impact_tex = _load_tex(directory.path_join("fx14.webp"))
    picker = FileDialog.new()
    picker.file_mode = FileDialog.FILE_MODE_OPEN_FILE
    picker.access = FileDialog.ACCESS_FILESYSTEM
    picker.filters = PackedStringArray(["*.spr ; Exact JX reference SPR"])
    picker.file_selected.connect(_load_spr)
    add_child(picker)
    var source: String = OS.get_environment("TMB_BAT_QUAI_SPR")
    if not source.is_empty():
        _load_spr(source)
    else:
        message = "O: load exact SPR | Space: replay | P: pause"
    if map_tex == null or caster_tex == null or target_tex == null:
        message = "Missing private map/actor assets: set TMB_BAT_QUAI_ASSETS."
    queue_redraw()

func _load_spr(path: String) -> void:
    frames.clear()
    if not FileAccess.file_exists(path):
        message = "SPR file unavailable."
        return
    var data: PackedByteArray = FileAccess.get_file_as_bytes(path)
    # Verify the exact Git blob, not just dimensions or a similar source filename.
    var prefix: PackedByteArray = ("blob " + str(data.size())).to_utf8_buffer()
    prefix.append(0)
    var hc: HashingContext = HashingContext.new()
    if hc.start(HashingContext.HASH_SHA1) != OK:
        message = "SHA-1 unavailable."
        return
    hc.update(prefix)
    hc.update(data)
    if hc.finish().hex_encode() != EXPECTED_BLOB:
        message = "Wrong SPR: exact pinned Git blob required."
        return
    if data.size() < 32 or data.slice(0,3).get_string_from_ascii() != "SPR":
        message = "Invalid SPR header."
        return
    if data.decode_u16(4) != 220 or data.decode_u16(6) != 300 or data.decode_u16(8) != 114 or data.decode_u16(10) != 214 or data.decode_u16(12) != 35 or data.decode_u16(14) != 256 or data.decode_u16(16) != 1 or data.decode_u16(18) != 30:
        message = "Unexpected SPR layout."
        return
    var table: int = 32 + 256 * 3
    var origin: int = table + 35 * 8
    var built: Array[Texture2D] = []
    for k in range(35):
        var cursor: int = origin + data.decode_u32(table+k*8)
        var end: int = cursor + data.decode_u32(table+k*8+4)
        if cursor+8 > end or end > data.size():
            message = "Invalid frame bounds."
            return
        var fw: int = data.decode_u16(cursor)
        var fh: int = data.decode_u16(cursor+2)
        var ox: int = data.decode_s16(cursor+4)
        var oy: int = data.decode_s16(cursor+6)
        cursor += 8
        if fw <= 0 or fh <= 0 or fw > 220 or fh > 300:
            message = "Unexpected frame size."
            return
        var rgba: PackedByteArray = PackedByteArray()
        rgba.resize(220*300*4)
        for y in range(fh):
            var x: int = 0
            while x < fw:
                if cursor+2 > end:
                    message = "Truncated RLE."
                    return
                var run: int = data[cursor]
                var alpha: int = data[cursor+1]
                cursor += 2
                if run <= 0 or x+run > fw:
                    message = "Invalid RLE run."
                    return
                if alpha == 0:
                    x += run
                    continue
                if cursor+run > end:
                    message = "Truncated palette run."
                    return
                for j in range(run):
                    var index: int = data[cursor+j]
                    var px: int = x+j+ox
                    var py: int = y+oy
                    if px >= 0 and px < 220 and py >= 0 and py < 300:
                        var dst: int = (py*220+px)*4
                        rgba[dst] = data[32+index*3]
                        rgba[dst+1] = data[33+index*3]
                        rgba[dst+2] = data[34+index*3]
                        rgba[dst+3] = alpha
                cursor += run
                x += run
        var image: Image = Image.create_from_data(220,300,false,Image.FORMAT_RGBA8,rgba)
        built.append(ImageTexture.create_from_image(image))
    frames = built
    elapsed = 0.0
    message = "Exact source blob verified / 35 frames / visual reference only"
    queue_redraw()

func _process(delta: float) -> void:
    if not paused:
        elapsed = fposmod(elapsed+delta,3.0)
        queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        match event.keycode:
            KEY_SPACE: elapsed = 0.0
            KEY_P: paused = not paused
            KEY_O: picker.popup_centered_ratio(0.7)
        queue_redraw()

func _atlas(tex: Texture2D, index: int, center: Vector2, size: Vector2, opacity: float) -> void:
    if tex == null or opacity <= 0.0:
        return
    var cs: Vector2 = tex.get_size()/4.0
    var idx: int = clampi(index,0,15)
    var source: Rect2 = Rect2(Vector2(idx%4, floori(float(idx)/4.0))*cs,cs)
    draw_texture_rect_region(tex,Rect2(center-size*0.5,size),source,Color(1,1,1,opacity))

func _actor(tex: Texture2D, center: Vector2, pose: int, atlas: bool) -> void:
    if tex == null:
        return
    var src: Rect2 = Rect2(0,0,192,192)
    if atlas:
        src.position = Vector2(pose%7,floori(float(pose)/7.0))*192.0
    draw_texture_rect_region(tex,Rect2(center-Vector2(96,164),Vector2(192,192)),src)

func _draw() -> void:
    draw_rect(Rect2(0,0,1280,720),Color("172128"))
    if map_tex != null:
        draw_texture_rect(map_tex,Rect2(0,0,1280,720),false)
    var charge: float = smoothstep(0.10,0.43,elapsed)*(1.0-smoothstep(0.67,0.82,elapsed))
    _atlas(charge_tex,int(charge*11),P+Vector2(0,-40),Vector2(108,105),charge*0.7)
    _atlas(smoke_tex,int(charge*11),P+Vector2(0,-54),Vector2(88,112),charge*0.45)
    var age: float = elapsed-0.80
    var idx: int = int(floor((age+0.03)/0.03))
    var original: Texture2D
    if age >= -0.03 and idx >= 0 and idx < frames.size():
        original = frames[idx]
        draw_texture_rect(original,Rect2(Q-Vector2(114,214)*0.96,Vector2(220,300)*0.96),false)
    var pose: int = clampi(int((elapsed-0.08)/1.62*48.0),0,48)
    var recoil: float = 16.0*smoothstep(0.0,0.07,age)*(1.0-smoothstep(0.13,0.4,age))
    _actor(caster_tex,P,pose,true)
    _actor(target_tex,Q+Vector2(recoil,-recoil*0.2),0,false)
    if original != null:
        # Foreground strip below pivot restores ground overlap; not live z-buffer.
        var region: Rect2 = Rect2(0,198,220,102)
        draw_texture_rect_region(original,Rect2(Q-Vector2(114,16)*0.96,region.size*0.96),region)
    draw_rect(Rect2(0,0,1280,73),Color("172128"))
    draw_string(ThemeDB.fallback_font,Vector2(25,30),"BAT QUAI / EXACT SOURCE REFERENCE LAB",HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color("e4c27e"))
    draw_string(ThemeDB.fallback_font,Vector2(25,56),message,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color.WHITE)
    var phase: String = "CHARGE" if elapsed < 0.65 else ("RELEASE" if elapsed < 0.8 else ("CONTACT" if elapsed < 1.14 else "AFTERMATH"))
    draw_rect(Rect2(0,660,1280,60),Color("172128"))
    draw_string(ThemeDB.fallback_font,Vector2(25,695),phase+" / "+str(snappedf(elapsed,0.01))+" s / LAB ONLY - no damage, no Save",HORIZONTAL_ALIGNMENT_LEFT,-1,19,Color("e4c27e"))
