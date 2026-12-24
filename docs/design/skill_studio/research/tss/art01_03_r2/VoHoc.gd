extends TextureRect
# One shared CPU surface for the live control and deterministic captures.
var canvas=Image.create(1280,720,false,Image.FORMAT_RGBA8)
var ts=TextServerManager.get_primary_interface()
var font=ThemeDB.fallback_font
var rid=font.get_rids()[0]
var glyphs={}
var db=JSON.parse_string(FileAccess.get_file_as_string("res://cards.json"))
var names=db.keys()
var imgs={}
const REVISED={"0_21": 0, "0_22": 1, "0_26": 2, "1_9": 3, "1_12": 4, "1_19": 5, "2_0": 6, "2_8": 7, "2_22": 8, "3_5": 9, "3_16": 10, "3_22": 11, "4_6": 12, "4_17": 13, "4_23": 14, "5_14": 15, "5_17": 16, "6_4": 17, "6_7": 18, "7_0": 19, "7_11": 20, "7_13": 21, "8_3": 22, "8_11": 23, "8_15": 24, "9_2": 25, "9_8": 26, "9_11": 27, "9_23": 28, "10_6": 29, "10_11": 30, "10_18": 31, "11_6": 32, "11_9": 33, "11_11": 34}
var hit=[]
var bars=[]
var school=0
var pick=1
var rank=10
var page=0
var clock=0.0
var focused=0.0
var fight=false
var elapsed=0.0
var cds={}
var pulse=-1
var last=0.0
var auto=false
var colors=["72e1d2","9cbaff","ffcc76"]
var ages=["Nhân","Tiên","Thần"]
const INK="0a151e"
const GOLD="edd39c"
const DIM="91aeba"
const WHITE="edf6f3"

func _ready():
 for n in names: bars.append([])
 render()
 texture=ImageTexture.create_from_image(canvas)

func box(x,y,w,h,c):
 if w>0 and h>0: canvas.fill_rect(Rect2i(x,y,w,h),Color(c))
func frame(x,y,w,h,c,fill):
 box(x,y,w,h,c)
 box(x+1,y+1,w-2,h-2,fill)
func line(x,y,u,v,c):
 var steps=max(abs(u-x),abs(v-y),1)
 for i in range(steps+1):
  var p=float(i)/steps
  box(roundi(x+(u-x)*p),roundi(y+(v-y)*p),2,2,c)
func glyph(ch,size,col):
 var key=ch+str(size)+col
 if not glyphs.has(key):
  var id=ts.font_get_glyph_index(rid,size,ch.unicode_at(0),0)
  var dim=Vector2i(size,0)
  ts.font_render_glyph(rid,dim,id)
  var region=Rect2i(ts.font_get_glyph_uv_rect(rid,dim,id))
  var adv=roundi(ts.font_get_glyph_advance(rid,size,id).x)
  var pos=Vector2i(ts.font_get_glyph_offset(rid,dim,id))
  var g=null
  if region.has_area():
   var tex=ts.font_get_texture_image(rid,dim,ts.font_get_glyph_texture_idx(rid,dim,id))
   g=tex.get_region(region)
   g.convert(Image.FORMAT_RGBA8)
   var tint=Color(col)
   for y in g.get_height():
    for x in g.get_width():
     tint.a=g.get_pixel(x,y).a
     g.set_pixel(x,y,tint)
  glyphs[key]=[g,pos,adv]
 return glyphs[key]
func txt(x,y,s,size=16,col=WHITE,center=false):
 var parts=[]
 var w=0
 for ch in str(s):
  var g=glyph(ch,size,col)
  parts.append(g)
  w+=g[2]
 if center:x-=int(w/2)
 for g in parts:
  if g[0]:canvas.blend_rect(g[0],Rect2i(Vector2i.ZERO,g[0].get_size()),Vector2i(x,y+size)+g[1])
  x+=g[2]
func wrap_lines(s,w,size):
 var lines=[]
 var row=""
 for word in s.split(" "):
  var test=(row+" "+word).strip_edges()
  var width=0
  for ch in test:width+=glyph(ch,size,WHITE)[2]
  if width>w and row!="":
   lines.append(row)
   row=word
  else:row=test
 if row!="":lines.append(row)
 return lines
func area(x,y,w,h,action):
 hit.append([Rect2(x,y,w,h),action])
func button(x,y,w,h,s,action,on=false):
 frame(x,y,w,h,"bb9863" if on else "35505c","3b3429" if on else "122734")
 txt(x+w/2,y+h/2-11,s,15,GOLD if on else WHITE,true)
 area(x,y,w,h,action)
func art(k,i,sz,locked=false):
 var tier_icon=i==1 and not locked
 var key=[k,i,sz,locked,int((rank-1)/10) if tier_icon else 0]
 if not imgs.has(key):
  var atlas="tier" if tier_icon else "%02d"%k
  if tier_icon:i=k*3+int((rank-1)/10)
  var code=str(k)+"_"+str(i)
  if not tier_icon and REVISED.has(code):
   atlas="revised"
   i=REVISED[code]
  if not imgs.has(atlas):
   var im=Image.new()
   im.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://"+atlas+".webp"))
   im.convert(Image.FORMAT_RGBA8)
   imgs[atlas]=im
  var im=imgs[atlas]
  var side=im.get_width()/6
  var a=im.get_region(Rect2i((i%6)*side+2,(i/6)*side+2,side-4,side-4))
  a.resize(sz,sz,Image.INTERPOLATE_LANCZOS)
  if locked:a.adjust_bcs(0.46,1,0.22)
  imgs[key]=a
 return imgs[key]
func tile(k,i,x,y,sz,locked=false):
 canvas.blit_rect(art(k,i,sz,locked),Rect2i(0,0,sz,sz),Vector2i(x,y))
func stage(c):
 return -1 if rank<c.r else int((rank-c.r)/10)
func emblem(i,x,y,sz,selected=false):
 var c=db[names[school]][i]
 var tier=stage(c)
 var col=colors[int((rank-1)/10)] if tier>=0 else "40505d"
 var rim=GOLD if selected else col
 frame(x-2,y-2,sz+4,sz+4,rim,INK)
 tile(school,i,x,y,sz,tier<0)
 if tier>0:
  for dx in [0,1]:
   for dy in [0,1]:
    var a=x+dx*sz
    var b=y+dy*sz
    line(a-4+8*dx,b+10-20*dy,a+10-20*dx,b-4+8*dy,col)
 if tier==2:
  for m in [-1,1]:
   line(x+sz/2,y-8,x+sz/2+m*18,y+4,GOLD)
   line(x+sz/2,y+sz+7,x+sz/2+m*18,y+sz-4,GOLD)
 if selected:
  var l=5+int(2*sin(clock*5))
  for m in [0,1]:
   box(x-l+m*(sz+2*l),y-3,2,sz+6,GOLD)
   box(x-3,y-l+m*(sz+2*l),sz+6,2,GOLD)
func cards():
 return db[names[school]]
func choose(k):
 school=k
 select(1)
 cds.clear()
 pulse=-1
func select(i):
 pick=i
 focused=clock
 page=0
func change(r):
 rank=clampi(r,1,30)
 page=0
func equip():
 var b=bars[school]
 if pick in b:b.erase(pick)
 elif cards()[pick].id.begins_with("F") and stage(cards()[pick])>=0 and b.size()<6:b.append(pick)
func open_hud():
 fight=not fight
 elapsed=0
 auto=false
 cds.clear()
 pulse=-1
func cast(i):
 if i not in bars[school] or stage(cards()[i])<0 or cds.get(i,0)>elapsed:return
 pulse=i
 last=elapsed
 cds[i]=elapsed+4.0
func click_at(p):
 for target in hit:
  if target[0].has_point(p):
   target[1].call()
   return
func _gui_input(e):
 if e is InputEventMouseButton and e.pressed:
  if e.button_index==MOUSE_BUTTON_LEFT:click_at(e.position)
  elif e.button_index==MOUSE_BUTTON_WHEEL_UP:change(rank+1)
  elif e.button_index==MOUSE_BUTTON_WHEEL_DOWN:change(rank-1)
func _input(e):
 if e is InputEventKey and e.pressed:
  if e.keycode==KEY_ESCAPE and fight:open_hud()
  if e.keycode>=KEY_1 and e.keycode<=KEY_6:
   var idx=e.keycode-KEY_1
   if idx<bars[school].size():
    if fight:cast(bars[school][idx])
    else:select(bars[school][idx])
func tick(dt):
 clock+=dt
 if fight:
  elapsed+=dt
  if auto and elapsed-last>0.85:
   for i in bars[school]:
    if stage(cards()[i])>=0 and cds.get(i,0)<=elapsed:
     cast(i)
     break
var accumulator=0.0
func _process(dt):
 tick(dt)
 accumulator+=dt
 if accumulator<1.0/30:return
 accumulator=0
 if clock-focused>0.04 or fight:
  render()
  texture.update(canvas)
func render():
 hit.clear()
 canvas.fill(Color(INK))
 if fight:
  battle()
  return
 var a=cards()
 var c=a[pick]
 var age=int((rank-1)/10)
 var accent=colors[age]
 box(0,0,1280,76,"10232e")
 box(0,75,1280,1,"846e48")
 txt(23,15,"Võ học",31,GOLD)
 txt(189,22,names[school],23)
 for i in 3:button(353+i*100,18,94,40,ages[i],change.bind((i+1)*10),i==age)
 button(686,18,38,40,"−",change.bind(rank-1))
 txt(767,24,"R"+str(rank),19,accent,true)
 button(811,18,38,40,"+",change.bind(rank+1))
 button(1085,17,170,42,"HUD chiến đấu",open_hud,true)
 txt(925,27,"ART   /   R2",14,DIM)
 for k in 12:
  var yy=91+k*50
  frame(15,yy,158,45,GOLD if k==school else "1c343e","314044" if k==school else "0f202a")
  tile(k,29,20,yy+5,35)
  txt(65,yy+10,names[k],15,GOLD if k==school else WHITE)
  area(15,yy,158,45,choose.bind(k))
 var order=range(1,29)
 order.sort_custom(func(u,v):return a[u].r<a[v].r or (a[u].r==a[v].r and u<v))
 var points={0:Vector2i(540,134)}
 for j in 28:points[order[j]]=Vector2i(254+(j%7)*95,231+(j/7)*101)
 txt(199,97,ages[age]+" giới",22,accent)
 txt(199,131,"Mốc học dự kiến",14,DIM)
 txt(691,98,"F   Chủ động",15,GOLD)
 txt(691,125,"P   Nội tại",15,accent)
 line(539,155,539,182,"466779")
 line(254,182,824,182,"466779")
 for j in 7:line(254+j*95,182,254+j*95,535,"304857")
 for j in 29:
  if j in c.links or pick in a[j].links:
   line(points[pick].x,points[pick].y,points[j].x,points[j].y,GOLD)
 for i in 29:
  var p=points[i]
  emblem(i,p.x-28,p.y-28,56,i==pick)
  area(p.x-39,p.y-38,78,88,select.bind(i))
  if i:
   box(p.x-36,p.y+33,72,21,INK)
   txt(p.x,p.y+34,a[i].id+" · "+str(int(a[i].r)),13,GOLD if i==pick else (DIM if rank<a[i].r else WHITE),true)
  else:txt(586,122,"Đánh thường",14,DIM)
 frame(899,91,361,608,"36505a","0f202a")
 emblem(pick,1028,113,102,true)
 var y=231
 for row in wrap_lines(c.n,322,20):
  txt(1079,y,row,20,GOLD,true)
  y+=27
 txt(1079,y+3,c.id+"   /   "+c.t+"   /   R"+str(int(c.r)),14,DIM,true)
 y+=35
 for t in 3:
  var r=int(c.r)+t*10
  var x=917+t*110
  if r<=30:
   button(x,y,104,34,ages[(r-1)/10]+" R"+str(r),change.bind(r),stage(c)==t)
 y+=45
 var lines=[]
 var refs=[]
 for other in a:
  if other.i in c.links or c.i in other.links:refs.append(other.id)
 if refs:lines.append_array(wrap_lines("Liên hệ  ·  "+", ".join(refs),314,15))
 for v in c.v:
  if v!="":lines.append_array(wrap_lines(v,314,15))
 for d in c.d:
  if d!="":lines.append_array(wrap_lines(d,314,15))
 var per=max(1,int((583-y)/22))
 var pages=max(1,ceili(float(lines.size())/per))
 page=clampi(page,0,pages-1)
 for row in lines.slice(page*per,(page+1)*per):
  txt(922,y,row,15)
  y+=22
 if pages>1:button(920,588,318,33,"Chi tiết   "+str(page+1)+" / "+str(pages)+"   ›",next_page.bind(pages))
 var label="Gỡ khỏi HUD" if pick in bars[school] else ("Cần R"+str(int(c.r)) if rank<c.r else ("HUD đã đủ 6 ô" if bars[school].size()==6 else "Gắn vào HUD"))
 if c.id.begins_with("F"):button(920,641,318,40,label,equip,true)
 else:txt(1079,650,"Tự kích hoạt theo điều kiện" if pick else "Tự động đánh",15,accent,true)
 box(195,597,680,1,"375360")
 txt(199,616,"Bộ chiêu",19,GOLD)
 txt(199,647,str(bars[school].size())+" / 6 ô",15,DIM)
 slots(338,617,false)
func next_page(n): page=(page+1)%n
func slots(x,y,live):
 var b=bars[school]
 for i in 6:
  var xx=x+89*i
  frame(xx-4,y-4,72,72,"57707c","0b1a23")
  if i<b.size():
   var j=b[i]
   emblem(j,xx,y,64,j==pick and not live)
   area(xx-4,y-4,72,72,cast.bind(j) if live else select.bind(j))
   var left=cds.get(j,0)-elapsed
   if live and left>0:
    box(xx,y+64-int(left*16),64,int(left*16),"1c3546")
    txt(xx+32,y+15,"%.1f"%left,22,GOLD,true)
  else:txt(xx+32,y+14,"+",23,DIM,true)
  box(xx-4,y+47,20,21,"172530")
  txt(xx+6,y+48,str(i+1),13,GOLD,true)
var ground=null
func battle():
 if ground==null:
  ground=Image.new()
  ground.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://arena.webp"))
  ground.resize(1280,720)
  ground.convert(Image.FORMAT_RGBA8)
 canvas.blit_rect(ground,Rect2i(0,0,1280,720),Vector2i.ZERO)
 frame(21,19,340,91,"847451",INK)
 tile(school,29,30,29,70)
 txt(113,24,names[school]+"    R"+str(rank),17,GOLD)
 var hp=roundi(83+15*cos(elapsed*1.3))
 var mp=roundi(70+21*cos(elapsed*2))
 for z in 2:
  var yy=54+z*24
  box(111,yy,235,20,"233847")
  box(111,yy,int(2.35*[hp,mp][z]),20,["893c42","186683"][z])
  txt(122,yy,["HP   ","MP   "][z]+str([hp,mp][z])+"%",13)
 button(1087,21,168,43,"Về cây kỹ năng",open_hud)
 frame(464,20,352,41,"5e716e",INK)
 txt(640,29,"Thử HUD    /    Dữ liệu mô phỏng",16,GOLD,true)
 frame(281,594,718,106,"86754f",INK)
 slots(324,616,true)
 button(871,625,100,44,"Tự động",flip,auto)
 if pulse>=0 and elapsed-last<1.5:
  var yy=510-int((elapsed-last)*22)
  frame(430,yy,420,60,GOLD,INK)
  tile(school,pulse,437,yy+6,48)
  var desc=wrap_lines(cards()[pulse].n,335,15)
  for h in desc.size():txt(502,yy+(16 if desc.size()==1 else 6)+h*21,desc[h],15,GOLD)
func flip(): auto=not auto
