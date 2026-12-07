"""Original Imperial architectural studies for seven existing masterplan zones.
Local design-space only. No placement, capacity, gameplay or runtime authority.
Loaded by imperial_review.py after the verified Imperial and World Factory helpers.
"""
ZONE_PARCELS={
    "residence":(45,37), "cultivation":(45,35), "body_training":(44,35),
    "agroforestry":(45,47), "manufacturing":(44,46),
    "mining":(44,38), "logistics":(43,37),
}

def garden_palette(theme):
    palette(theme)
    landscape_mats()
    mat("lawn",(.17,.26,.085),.88,0,.17)
    mat("terracotta",(.38,.22,.12),.83,0,.19)
    mat("dark_soil",(.14,.082,.036),.92,0,.22)
    mat("plant_bright",(.43,.58,.16),.76,0,.12)
    mat("ore",(.15,.34,.35),.38,.22,.07)
    mat("ember",(.74,.22,.035),.38,.10,.06)
    mat("silk_purple",(.26,.075,.32),.55,0,.07)

def grounds(w,d,theme):
    garden_palette(theme)
    slab("local review foundation",0,0,-.28,w-1.6,d-1.6,.28,"stone")
    slab("landscaped court",0,0,0,w-2.0,d-2.0,.075,"lawn")

def paving_union(rects,z=.08,material="paving_stone"):
    # Partition the exact union of the rectangles into non-overlapping tiles.
    # This removes the coincident faces seen as black intersections in CI260.
    def subdivide(edges):
        out=[edges[0]]
        for a,b in zip(edges,edges[1:]):
            n=max(1,math.ceil((b-a)/1.85))
            out.extend(a+(b-a)*j/n for j in range(1,n+1))
        return out
    xs=subdivide(sorted({v for x,y,w,d in rects for v in (x-w/2,x+w/2)}))
    ys=subdivide(sorted({v for x,y,w,d in rects for v in (y-d/2,y+d/2)}))
    verts=[];faces=[];tiles=[]
    for xa,xb in zip(xs,xs[1:]):
        for ya,yb in zip(ys,ys[1:]):
            x,y=(xa+xb)/2,(ya+yb)/2
            if not any(abs(x-cx)<w/2 and abs(y-cy)<d/2 for cx,cy,w,d in rects):
                continue
            gap=min(.032,(xb-xa)*.12,(yb-ya)*.12)
            dx,dy=(xb-xa-gap)/2,(yb-ya-gap)/2
            assert dx>0 and dy>0
            off=len(verts)
            verts.extend((x+i*dx,y+j*dy,z+k*.10) for k in (0,1) for j in (-1,1) for i in (-1,1))
            faces.extend(tuple(off+i for i in f) for f in ((0,2,3,1),(4,5,7,6),(0,1,5,4),(2,6,7,3),(0,4,6,2),(1,3,7,5)))
            tiles.append((xa,xb,ya,yb))
    assert tiles and len(tiles)==len(set(tiles))
    o=mesh("Imperial stone paving union",verts,faces,material)
    bevel=o.modifiers.new("Hand-cut tile edges","BEVEL");bevel.width=.014;bevel.segments=2
    print("PAVING_UNION_TILES",len(tiles),flush=True)
    return o

def paving(x,y,w,d,z=.08,material="paving_stone"):
    return paving_union([(x,y,w,d)],z,material)

def natural_rock(x,y,z,r,h,seed,material="rock"):
    # Deterministic original faceted stone, no downloaded geometry.
    import random
    rng=random.Random(seed);n=7
    angles=[2*pi*i/n for i in range(n)]
    radii=[r*rng.uniform(.72,1) for _ in angles]
    v=[(x+rr*cos(a)*scale,y+rr*sin(a)*scale,z+height)
       for scale,height in ((.78,0),(1,h*.36),(.56,h*.83))
       for a,rr in zip(angles,radii)]
    v.append((x+r*.13,y-r*.10,z+h))
    f=[tuple(reversed(range(n)))]
    for j in range(2):
        for i in range(n):
            k=(i+1)%n;f.append((j*n+i,j*n+k,(j+1)*n+k,(j+1)*n+i))
    f.extend((2*n+i,2*n+(i+1)%n,3*n) for i in range(n))
    return mesh("Natural split mountain stone",v,f,material)

def rock_garden(x,y,seed,scale=1):
    for i,(dx,dy,rr,hh) in enumerate(((0,0,.88,1.22),(.82,.36,.49,.68),(-.67,.32,.44,.60),(.15,-.66,.40,.37))):
        natural_rock(x+dx*scale,y+dy*scale,.08,rr*scale,hh*scale,seed+i)
    ellipsoids("Ground cover at rockery",[(x-.57*scale,y-.4*scale,.24,.52*scale,.40*scale,.18),(x+.68*scale,y-.32*scale,.22,.46*scale,.35*scale,.16)],"moss")

def front_steps(x,y,w,d,z):
    front=y-d/2-.475
    for i in range(3):
        slab("Dressed stone entrance stair",x,front-1.05+(i+.5)*.35,.08,min(3.5,w*.42),.33,(z+.36-.08)*(i+1)/3,"cream_marble")

def lantern_post(x,y,z=.18):
    slab("lantern footing",x,y,z,.48,.48,.13,"stone")
    rod((x,y,z+.13),(x,y,z+1.50),.10,"wood",n=10)
    lantern(x,y,z+1.35)

def court_hall(x,y,w,d,z=.18,h=2.8,upper=False):
    slab("raised hall podium",x,y,z,w+1.05,d+.95,.36)
    slab("projecting marble podium cornice",x,y,z+.27,w+1.16,d+1.06,.085,"ivory")
    front_steps(x,y,w,d,z)
    for side in (-1,1):
        stone_post(x+side*(min(3.5,w*.42)/2+.34),y-d/2-1.05,z,.48)
    hall_story(x,y,z+.36,w,d,h,1.05,3)
    if upper:
        hall_story(x,y,z+.36+h+1.10,w*.66,d*.64,1.6,.84,2,True)

def oct_pavilion(x,y,z,r,h,roof_rise=1.15,solid=False):
    polygon_cylinder("octagonal stone podium",(x,y,z),r+.38,.34,"cream_marble",8)
    for i in range(8):
        a=2*pi*i/8
        column(x+(r-.24)*cos(a),y+(r-.24)*sin(a),z+.34,h,.135)
    if solid:
        polygon_cylinder("octagonal tower timber core",(x,y,z+.35),r*.61,h-.12,"wood",8)
        for zz in (z+.47,z+h+.13):
            ring(x,y,zz,r*.78,"imperial_gold",.055)
    eave=z+.34+h+.13
    oct_roof(x,y,r+.48,eave,roof_rise)
    for i in range(8):
        a,b=2*pi*i/8,2*pi*(i+1)/8
        rr=r+.48
        pts=[(x+rr*((1-u)*cos(a)+u*cos(b)),y+rr*((1-u)*sin(a)+u*sin(b)),eave+.24*abs(2*u-1)**5+.045) for u in [j/16 for j in range(17)]]
        tube_batch("Imperial octagon gilded eave",[pts],.032,"imperial_gold",6)
        if solid:
            aa=2*pi*(i+.5)/8
            px,py=x+r*.84*cos(aa),y+r*.84*sin(aa)
            lantern(px,py,z+h-.10)

def garden_trees(points):
    for i,(x,y,h) in enumerate(points):
        pine(x,y,h,200+i)

def residence():
    grounds(*ZONE_PARCELS["residence"],"jade")
    # A residential cloister: deep verandahs, two side lodges, quieter central court.
    paving_union([(0,-2,7,25),(0,-2,30,9)])
    court_hall(0,9,13.8,7.5,h=3.0,upper=True)
    for side in (-1,1):
        court_hall(side*12,-5,9.0,7.0,h=2.75)
        court_hall(side*12,7.0,8.0,6.3,h=2.45)
        stone_rail((side*4.1,-11.2,0),(side*4.1,2.5,0),.18)
        for y in (-11,-2,4): lantern_post(side*4.55,y)
        oct_pavilion(side*15.3,-13.0,.18,2.0,1.8,.77)
    polygon_cylinder("quiet courtyard pond rim",(0,-4.0,.18),2.45,.34,"cream_marble",32)
    polygon_cylinder("still jade water",(0,-4.0,.51),2.15,.035,"water",32)
    polygon_cylinder("central stone lotus plinth",(0,-4.0,.54),.42,.46,"ivory",8)
    ring(0,-4.0,.555,2.27,"imperial_gold",.04)
    for i in range(7):
        a=i*2*pi/7
        ellipsoids("Lotus leaves and petals",[(1.35*cos(a),-4+1.35*sin(a),.56,.29,.23,.045)],"jade")
        ellipsoids("Lotus flower",[(1.35*cos(a),-4+1.35*sin(a),.64,.15,.15,.10)],"lotus")
    for side in (-1,1):
        rock_garden(side*18,-8.5,340+side,.9)
        rock_garden(side*8.4,-13.9,350+side,.85)
    garden_trees([(-18,13,3.2),(18,13,3.2),(-19,-2,2.8),(19,-2,2.8),(-7,14,2.6),(7,14,2.6)])

def cultivation():
    grounds(*ZONE_PARCELS["cultivation"],"indigo")
    paving(0,-5,7,22)
    # Central multi-storey octagonal cultivation tower over real stone rings.
    for z,r,h in ((.18,8.8,.45),(.63,7.6,.52),(1.15,5.9,.55)):
        polygon_cylinder("concentric meditation terrace",(0,3.8,z),r,h,"cream_marble",48)
    stair(0,-8.4,-2.0,5.4,1.70,10)
    for i,(r,z,h) in enumerate(((4.6,1.70,2.8),(3.5,6.1,2.05),(2.45,9.25,1.6))):
        oct_pavilion(0,3.8,z,r,h,1.35 if i==0 else 1.08,solid=True)
    for side in (-1,1):
        for y in (-7.8,8.5):
            oct_pavilion(side*13,y,.18,3.0,2.15,1.0)
            ring(side*13,y,.53,1.35,"imperial_gold",.045)
        lantern_post(side*4.1,-10.0)
    for side in (-1,1):
        for y in (-2.0,3.6):
            rock_garden(side*9.5,y,420+int(y*10)+side,1.0)
        for y in (-12.1,-3.6):
            lantern_post(side*5.4,y)
    garden_trees([(-18,13,3.5),(18,13,3.5),(-18,-12,3.0),(18,-12,3.0)])

def body_training():
    grounds(*ZONE_PARCELS["body_training"],"slate")
    paving(0,-4,21,20,material="stone")
    slab("martial training platform",0,-3,.18,17.5,15.5,.35,"paving_stone")
    for z,r in ((.535,6.0),(.536,3.0)):
        ring(0,-3,z,r,"dark_gold",.07)
    for i in range(8):
        a=2*pi*i/8
        x,y=7.2*cos(a),-3+7.2*sin(a)
        slab("training pillar base",x,y,.53,.9,.9,.20,"stone")
        rod((x,y,.73),(x,y,2.75),.27,"wood",n=12)
        rod((x,y,2.45),(x,y,2.65),.34,"bronze",n=12)
        rod((x,y,.86),(x,y,1.02),.36,"dark_gold",n=12)
        rod((x,y,1.62),(x,y,1.74),.29,"imperial_gold",n=12)
        sphere("Martial pillar carved finial",(x,y,2.85),.28,"bronze")
    for side in (-1,1):
        stone_rail((side*9.2,-9.2,0),(side*9.2,3.9,0),.18)
        rock_garden(side*17.3,-14.0,530+side,.95)
    front_steps(0,-3,17.5,15.5,.17)
    court_hall(0,11,14.8,5.4,h=3.0,upper=True)
    for side in (-1,1):
        court_hall(side*15,4.5,7.0,5.0,h=2.6)
        for y in (-11.5,-7.2):
            x=side*14.5
            slab("weapon rack foot",x,y,.18,3.8,.66,.20,"wood")
            for u in (-1.65,1.65):
                rod((x+u,y,.38),(x+u,y,2.15),.12,"wood",n=10)
            rod((x-1.65,y,1.78),(x+1.65,y,1.78),.11,"wood",n=10)
            for u in (-1.15,-.38,.38,1.15):
                rod((x+u,y,.41),(x+u,y,2.4),.045,"bronze",n=8)
                xx=x+u
                # Bevelled pointed sword with a separate bronze guard.
                mesh("Forged training blade",[(xx-.10,y,1.64),(xx+.10,y,1.64),(xx+.07,y,2.24),(xx,y,2.49),(xx-.07,y,2.24),(xx,y-.065,1.77),(xx,y+.065,1.77)],[(0,5,4),(4,5,3),(3,5,2),(2,5,1),(1,5,0),(0,1,6),(1,2,6),(2,3,6),(3,4,6),(4,0,6)],"ivory")
                cube("Bronze sword crossguard",(xx,y,1.60),(.28,.14,.085),"bronze",.018)
        lantern_post(side*11,-12.6)
    garden_trees([(-19,13,3.0),(19,13,3.0)])

def agroforestry():
    grounds(*ZONE_PARCELS["agroforestry"],"jade")
    # The agricultural and forest halves have separate recognizable silhouettes.
    paving(0,0,4,39)
    court_hall(-10,15.2,10.0,5.3,h=2.5)
    court_hall(10,15.2,10.0,5.3,h=2.5)
    for k,y in enumerate((-13.0,-3.0,7.0)):
        lift=k*.48
        slab("retaining stone agricultural terrace",-10.0,y,.075,15.6,8.5,.12+lift,"stone")
        slab("terraced growing bed",-10.0,y,.195+lift,15.2,8.1,.24,"dark_soil")
        slab("irrigation channel",-18.0,y,.09,.72,8.0,.20+lift,"stone")
        slab("irrigation water",-18.0,y,.29+lift,.49,7.9,.035,"water")
        for j in range(5):
            yy=y-3.1+j*1.55
            slab("raised cultivation row",-10,yy,.435+lift,13.5,.8,.13,"terracotta")
            plants=[(-16.2+i*.82,yy,.68+lift,.31,.27,.27+(.04*((i+j+k)%3))) for i in range(16)]
            ellipsoids("young spirit crops",plants,"plant_bright")
        for x in (-17.5,-2.5):
            cube("field retaining edge",(x,y,.34+lift),(.24,8.2,.42),"stone",.04)
    for row in range(4):
        for col in range(4):
            x=5.5+col*4.05; y=-17.5+row*7.0
            pine(x+.26*sin(row*2+col),y+.34*cos(col*2+row),2.8+.55*((row+col)%3),600+row*4+col)
    for x,y in ((5.5,-21),(12,-20.5),(18,-20),(18,5.0),(4.3,6.5)):
        rock_garden(x,y,690+int(x*10),.85)
    paving(10.8,10.1,14,2.6)
    for y in (-15,-2,12): lantern_post(2.65,y)

def manufacturing():
    grounds(*ZONE_PARCELS["manufacturing"],"amber")
    paving_union([(0,0,7,38),(0,0,34,7)])
    # Workshop compounds have differentiated rooflines and visible craft props.
    for side in (-1,1):
        court_hall(side*11,12.0,12,7.6,h=3.0,upper=True)
        court_hall(side*11,-11.5,12,7.6,h=2.9)
    # Forge chimney and furnace, stationary model details rather than live VFX.
    for x in (-17,-12):
        polygon_cylinder("kiln masonry base",(x,-6.0,.18),1.10,1.55,"stone",12)
        polygon_cylinder("kiln copper collar",(x,-6.0,1.7),1.01,.16,"bronze",16)
        polygon_cylinder("tall furnace chimney",(x,-6.0,1.86),.55,4.0,"terracotta",12)
        for zz in (2.15,3.12,4.10,5.05):
            polygon_cylinder("furnace reinforced bronze hoop",(x,-6.0,zz),.61,.11,"bronze",16)
        polygon_cylinder("chimney cap",(x,-6.0,5.86),.74,.22,"bronze",12)
        cube("kiln dark recessed hatch",(x,-7.04,.95),(.9,.14,.88),"ink",.09)
        cube("kiln gilded lintel",(x,-7.15,1.44),(1.10,.18,.11),"bronze",.02)
    for x in (8,13,18):
        polygon_cylinder("craft vessel base",(x,-6.3,.18),.78,.35,"stone",12)
        sphere("bronze cauldron",(x,-6.3,.94),.73,"bronze")
        polygon_cylinder("cauldron rim",(x,-6.3,1.38),.66,.17,"dark_gold",24)
        for side in (-1,1):
            rod((x+side*.55,-6.3,1.02),(x+side*.99,-6.3,1.27),.11,"bronze",n=10)
        polygon_cylinder("cauldron dark interior",(x,-6.3,1.551),.49,.012,"ink",24)
    for side in (-1,1):
        for y in (-4.6,4.6):
            x=side*5.3
            lantern_post(x,y)
            slab("work counter",side*13,y,.18,4.6,1.1,.76,"wood")
    for side in (-1,1):
        rock_garden(side*19.1,2.8,720+side,.85)
        for j in range(3):
            xx=side*(9.5+j*1.5)
            slab("Raw craft material bundle",xx,5.9,.18,1.0,.8,.34,"wood")
            rod((xx-.45,5.9,.54),(xx+.45,5.9,.54),.075,"bronze",n=8)
    garden_trees([(-19,20,2.6),(19,20,2.6),(-19,-20,2.6),(19,-20,2.6)])

def mining():
    grounds(*ZONE_PARCELS["mining"],"slate")
    paving(0,-7,7,20)
    # A stepped quarry is geometry, not a pasted mountain background.
    for i,(w,d,z) in enumerate(((23,12,.18),(19,9,1.0),(15,6,1.80))):
        slab("cut quarry terrace",0,10.0+i*.8,z,w,d,.82,"rock")
    # Natural irregular crags soften the old rectangular quarry silhouette.
    for i,(x,y,rr,hh) in enumerate(((-9.4,10.4,3.7,5.5),(-5.7,13.8,3.6,6.8),(-1.9,13.0,3.8,7.2),(2.6,14.0,3.4,6.1),(7.1,12.2,3.8,6.5),(10.3,8.8,2.8,4.7))):
        natural_rock(x,y,.8,rr,hh,800+i)
    for side in (-1,1):
        for j in range(3):
            natural_rock(side*(5.5+j*2.15),6.0+j*.9,.18,1.2+.26*j,1.7+.7*j,840+j+side*10)
    # Dark recessed entrance, framed by stone buttresses and timber.
    cube("mine shadow portal",(0,3.94,1.7),(5.5,.18,3.4),"ink",.07)
    for x in (-3.0,3.0):
        slab("mine stone buttress",x,3.7,.18,1.3,1.8,3.55,"stone")
    slab("mine heavy lintel",0,3.7,3.55,7.0,1.7,.65,"stone")
    roof_tier(7.5,3.1,4.28,1.0,0,3.7,.24)
    court_hall(-14,-8.8,8.0,5.2,h=2.5)
    court_hall(14,-8.8,8.0,5.2,h=2.5)
    for side in (-1,1):
        x=side*13.6
        for dx in (-1.6,1.6):
            for dy in (-1.25,1.25):
                rod((x+dx,4+dy,.18),(x+dx,4+dy,4.9),.20,"wood",n=12)
        for h in (1.35,3.4,4.75):
            cube("hoist crossbeam",(x,4,h),(4.0,.34,.32),"wood",.045)
        for yy in (2.75,5.25):
            rod((x-1.6,yy,1.35),(x+1.6,yy,3.4),.13,"wood",n=10)
            rod((x+1.6,yy,1.35),(x-1.6,yy,3.4),.13,"wood",n=10)
        rod((x-.75,4,4.05),(x+.75,4,4.05),.32,"bronze",n=12)
        rod((x,4,4.0),(x,4,1.4),.044,"wood_light",n=8)
        slab("Suspended ore basket",x,4,1.18,.95,.78,.36,"wood")
        roof_tier(4.2,3.8,5.02,.85,x,4,.19)
        for j in range(8):
            xx=side*(6.8+j%4*2.6); yy=-1.6+(j//4)*2.3
            natural_rock(xx,yy,.18,.68+.10*(j%3),.6+.18*(j%4),880+j+side*10,"ore" if j%3==0 else "rock")
        lantern_post(side*4.5,-8.0)
    garden_trees([(-18,14,3),(18,14,3)])

def logistics():
    grounds(*ZONE_PARCELS["logistics"],"plum")
    paving_union([(0,-3,8,27),(0,-3,31,8)])
    # Large granary-like silhouette, logistics halls and visible loading court.
    court_hall(0,10,15.2,7.8,h=3.5,upper=True)
    for side in (-1,1):
        court_hall(side*13,1.5,9.2,6.8,h=2.8)
        court_hall(side*13,-10.8,8.0,5.4,h=2.5)
        for j in range(3):
            for i in range(3):
                x=side*(6.3+i*1.42); y=-5.2+j*1.25
                ht=.63+.18*(j%2)
                slab("stacked cargo chest",x,y,.18,1.15,.92,ht,"wood")
                for u in (-.38,.38):
                    cube("cargo chest brass band",(x+u,y,.18+ht+.027),(.10,.96,.05),"bronze",.009)
                cube("Cargo chest clasp",(x,y-.48,.18+ht*.70),(.15,.06,.15),"bronze",.02)
        # Original static wooden freight cart, not a new transport mechanic.
        xx=side*12.0; yy=-6.3
        slab("Freight cart platform",xx,yy,.79,2.1,1.36,.22,"wood")
        for dx in (-.92,.92):
            for dy in (-.83,.83):
                rod((xx+dx,yy+dy-.14,.62),(xx+dx,yy+dy+.14,.62),.47,"wood",n=16)
                rod((xx+dx,yy+dy-.16,.62),(xx+dx,yy+dy+.16,.62),.13,"bronze",n=12)
        for dy in (-.56,.56):
            rod((xx,yy+dy,1.02),(xx+side*2.0,yy+dy,.93),.09,"wood",n=10)
        rock_garden(side*18.7,-4.9,930+side,.72)
        lantern_post(side*4.7,-13.5)
    garden_trees([(-18,14,3.0),(18,14,3.0),(-18,-15,2.8),(18,-15,2.8)])

ZONE_BUILDERS={
    "residence":residence,"cultivation":cultivation,"body_training":body_training,
    "agroforestry":agroforestry,"manufacturing":manufacturing,"mining":mining,
    "logistics":logistics,
}
