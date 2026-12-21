"""Professional craft transfer from retained source study (not upstream code).
All operations restricted to offline art; placement, camera, lighting and consumer unchanged.
"""
import bpy,math,random
from mathutils import Vector
def source_pbr(root,provenance):
    """PXT06 editable source archive stores images packed inside terrain.blend.
    Resolve exact original bytes by manifest SHA256; no basename-only substitution.
    """
    import hashlib
    from pathlib import Path
    from pve_pxt06_ingest import fetch
    packed={}
    for im in bpy.data.images:
        for entry in im.packed_files:
            pf=entry.packed_file
            if pf:
                digest=hashlib.sha256(pf.data).hexdigest()
                packed.setdefault(digest,im)
    images={}
    for name in ("leafy_grass","forest_floor","grass_path_2","mossy_rock","grassy_cobblestone","wood_planks"):
        asset=provenance["assets"][name]
        assert asset["license"]=="CC0"
        for channel,path in asset["maps"].items():
            basename=Path(path).name
            records=[f for f in asset["files"] if Path(f["path"]).name==basename]
            assert len(records)==1,(name,channel,records)
            rec=records[0];expected=rec["sha256"]
            im=packed.get(expected)
            if im is not None:
                source="verified packed master"
            else:
                p=root/path
                if p.is_file():
                    data=p.read_bytes();source="verified loose source"
                else:
                    # Only retrieve the exact missing original channel, not the library.
                    assert rec["url"].startswith("https://dl.polyhaven.org/")
                    data=fetch(rec["url"]);source="verified original channel recovery"
                assert len(data)==rec["bytes"] and hashlib.sha256(data).hexdigest()==expected,(name,channel,"source mismatch")
                p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(data)
                im=bpy.data.images.load(str(p),check_existing=False);im.pack()
            if channel!="diff":im.colorspace_settings.name="Non-Color"
            images[(name,channel)]=im
            print("CRAFT_PBR",name,channel,source,expected,flush=True)
    return images
def node_image(t,im,position,scale):
    v=t.nodes.new("ShaderNodeVectorMath");v.operation="SCALE";v.inputs["Scale"].default_value=scale
    t.links.new(position,v.inputs[0])
    n=t.nodes.new("ShaderNodeTexImage");n.image=im;n.projection="BOX";n.projection_blend=.23
    t.links.new(v.outputs["Vector"],n.inputs["Vector"])
    return n.outputs["Color"]
def mathnode(t,operation,a,b=None):
    n=t.nodes.new("ShaderNodeMath");n.operation=operation
    for i,v in enumerate((a,b)):
        if v is None:continue
        if isinstance(v,(int,float)):n.inputs[i].default_value=v
        else:t.links.new(v,n.inputs[i])
    return n.outputs[0]
def noise(t,pos,scale,detail=3,rough=.68):
    n=t.nodes.new("ShaderNodeTexNoise");n.inputs["Scale"].default_value=scale;n.inputs["Detail"].default_value=detail;n.inputs["Roughness"].default_value=rough;t.links.new(pos,n.inputs["Vector"]);return n.outputs["Fac"],n.outputs["Color"]
def ramp(t,f,stops):
    n=t.nodes.new("ShaderNodeValToRGB");r=n.color_ramp
    for i,(p,c) in enumerate(stops):
        e=r.elements[i] if i<2 else r.elements.new(p);e.position=p;e.color=c
    t.links.new(f,n.inputs["Fac"]);return n.outputs["Color"]
def mix(t,a,b,f):
    n=t.nodes.new("ShaderNodeMixRGB")
    for i,v in enumerate((f,a,b)):
        if isinstance(v,(float,int,tuple,list)):n.inputs[i].default_value=v
        else:t.links.new(v,n.inputs[i])
    return n.outputs[0]
def bump(t,bs,height,strength,distance,normal=None):
    n=t.nodes.new("ShaderNodeBump");n.inputs["Strength"].default_value=strength;n.inputs["Distance"].default_value=distance
    t.links.new(height,n.inputs["Height"])
    if normal is not None:t.links.new(normal,n.inputs["Normal"])
    t.links.new(n.outputs["Normal"],bs.inputs["Normal"])
def terrain_finish(t,bs,pos,color,attr,images,base,biome):
    # Layer real material roughness and triplanar source normals instead of diffuse-only tint.
    layers=[(base,.37,None),("forest_floor",.48,"woodland"),("grass_path_2",.43,"route"),("mossy_rock",.48,"shore"),("grassy_cobblestone",.40,"court")]
    def channel(key,default):
        result=None
        for name,scale,mask in layers:
            v=node_image(t,images[(name,key)],pos,scale) if (name,key) in images else default
            result=v if result is None else mix(t,result,v,attr(mask))
        return result
    # Box-projected normals are used as height detail, not a false tangent-space normal basis.
    raw=channel("nor_gl",(.5,.5,1,1))
    sep=t.nodes.new("ShaderNodeSeparateColor");t.links.new(raw,sep.inputs[0])
    micro,_=noise(t,pos,7.7,3);meso,_=noise(t,pos,.83,4)
    rough=channel("rough",(.83,.83,.83,1))
    t.links.new(rough,bs.inputs["Roughness"])
    detail=mathnode(t,"ADD",mathnode(t,"MULTIPLY",sep.outputs[0],.32),mathnode(t,"MULTIPLY",micro,.68))
    bump(t,bs,detail,.42,.075)
    # Low amplitude earthy transitions; preserve the original palette and authored routes.
    modulation=ramp(t,meso,[(.12,(.68,.65,.58,1)),(.48,(.88,.89,.82,1)),(.85,(1,1,.97,1))])
    mult=t.nodes.new("ShaderNodeMixRGB");mult.blend_type="MULTIPLY";mult.inputs[0].default_value=.29;t.links.new(color,mult.inputs[1]);t.links.new(modulation,mult.inputs[2])
    t.links.new(mult.outputs[0],bs.inputs["Base Color"])
def fluid_finish(material,wet):
    t=material.node_tree;t.nodes.clear()
    bs=t.nodes.new("ShaderNodeBsdfPrincipled");o=t.nodes.new("ShaderNodeOutputMaterial");t.links.new(bs.outputs[0],o.inputs["Surface"])
    pos=t.nodes.new("ShaderNodeNewGeometry").outputs["Position"]
    depth=t.nodes.new("ShaderNodeAttribute");depth.attribute_name="CraftDepth";d=depth.outputs["Fac"]
    tint=t.nodes.new("ShaderNodeVertexColor");tint.layer_name="WaterDepth"
    n,nc=noise(t,pos,1.65,4);fine,_=noise(t,pos,13.0,3)
    def cells(scale,warp):
        w=t.nodes.new("ShaderNodeVectorMath");w.operation="SCALE";w.inputs["Scale"].default_value=warp;t.links.new(nc,w.inputs[0])
        add=t.nodes.new("ShaderNodeVectorMath");add.operation="ADD";t.links.new(pos,add.inputs[0]);t.links.new(w.outputs[0],add.inputs[1])
        v=t.nodes.new("ShaderNodeTexVoronoi");v.feature="DISTANCE_TO_EDGE";v.inputs["Scale"].default_value=scale;t.links.new(add.outputs[0],v.inputs["Vector"])
        return v.outputs["Distance"]
    if wet==2:
        # Wide, warped crust plates with broken, tapered fissures; avoid the regular Voronoi web.
        edge=cells(1.15,1.05)
        crack_width=mathnode(t,"ADD",.014,mathnode(t,"MULTIPLY",n,.018))
        fissure=mathnode(t,"LESS_THAN",edge,crack_width)
        segment=mathnode(t,"GREATER_THAN",fine,.34)
        hot=mathnode(t,"MULTIPLY",fissure,segment)
        core=mathnode(t,"MULTIPLY",hot,ramp(t,d,[(0,(0,0,0,1)),(.23,(.92,.92,.92,1)),(1,(1,1,1,1))]))
        crust=ramp(t,n,[(.16,(.022,.014,.011,1)),(.52,(.095,.043,.022,1)),(.85,(.19,.080,.025,1))])
        magma=ramp(t,fine,[(.10,(.55,.027,.001,1)),(.50,(1,.17,.006,1)),(.86,(1,.68,.05,1))])
        color=mix(t,crust,magma,core);t.links.new(color,bs.inputs["Base Color"]);t.links.new(magma,bs.inputs["Emission Color"]);t.links.new(mathnode(t,"MULTIPLY",core,2.8),bs.inputs["Emission Strength"])
        bs.inputs["Roughness"].default_value=.72
        bump(t,bs,mathnode(t,"MULTIPLY",fine,mathnode(t,"SUBTRACT",1,hot)),.6,.14)
    elif wet==4:
        # Sparse, warped fractures with interrupted edges; retain broad translucent ice plates.
        edge=cells(1.05,.82)
        crack_width=mathnode(t,"ADD",.012,mathnode(t,"MULTIPLY",n,.014))
        fracture=mathnode(t,"LESS_THAN",edge,crack_width)
        segment=mathnode(t,"GREATER_THAN",fine,.23)
        cracks=mathnode(t,"MULTIPLY",fracture,segment)
        ice=ramp(t,n,[(.1,(.12,.29,.37,1)),(.48,(.32,.54,.62,1)),(.92,(.68,.79,.80,1))])
        color=mix(t,ice,(.20,.38,.49,1),cracks)
        edge=mathnode(t,"LESS_THAN",d,.17)
        color=mix(t,color,(.78,.84,.85,1),mathnode(t,"MULTIPLY",edge,.65))
        t.links.new(color,bs.inputs["Base Color"]);bs.inputs["IOR"].default_value=1.31;bs.inputs["Roughness"].default_value=.24
        bs.inputs["Transmission Weight"].default_value=.15
        bump(t,bs,fine,.25,.032)
    else:
        # Actual bed intersection and Fresnel; depth tint and ripples, not an opaque color patch.
        color=mix(t,tint.outputs["Color"],(.018,.072,.063,1) if wet==1 else ((.10,.021,.032,1) if wet==3 else (.027,.048,.14,1)),mathnode(t,"MULTIPLY",d,.40))
        t.links.new(color,bs.inputs["Base Color"]);bs.inputs["IOR"].default_value=1.333;bs.inputs["Transmission Weight"].default_value=.67 if wet==1 else .43
        t.links.new(ramp(t,n,[(.05,(.075,.075,.075,1)),(.9,(.24,.24,.24,1))]),bs.inputs["Roughness"])
        bump(t,bs,mathnode(t,"ADD",mathnode(t,"MULTIPLY",n,.65),mathnode(t,"MULTIPLY",fine,.35)),.30,.055)
def photo_rock_collection(meshes,scene,variant,biome):
    """Use recovered CC0 glTF meshes, original UV and PBR, not primitive stand-ins."""
    rng=random.Random(63127+variant)
    valid=[m for m in meshes if len(m.vertices)>30 and len(m.polygons)>20]
    assert valid,"missing recovered rock geometry"
    for i in range(3):
        data=valid[(variant+i)%len(valid)]
        obj=bpy.data.objects.new("PXT06 real weathered rock",data);scene.collection.objects.link(obj)
        vs=[v.co for v in data.vertices]
        lo=Vector(tuple(min(v[j] for v in vs) for j in range(3)));hi=Vector(tuple(max(v[j] for v in vs) for j in range(3)));extent=hi-lo
        assert min(extent)>1e-5
        size=((1.9,1.3,1.4),(1.1,.95,.72),(.88,.70,.42))[i]
        scale=Vector(tuple(size[j]/extent[j] for j in range(3)))
        obj.scale=scale
        angle=variant*.72+i*1.8;obj.rotation_euler.z=angle
        center=(lo+hi)/2;center.z=lo.z
        offset=Vector((center.x*scale.x,center.y*scale.y,center.z*scale.z))
        from mathutils import Matrix
        obj.location=Vector(((0,.95,-.78)[i],(0,-.42,.60)[i],-.03))-Matrix.Rotation(angle,3,"Z")@offset
    # Curated large rocks keep original texture, silhouette, UV and material.
