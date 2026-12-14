extends RefCounted
## KK03: one presentation clock for the existing eight authored mining cels.
## Job identity provides phase offset, not a production event or extra reward.
const QUALITY = preload("res://src/presentation/uiux/sect_quality_visual_v1.gd")
const TIMINGS := [160,155,170,120,100,150,175,230]
const CELL := 256.0
const PIVOT := Vector2(128,236)
# CI451: original cels have a baked purple ore prop. Remap purple pixels
# within the ground-ore and rightmost debris footprint. Preserve alpha,
# registered feet, timing and the original asset. Cache once per ore.
const ORE_PALETTE := {
    "thanh_thiet": Vector2(0.59,0.34),
    "ore_r01_c2": Vector2(0.075,0.88),
    "ore_r02_c2": Vector2(0.12,0.33),
    "than_mach_tinh": Vector2(0.42,0.80)
}
static var _ore_textures: Dictionary={}

static func ore_work_texture(base: Texture2D,ore: String) -> Texture2D:
    if base==null or not ORE_PALETTE.has(ore):
        return base
    if _ore_textures.has(ore):
        return _ore_textures[ore] as Texture2D
    var img:=base.get_image()
    if img==null or img.get_size()!=Vector2i(1024,512):
        return base
    if img.is_compressed() and img.decompress()!=OK:
        return base
    img.convert(Image.FORMAT_RGBA8)
    var target: Vector2=ORE_PALETTE[ore]
    var changed:=0
    for i in range(8):
        var origin:=Vector2i((i%4)*256,floori(float(i)/4.0)*256)
        for y in range(137,256):
            for x in range(165,256):
                var in_ore:=y>=180 and x>=165
                if i in [5,6] and y>=137 and x>=194:
                    in_ore=true
                if not in_ore:
                    continue
                var px:=origin+Vector2i(x,y)
                var c:=img.get_pixelv(px)
                if c.a<=0.01 or c.s<=0.13 or c.h<0.66 or c.h>0.93:
                    continue
                var mapped:=Color.from_hsv(target.x,clampf(c.s*target.y,0.0,1.0),c.v,c.a)
                img.set_pixelv(px,mapped)
                changed+=1
    if changed==0:
        return base
    var tex:=ImageTexture.create_from_image(img)
    _ore_textures[ore]=tex
    return tex

static func frame_for_job(job_id: String, now_ms: int) -> int:
    if not QUALITY.effects_enabled or QUALITY.reduced_motion:
        return 0
    var total:=0
    for duration in TIMINGS:
        total+=int(duration)
    var cursor:=posmod(now_ms+posmod(hash(job_id),total),total)
    for i in range(TIMINGS.size()):
        if cursor<int(TIMINGS[i]):
            return i
        cursor-=int(TIMINGS[i])
    return 0

static func source_rect(frame: int) -> Rect2:
    return Rect2(Vector2(posmod(frame,4),floori(float(frame)/4.0))*CELL,Vector2.ONE*CELL)

static func amount_text(job: Dictionary) -> String:
    if int(job.get("v3_output_units",0))>0:
        var scale:=maxi(1,WarehouseSystem.v3_unit_scale(StringName(job.get("resource_id",""))))
        var units:=float(job["v3_output_units"])/float(scale)
        return str(int(units)) if is_equal_approx(units,floorf(units)) else "%.2f"%units
    return str(maxi(0,int(job.get("output_quantity",0))))
