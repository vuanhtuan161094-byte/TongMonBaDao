extends RefCounted
const Base=preload("res://src/presentation/p3/r17_motion.gd")
const ACTION=Base.ACTION
const FRAMES=Base.FRAMES
const CUTS=[4,5,6,7,8]
const LIMIT=100663296
var streams:={}
var textures:={}
var used:=0
var states:={}
var seen:={}
var changes:=0
var turns:=0
var decoded:=0
var misses:=0
const EDGES=[14, 237, 220, 194, 35, 49, 31, 244, 69, 86, 103, 120, 137, 154, 171, 19, 20, 21, 22, 23, 24, 52, 53, 54, 55, 56, 63, 65, 81, 97, 113, 129, 145, 161, 241]
var joined:=0
var links:=""
var fast:=""
var pack:=""
var encounter:=""
# Optional private Blender pages use the existing R17 binary format and R18 LRU.
# A missing manifest preserves all legacy timings, transition pages and combo cuts.
const ARMED_MAP := {"idle":0,"ready":1,"walk":2,"run":3,"attack":4,"slash":5,
    "counter":4,"spin":5,"slam":4,"thrust":6,"dodge":9,"hit":10,"die":11,
    "meditate":12,"sword_flight":13,"ride":14,"direct":15,"cast":16}
var armed_counts:Array=[]
var armed_ticks:Array=[]
var inspected:=false
var invalid_pack:=false
func is_armed()->bool:
    if inspected: return not armed_counts.is_empty()
    inspected=true
    var path:=pack.path_join("r18_armed.json")
    if pack.is_empty() or not FileAccess.file_exists(path): return false
    invalid_pack=true
    var meta=JSON.parse_string(FileAccess.get_file_as_string(path))
    if not meta is Dictionary or meta.get("schema")!="r18-armed-1" or meta.get("density")!=176: return false
    var counts=meta.get("counts")
    var ticks=meta.get("ticks")
    if not counts is Array or not ticks is Array or counts.size()!=17 or ticks.size()!=17: return false
    for n in ARMED_MAP.values():
        if not (counts[n] is float or counts[n] is int) or not (ticks[n] is float or ticks[n] is int): return false
        if counts[n]<2 or counts[n]>255 or ticks[n]<2 or ticks[n]>3600: return false
        if int(counts[n])!=counts[n] or int(ticks[n])!=ticks[n]: return false
    armed_counts=counts
    armed_ticks=ticks
    invalid_pack=false
    return true

func frame_data(n:int,k:int,i:int)->Dictionary:
    var key:=(n*8+k)*256+i
    if textures.has(key):
        var hit:Dictionary=textures[key]
        textures.erase(key)
        textures[key]=hit
        return hit
    var page_id:=n*8+k
    if not streams.has(page_id):
        var name:="%02d_%d.bin"%[n,k]
        var quick:=armed_counts.is_empty() and not fast.is_empty() and FileAccess.file_exists(fast.path_join(name))
        var src:=fast if quick else (links if n>=20 else pack)
        var page:=Base.load_page(src.path_join(name),int(armed_counts[n]) if not armed_counts.is_empty() else (5 if n>=20 else FRAMES[n]))
        if not page.is_empty(): page.quick=quick
        if page.is_empty(): return {}
        streams[page_id]=page
    var page:Dictionary=streams[page_id]
    var e:Array=page.offsets[i]
    var file:FileAccess=page.file
    file.seek(e[1])
    var im:=Image.new()
    var full:Vector2
    if page.quick:
        full=Vector2(file.get_16(),file.get_16())
        var w:=file.get_16()
        var h:=file.get_16()
        if e[2]!=8+w*h*4: return {}
        im=Image.create_from_data(w,h,false,Image.FORMAT_RGBA8,file.get_buffer(e[2]-8))
    else:
        if im.load_webp_from_buffer(file.get_buffer(e[2]))!=OK: return {}
        im.fix_alpha_edges()
        full=im.get_size()

    var cost:=im.get_width()*im.get_height()*4
    while used+cost>LIMIT and not textures.is_empty():
        var oldest:int=textures.keys()[0]
        used-=int(textures[oldest].cost)
        textures.erase(oldest)
    var entry:={"tex":ImageTexture.create_from_image(im),"offset":e[0],"cost":cost,"full":full}
    textures[key]=entry
    used+=cost
    decoded+=1
    return entry
func blit(canvas:CanvasItem,frame:Dictionary,foot:Vector2,scale:float,alpha:float):
    var tex:Texture2D=frame.tex
    var px:=scale*Base.PX_PER_M/176.
    canvas.draw_texture_rect(tex,Rect2(foot+Vector2(frame.offset)*px,Vector2(frame.full)*px),false,Color(1,1,1,alpha))
func paint(canvas:CanvasItem,id:String,action:String,foot:Vector2,facing:Vector2,age:float,scale:float,visual:Dictionary,clock:float,battle_id:String)->bool:
    var armed:=is_armed()
    var mapping:=ARMED_MAP if armed else ACTION
    if invalid_pack or not mapping.has(action): return false
    if battle_id!=encounter:
        states.clear()
        encounter=battle_id
    var s:Dictionary=states.get(id,{})
    var k:=Base.direction(facing)
    var n:=int(mapping[action])
    var old:=int(s.get("clip",-1))
    var since:=float(s.get("start",clock))
    var elapsed:=clock-since
    var cue:=float(visual.get("started",clock))
    var duration:=float(visual.get("until",clock))-cue
    var test:=canvas.has_meta(&"r18_sequence")
    if not test:
        if n==0: n=1
        if n==4 and not armed:
            if old not in CUTS or (cue>float(s.get("cue",cue))+.15 and elapsed>.48):
                s.combo=(int(s.get("combo",abs(id.hash())%5))+1)%5
            n=CUTS[int(s.combo)]
        if s.has("dir") and facing.length_squared()>.0001:
            var previous:=float(s.dir)*PI/4.
            if absf(angle_difference(previous,atan2(facing.x,facing.y)))<.51: k=s.dir
    var changed:=n!=old
    var turned:=k!=int(s.get("dir",k))
    if changed or turned:
        if s.has("frame"):
            s.edge=EDGES.find(old*16+n) if changed and not armed else -1
            s.fade=clock
            s.span=5./30. if test else .105
            if changed: changes+=1
            if turned: turns+=1
        if changed: since=clock
    var count:=int(armed_counts[n] if armed else FRAMES[n])
    var t:=maxf(0.,clock-since)
    var i:=floori(t*30.+.001)
    if test: i=maxi(0,int(visual.get("pose",0)))
    elif armed:
        var phase:=t*60./float(armed_ticks[n])
        if n in [0,1,2,3,12,13,14]:
            phase=fposmod(phase,1.)
        elif duration>0 and is_finite(duration) and n in [4,5,6,9,10,15,16]:
            var wind:=clampf(float(visual.get("windup",duration*.55)),0.,duration)
            var at:=.56 if n!=16 else .68
            if n in [4,5,6,16]:
                phase=at*age/maxf(.001,wind) if age<wind else at+(1.-at)*(age-wind)/maxf(.001,duration-wind)
            else:
                phase=age/duration
        i=roundi(clampf(phase,0.,1.)*(count-1))
    elif n<4: i%=count
    elif n in CUTS and duration>0 and is_finite(duration):
        var wind:=maxf(.01,float(visual.get("windup",duration*.5)))
        var u:=.52*age/wind if age<wind else .52+.48*(age-wind)/maxf(.01,duration-wind)
        i=maxi(int(s.get("index",0)) if not changed and cue<=float(s.get("cue",cue))+.15 else 0,roundi((count-1)*clampf(u,0.,1.)))
    elif n in [9,10,15] and duration>0 and is_finite(duration): i=floori(age*count/duration)
    i=clampi(i,0,count-1)
    var phase_index:=int(s.get("edge",-1))
    var mix_age:=clock-float(s.get("fade",clock))
    var link_frame:=int(visual.get("pose",0))+5 if test else floori(mix_age*5./float(s.get("span",.105)))
    var link:=phase_index>=0 and link_frame>=0 and link_frame<5 and (not test or int(visual.pose)<0)
    var fr:=frame_data(20+phase_index,k,link_frame) if link else frame_data(n,k,i)
    if fr.is_empty():
        misses+=1
        return false
    if link: joined+=1
    blit(canvas,fr,foot,scale,1.)
    var height:=1.85
    var phase:=minf(i,count-1-i)
    if n==13: height+=.68*smoothstep(0.,20.,phase)
    if n==14: height+=1.12*smoothstep(0.,24.,phase)
    if n==12: height-=.60*smoothstep(0.,36.,phase)
    if armed:
        height=float({11:1.66-1.24*smoothstep(0.25,.82,float(i)/(count-1)),12:.98,13:1.98,14:2.10}.get(n,1.68))
    s.bar=lerpf(float(s.get("bar",height)),height,.38)
    s.frame=fr
    s.link=link
    s.start=since
    s.cue=cue
    s.clip=n
    s.dir=k
    s.index=i
    s.offset=s.bar*Base.PX_PER_M*scale
    states[id]=s
    seen[n*8+k]=true
    return true
