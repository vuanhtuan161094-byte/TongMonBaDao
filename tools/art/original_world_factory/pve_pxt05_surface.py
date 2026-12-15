"""Original material finishing for PXT05 R1; world-scale layered mineral, timber,
ceramic and leaf surfaces. No images or third-party textures."""
def texture(nodes,links,coord,scale,detail=2,stretch=None):
    t=nodes.new("ShaderNodeTexNoise")
    t.inputs["Scale"].default_value=scale;t.inputs["Detail"].default_value=detail
    if stretch is not None:
        v=nodes.new("ShaderNodeVectorMath");v.operation="MULTIPLY";v.inputs[1].default_value=stretch
        links.new(coord,v.inputs[0]);coord=v.outputs["Vector"]
    links.new(coord,t.inputs["Vector"]);return t.outputs["Fac"]
def ramp(nodes,links,factor,stops):
    r=nodes.new("ShaderNodeValToRGB");rr=r.color_ramp
    rr.elements[0].position=stops[0][0];rr.elements[0].color=(*stops[0][1],1)
    rr.elements[1].position=stops[-1][0];rr.elements[1].color=(*stops[-1][1],1)
    for p,c in stops[1:-1]:rr.elements.new(p).color=(*c,1)
    links.new(factor,r.inputs["Fac"]);return r.outputs["Color"]
def mult(c,f):return tuple(max(0,min(1,v*f)) for v in c)
def bump(nodes,links,bs,height,strength,distance):
    b=nodes.new("ShaderNodeBump");b.inputs["Strength"].default_value=strength;b.inputs["Distance"].default_value=distance
    links.new(height,b.inputs["Height"]);links.new(b.outputs["Normal"],bs.inputs["Normal"])
def finish_materials(materials,palette):
    for name,m in materials.items():
        c=palette[name];n=m.node_tree.nodes;l=m.node_tree.links;bs=n.get("Principled BSDF")
        pos=n.new("ShaderNodeTexCoord").outputs["Object"]
        if name.startswith("stone"):
            # Horizontal layers cut by mineral veins with a gentle weathered
            # green patina. Material variation is continuous across mesh faces.
            grain=texture(n,l,pos,2.9,4,(1.15,1.15,3.8))
            detail=texture(n,l,pos,16,3)
            hue=ramp(n,l,grain,[(.18,mult(c,.42)),(.40,mult(c,.75)),(.58,mult(c,1.08)),(.80,mult(c,1.30))])
            mottled=ramp(n,l,detail,[(.15,(.62,.65,.60)),(.82,(1,1,.94))])
            mix=n.new("ShaderNodeMixRGB");mix.blend_type="MULTIPLY";mix.inputs[0].default_value=.63
            l.new(hue,mix.inputs[1]);l.new(mottled,mix.inputs[2]);l.new(mix.outputs[0],bs.inputs["Base Color"])
            bump(n,l,bs,detail,.32,.065);bs.inputs["Roughness"].default_value=.91
        elif name.startswith("wood") or name.startswith("bamboo"):
            long=texture(n,l,pos,3.8,3,(6,6,.25))
            hue=ramp(n,l,long,[(.18,mult(c,.49)),(.44,mult(c,.84)),(.68,mult(c,1.22)),(.86,mult(c,1.45))])
            l.new(hue,bs.inputs["Base Color"]);bump(n,l,bs,long,.20,.027)
            bs.inputs["Roughness"].default_value=.72
        elif name.startswith("jade"):
            ceramic=texture(n,l,pos,8.5,2)
            hue=ramp(n,l,ceramic,[(.15,mult(c,.65)),(.48,mult(c,.93)),(.83,mult(c,1.23))])
            l.new(hue,bs.inputs["Base Color"]);bump(n,l,bs,ceramic,.12,.015);bs.inputs["Roughness"].default_value=.52
        elif name.startswith("leaf") or name in ("fern","grass","moss"):
            organic=texture(n,l,pos,5.2,2)
            hue=ramp(n,l,organic,[(.18,mult(c,.64)),(.54,mult(c,1)),(.82,mult(c,1.28))])
            l.new(hue,bs.inputs["Base Color"])
        elif name=="foam":
            bs.inputs["Base Color"].default_value=(.30,.53,.42,1);bs.inputs["Roughness"].default_value=.47
def finish_water(m,depth,normal):
    n=m.node_tree.nodes;l=m.node_tree.links;bs=n.get("Principled BSDF")
    pos=n.new("ShaderNodeTexCoord").outputs["Object"]
    flow=texture(n,l,pos,2.7,3,(.85,2.3,1))
    tones=ramp(n,l,flow,[(.16,(.54,.70,.66)),(.45,(.83,.94,.88)),(.69,(1,1,.95)),(.85,(.76,.93,.89))])
    mix=n.new("ShaderNodeMixRGB");mix.blend_type="MULTIPLY";mix.inputs[0].default_value=.65
    l.new(depth.outputs["Color"],mix.inputs[1]);l.new(tones,mix.inputs[2]);l.new(mix.outputs[0],bs.inputs["Base Color"])
    normal.inputs["Strength"].default_value=.25;normal.inputs["Distance"].default_value=.032
    bs.inputs["Roughness"].default_value=.39
