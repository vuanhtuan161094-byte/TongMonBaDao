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
        var quick:=not fast.is_empty() and FileAccess.file_exists(fast.path_join(name))
        var src:=fast if quick else (links if n>=20 else pack)
        var page:=Base.load_page(src.path_join(name),5 if n>=20 else FRAMES[n])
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
    if not ACTION.has(action): return false
    if battle_id!=encounter:
        states.clear()
        encounter=battle_id
    var s:Dictionary=states.get(id,{})
    var k:=Base.direction(facing)
    var n:=int(ACTION[action])
    var old:=int(s.get("clip",-1))
    var since:=float(s.get("start",clock))
    var elapsed:=clock-since
    var cue:=float(visual.get("started",clock))
    var duration:=float(visual.get("until",clock))-cue
    var test:=canvas.has_meta(&"r18_sequence")
    if not test:
        if n==0: n=1
        if n==4:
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
            s.edge=EDGES.find(old*16+n) if changed else -1
            s.fade=clock
            s.span=5./30. if test else .105
            if changed: changes+=1
            if turned: turns+=1
        if changed: since=clock
    var count:=int(FRAMES[n])
    var t:=maxf(0.,clock-since)
    var i:=floori(t*30.+.001)
    if test: i=maxi(0,int(visual.get("pose",0)))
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
