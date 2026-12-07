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

def paving(x,y,w,d,z=.08,material="paving_stone"):
    slab("stone pedestrian court",x,y,z,w,d,.10,material)
    for i in range(-int(w//2)+1,int(w//2),2):
        cube("stone expansion seam",(x+i,y,z+.103),(.025,d-.08,.008),"stone",.002)
    for j in range(-int(d//2)+1,int(d//2),2):
        cube("stone expansion seam",(x,y+j,z+.103),(w-.08,.025,.008),"stone",.002)

def lantern_post(x,y,z=.18):
    slab("lantern footing",x,y,z,.48,.48,.13,"stone")
    rod((x,y,z+.13),(x,y,z+1.50),.10,"wood",n=10)
    lantern(x,y,z+1.35)

def court_hall(x,y,w,d,z=.18,h=2.8,upper=False):
    slab("raised hall podium",x,y,z,w+1.05,d+.95,.36)
    hall_story(x,y,z+.36,w,d,h,1.05,3)
    if upper:
        hall_story(x,y,z+.36+h+1.10,w*.66,d*.64,1.6,.84,2,True)

def oct_pavilion(x,y,z,r,h,roof_rise=1.15):
    polygon_cylinder("octagonal stone podium",(x,y,z),r+.38,.34,"cream_marble",8)
    for i in range(8):
        a=2*pi*i/8
        column(x+(r-.24)*cos(a),y+(r-.24)*sin(a),z+.34,h,.135)
    oct_roof(x,y,r+.48,z+.34+h+.13,roof_rise)

def garden_trees(points):
    for i,(x,y,h) in enumerate(points):
        pine(x,y,h,200+i)

def residence():
    grounds(*ZONE_PARCELS["residence"],"jade")
    # A residential cloister: deep verandahs, two side lodges, quieter central court.
    paving(0,-2,7,25)
    paving(0,-2,30,9)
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
    garden_trees([(-18,13,3.2),(18,13,3.2),(-19,-2,2.8),(19,-2,2.8),(-7,14,2.6),(7,14,2.6)])

def cultivation():
    grounds(*ZONE_PARCELS["cultivation"],"indigo")
    paving(0,-5,7,22)
    # Central multi-storey octagonal cultivation tower over real stone rings.
    for z,r,h in ((.18,8.8,.45),(.63,7.6,.52),(1.15,5.9,.55)):
        polygon_cylinder("concentric meditation terrace",(0,3.8,z),r,h,"cream_marble",48)
    stair(0,-8.4,-2.0,5.4,1.70,10)
    for i,(r,z,h) in enumerate(((4.6,1.70,2.8),(3.5,6.1,2.05),(2.45,9.25,1.6))):
        oct_pavilion(0,3.8,z,r,h,1.35 if i==0 else 1.08)
    for side in (-1,1):
        for y in (-7.8,8.5):
            oct_pavilion(side*13,y,.18,3.0,2.15,1.0)
            ring(side*13,y,.53,1.35,"imperial_gold",.045)
        lantern_post(side*4.1,-10.0)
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
                cube("training blade",(x+u,y,2.08),(.15,.052,.83),"ivory",.012)
        lantern_post(side*11,-12.6)
    garden_trees([(-19,13,3.0),(19,13,3.0)])

def agroforestry():
    grounds(*ZONE_PARCELS["agroforestry"],"jade")
    # The agricultural and forest halves have separate recognizable silhouettes.
    paving(0,0,4,39)
    court_hall(-10,15.2,10.0,5.3,h=2.5)
    court_hall(10,15.2,10.0,5.3,h=2.5)
    for k,y in enumerate((-13.0,-3.0,7.0)):
        slab("terraced growing bed",-10.0,y,.08,15.2,8.1,.24,"dark_soil")
        slab("irrigation channel",-18.0,y,.09,.72,8.0,.20,"stone")
        slab("irrigation water",-18.0,y,.29,.49,7.9,.035,"water")
        for j in range(5):
            yy=y-3.1+j*1.55
            slab("raised cultivation row",-10,yy,.32,13.5,.8,.13,"terracotta")
            plants=[(-16.2+i*.82,yy,.57,.31,.27,.27+(.04*((i+j+k)%3))) for i in range(16)]
            ellipsoids("young spirit crops",plants,"plant_bright")
        for x in (-17.5,-2.5):
            cube("field retaining edge",(x,y,.28),(.24,8.2,.42),"stone",.04)
    for row in range(4):
        for col in range(4):
            x=5.5+col*4.05; y=-17.5+row*7.0
            pine(x,y,2.8+.35*((row+col)%3),600+row*4+col)
    paving(10.8,10.1,14,2.6)
    for y in (-15,-2,12): lantern_post(2.65,y)

def manufacturing():
    grounds(*ZONE_PARCELS["manufacturing"],"amber")
    paving(0,0,7,38)
    paving(0,0,34,7)
    # Workshop compounds have differentiated rooflines and visible craft props.
    for side in (-1,1):
        court_hall(side*11,12.0,12,7.6,h=3.0,upper=True)
        court_hall(side*11,-11.5,12,7.6,h=2.9)
    # Forge chimney and furnace, stationary model details rather than live VFX.
    for x in (-17,-12):
        polygon_cylinder("kiln masonry base",(x,-6.0,.18),1.10,1.55,"stone",12)
        polygon_cylinder("kiln copper collar",(x,-6.0,1.7),1.01,.16,"bronze",16)
        polygon_cylinder("tall furnace chimney",(x,-6.0,1.86),.48,2.8,"terracotta",12)
        polygon_cylinder("chimney cap",(x,-6.0,4.66),.64,.22,"bronze",12)
    for x in (8,13,18):
        polygon_cylinder("craft vessel base",(x,-6.3,.18),.78,.35,"stone",12)
        sphere("bronze cauldron",(x,-6.3,.94),.73,"bronze")
        polygon_cylinder("cauldron rim",(x,-6.3,1.38),.66,.17,"dark_gold",24)
    for side in (-1,1):
        for y in (-4.6,4.6):
            x=side*5.3
            lantern_post(x,y)
            slab("work counter",side*13,y,.18,4.6,1.1,.76,"wood")
    garden_trees([(-19,20,2.6),(19,20,2.6),(-19,-20,2.6),(19,-20,2.6)])

def mining():
    grounds(*ZONE_PARCELS["mining"],"slate")
    paving(0,-7,7,20)
    # A stepped quarry is geometry, not a pasted mountain background.
    for i,(w,d,z) in enumerate(((23,12,.18),(19,9,1.0),(15,6,1.80))):
        slab("cut quarry terrace",0,10.0+i*.8,z,w,d,.82,"rock")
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
        roof_tier(4.2,3.8,5.02,.85,x,4,.19)
        for j in range(8):
            xx=side*(6.8+j%4*2.6); yy=-1.6+(j//4)*2.3
            polygon_cylinder("angular mineral boulder",(xx,yy,.18),.68+.10*(j%3),.6+.18*(j%4),"ore" if j%3==0 else "rock",6)
        lantern_post(side*4.5,-8.0)
    garden_trees([(-18,14,3),(18,14,3)])

def logistics():
    grounds(*ZONE_PARCELS["logistics"],"plum")
    paving(0,-3,8,27)
    paving(0,-3,31,8)
    # Large granary-like silhouette, logistics halls and visible loading court.
    court_hall(0,10,15.2,7.8,h=3.5,upper=True)
    for side in (-1,1):
        court_hall(side*13,1.5,9.2,6.8,h=2.8)
        court_hall(side*13,-10.8,8.0,5.4,h=2.5)
        for j in range(3):
            for i in range(3):
                x=side*(6.3+i*1.42); y=-5.2+j*1.25
                slab("stacked cargo chest",x,y,.18,1.15,.92,.63+.18*(j%2),"wood")
                for u in (-.38,.38):
                    cube("cargo chest brass band",(x+u,y,.83),(.10,.96,.055),"bronze",.009)
        lantern_post(side*4.7,-13.5)
    garden_trees([(-18,14,3.0),(18,14,3.0),(-18,-15,2.8),(18,-15,2.8)])

ZONE_BUILDERS={
    "residence":residence,"cultivation":cultivation,"body_training":body_training,
    "agroforestry":agroforestry,"manufacturing":manufacturing,"mining":mining,
    "logistics":logistics,
}
