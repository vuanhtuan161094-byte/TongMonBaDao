extends Node3D
const ORDER = [14,13,12,15,0,1,2,3,4,5,6,7,8,9,10,11]
const LEN = [78,90,72,66,38,40,42,72,72,45,41,76,120,120,120,105]
const SIZE = [3859,619,153,5633,292,281,240,240,1380,208774,0,281]
var sizes = SIZE.duplicate()
var camera = Camera3D.new()
var meshes = []
var tables = []
var stream:FileAccess
var log_file:FileAccess
var mode = 0
var step = 0
var wait_time = 0.0
var export_frames = false
var deer = []
var prep = 0
var clip = 0
var blade_tip = Marker3D.new()
func _ready():
 export_frames = "--record" in OS.get_cmdline_user_args()
 if export_frames:DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://out"))
 add_child(camera)
 camera.projection = Camera3D.PROJECTION_ORTHOGONAL
 camera.current = true
 blade_tip.name="BladeTip"
 add_child(blade_tip)
 for k in range(12):
  var f=FileAccess.open("res://data/%d.meshbin"%k,FileAccess.READ)
  var nv=f.get_32()
  var ni=f.get_32()
  var w=f.get_32()
  var h=f.get_32()
  var ids=f.get_buffer(nv*4).to_int32_array()
  if k==10:sizes[k]=Array(ids).max()+1
  var uv=f.get_buffer(nv*8).to_vector2_array()
  var triangles=f.get_buffer(ni*4).to_int32_array()
  var tex=Image.create_from_data(w,h,false,Image.FORMAT_RGBA8,f.get_buffer(w*h*4))
  var mat=StandardMaterial3D.new()
  mat.albedo_texture=ImageTexture.create_from_image(tex)
  mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  mat.cull_mode=BaseMaterial3D.CULL_DISABLED
  mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
  var m=MeshInstance3D.new()
  m.name=["Body","Hair","Crown","Face","Back","HeldSword","SleeveR","SleeveL","Lining","Stag","Saddle","SpiritBlade"][k]
  add_child(m)
  m.mesh=ArrayMesh.new()
  m.material_override=mat
  m.custom_aabb=AABB(Vector3(-6,-6,-6),Vector3(12,12,12))
  meshes.append(m)
  tables.append([ids,uv,triangles])
 var animal=FileAccess.open("res://data/deer.bin",FileAccess.READ)
 for j in range(13):deer.append(animal.get_buffer(sizes[9]*12).to_vector3_array())
 begin(0)
func begin(index):
 mode=index
 clip=ORDER[mode]
 prep={12:36,13:42,14:56}.get(clip,0)
 step=-prep
 stream=FileAccess.open("res://data/%d.poses"%clip,FileAccess.READ)
 if export_frames:log_file=FileAccess.open("res://out/%d.bin"%clip,FileAccess.WRITE)
 for k in range(12):meshes[k].visible=k<9 or (clip==14 and k in [9,10]) or (clip in [13,15] and k==11)
func apply_pose(k,points):
 var a=tables[k]
 var vertices=PackedVector3Array()
 vertices.resize(a[0].size())
 for idx in vertices.size():vertices[idx]=points[a[0][idx]]
 var mesh=meshes[k].mesh
 if mesh.get_surface_count()==0:
  var arrays=[]
  arrays.resize(Mesh.ARRAY_MAX)
  arrays[Mesh.ARRAY_VERTEX]=vertices
  arrays[Mesh.ARRAY_TEX_UV]=a[1]
  arrays[Mesh.ARRAY_INDEX]=a[2]
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},Mesh.ARRAY_FLAG_USE_DYNAMIC_UPDATE)
 else:mesh.surface_update_vertex_region(0,0,vertices.to_byte_array())
 if k==5:blade_tip.position=points[110]
 if export_frames:log_file.store_buffer(points.to_byte_array())
func tick():
 var n=clip
 var i=clampi(step,0,LEN[n]-1)
 var t=float(i)/LEN[n]
 var a=[30,27,53,64,-37,-37,-37,34,-48,18,37,-49,24,59,72,53][n]
 var tilt=11.0
 var x=-0.03
 var z=0.79
 var span=[1.97,2.01,2.04,2.06,2.5,2.5,2.5,2.8,2.62,2.1,2.04,2.22,2.1,3.25,3.32,2.62][n]
 if n in [4,5,6,8]:z=0.91
 if n==7:z=1.03
 if n==9:x=-0.30
 if n==11:
  x=-0.30*smoothstep(.33,.81,t)
  z=.75-.43*smoothstep(.36,.82,t)
  tilt=25.
 if n==12:
  var sit=smoothstep(0,prep,min(step+prep,LEN[n]+prep-1-step))
  z-=.31*sit
  span-=.47*sit
  a=31.-50.*t
 if n==13:
  z=1.13
  a=74.-39.*sin(t*PI)
 if n==14:
  z=1.32
  a=57.+26.*smoothstep(-56.,0.,step)-19.*smoothstep(120.,175.,step)
  x=.19
 if n==15:x=-.82;z=.97
 var angle=deg_to_rad(a)
 var b=deg_to_rad(tilt)
 var right=Vector3(cos(angle),sin(angle),0)
 var back=Vector3(sin(angle)*cos(b),-cos(angle)*cos(b),sin(b))
 var up=back.cross(right)
 camera.transform=Transform3D(Basis(right,up,back),right*x+up*z+back*9)
 camera.size=span
 if export_frames:
  log_file.store_buffer(PackedFloat32Array([a,tilt,right.dot(camera.position),up.dot(camera.position),camera.size]).to_byte_array())
 for k in range(12):
  if not meshes[k].visible:continue
  if k==9:
   var mix_weight=smoothstep(0.,12.,min(step,119-step))
   var verts:PackedVector3Array=deer[1+i%12]
   if mix_weight<=0.:verts=deer[0]
   elif mix_weight<1.:
    verts=verts.duplicate()
    for j in verts.size():verts[j]=deer[0][j].lerp(verts[j],mix_weight)
   apply_pose(k,verts)
  else:apply_pose(k,stream.get_buffer(sizes[k]*12).to_vector3_array())
 step+=1
 if step==LEN[n]+prep:
  assert(stream.get_position()==stream.get_length())
  if export_frames:log_file.close()
  print("CLIP ",n," ",step+prep)
  if mode==15 and export_frames:get_tree().quit();return
  begin((mode+1)%16)
func _process(delta):
 wait_time+=delta
 if export_frames or wait_time>=1./30:
  wait_time=0
  tick()
