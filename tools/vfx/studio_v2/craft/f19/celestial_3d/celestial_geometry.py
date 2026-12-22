"""Original 3D authoring: lofted faceted blade, swept filigree and sculpted petal surfaces.
Units are normalized, Z up; meshes independent. No reference pixel or JX geometry copied.
"""
import math
from math import sin,cos,pi,sqrt
MATERIALS={
 'silver':((.73,.85,.92,1),.85,.20), 'gold':((.79,.59,.31,1),.82,.22),
 'grip':((.23,.37,.43,1),.30,.38), 'glass':((.25,.63,.85,.42),.10,.12),
 'core':((.57,.89,1,.78),.18,.17), 'pearl':((.87,.96,1,1),.48,.21),
 'silk':((.48,.75,.86,.70),.12,.40)}

def build(kind='sword'):
    parts=[]
    def mesh(name,v,f,mat): parts.append(dict(name=name,vertices=v,faces=f,material=mat))
    def loft(name,sections,mat):
        # Five longitudinal ridges per face, true edge and bevel. sections: z,width,thickness,center
        v=[]
        for z,w,d,c in sections:
            v.extend([(c+x*w,y*d,z) for x,y in [(-1,0),(-.73,-.63),(0,-1),(.73,-.63),(1,0),(.73,.63),(0,1),(-.73,.63)]])
        f=[tuple(reversed(range(8)))]
        for j in range(len(sections)-1):
            for k in range(8):f.append((j*8+k,j*8+(k+1)%8,(j+1)*8+(k+1)%8,(j+1)*8+k))
        f.append(tuple(range((len(sections)-1)*8,len(sections)*8)))
        mesh(name,v,f,mat)
    def sweep(name,points,radii,mat,n=8):
        v=[]; f=[]
        for i,(x,y,z) in enumerate(points):
            p=points[max(0,i-1)];q=points[min(len(points)-1,i+1)];dx,dy,dz=[q[j]-p[j] for j in range(3)];l=sqrt(dx*dx+dz*dz) or 1
            # frame normal in blade plane; thickness in Y
            for k in range(n):
                a=2*pi*k/n;r=radii[i];v.append((x+dz/l*r*cos(a),y+r*sin(a),z-dx/l*r*cos(a)))
        for i in range(len(points)-1):
            for k in range(n):f.append((i*n+k,i*n+(k+1)%n,(i+1)*n+(k+1)%n,(i+1)*n+k))
        f.extend([tuple(reversed(range(n))),tuple(range((len(points)-1)*n,len(points)*n))]);mesh(name,v,f,mat)
    def leaf(name,base,tip,bend,width,depth,mat):
        # Sculpted lenticular curved petal, split ridge with tapered thickness, not flat card.
        v=[]; f=[]; N=24; dx=tip[0]-base[0];dz=tip[2]-base[2];l=sqrt(dx*dx+dz*dz) or 1;nx,nz=dz/l,-dx/l
        for i in range(N+1):
            t=i/N; s=max(.004,sin(pi*t)**.78); x=base[0]+dx*t+nx*bend*sin(pi*t);z=base[2]+dz*t+nz*bend*sin(pi*t);y=base[1]+(tip[1]-base[1])*t
            for a in [0,pi/2,pi,3*pi/2]:v.append((x+nx*width*s*cos(a),y+depth*s*sin(a),z+nz*width*s*cos(a)))
        for i in range(N):
            for k in range(4):f.append((4*i+k,4*i+(k+1)%4,4*(i+1)+(k+1)%4,4*(i+1)+k))
        f.extend([(3,2,1,0),tuple(range(4*N,4*N+4))]);mesh(name,v,f,mat)
    def curl(name,x,y,z,rx,rz,phase,mat,r=.012,turns=1.0):
        pts=[];rs=[]
        for i in range(49):
            t=i/48;a=phase+2*pi*t*turns;d=1-.65*t;pts.append((x+rx*d*cos(a),y,z+rz*d*sin(a)));rs.append(r*(.30+.70*sin(pi*(.12+.8*t))))
        sweep(name,pts,rs,mat)
    def jewel(name,x,y,z,w,h,d,mat):
        # custom 10-face crown/pavilion cut
        v=[(x,y-d,z+h),(x,y-d,z-h)]
        for j in range(6):a=2*pi*j/6;v.append((x+w*cos(a),y,z+h*.63*sin(a)))
        f=[]
        for j in range(6):f.extend([(0,2+j,2+(j+1)%6),(1,2+(j+1)%6,2+j)])
        mesh(name,v,f,mat)
    if kind=='sword':
        # Tip at z=0, guard z=3.65, grip z=4.45; narrow tapered crystalline blade.
        sections=[(0,.002,.002,0),(.16,.064,.024,0),(.60,.095,.038,0),(1.65,.112,.046,0),(2.65,.127,.054,0),(3.16,.165,.070,0),(3.47,.215,.083,0),(3.65,.128,.062,0)]
        loft('Blade_crystal_facets',sections,'glass')
        loft('Blade_inner_ridge',[(z+.012,w*.22,d*1.02,c) for z,w,d,c in sections],'core')
        for side in [-1,1]:
            sweep('Edge_silver_'+str(side),[(side*w*.985,0,z) for z,w,d,c in sections],[.002,.009,.013,.014,.015,.016,.017,.013],'silver',6)
            for j in range(7):
                z=.62+j*.40; curl('Inlay_%s_%d'%(side,j),side*.040,-.048,z,.044,.16,side*pi*.5,'gold',.007,.72)
            for j,(dx,dz) in enumerate([( .44,.12),(.58,.44),(.38,.69),(.18,.40),(.30,-.34)]):
                leaf('Lotus_guard_%s_%d'%(side,j),(side*.035,-.01,3.57),(side*dx,.035*(-1)**j,3.57+dz),side*(.10+.018*j),.10 if j<3 else .060,.041,'silver' if j%2==0 else 'pearl')
                leaf('Glass_guard_%s_%d'%(side,j),(side*.045,-.054,3.59),(side*dx*.83,-.055,3.57+dz*.86),side*.065,.043,.024,'glass')
            curl('Guard_scroll_'+str(side),side*.22,-.10,3.75,.20,.19,side*pi*.3,'gold',.015,1.15)
            leaf('Pommel_leaf_'+str(side),(0,0,4.44),(side*.16,0,4.62),side*.035,.062,.037,'silver')
        jewel('Guard_crystal',0,-.12,3.65,.12,.17,.12,'core')
        loft('Grip_core',[(3.65,.10,.085,0),(3.78,.082,.076,0),(4.20,.079,.075,0),(4.38,.092,.085,0),(4.45,.065,.067,0)],'grip')
        for j in range(12):
            z=3.79+j*.047;pts=[(.086*cos(2*pi*i/32),.080*sin(2*pi*i/32),z+.046*i/32) for i in range(33)];sweep('Grip_wrap_%02d'%j,pts,[.011]*33,'silver',6)
        jewel('Pommel_crystal',0,0,4.53,.075,.14,.06,'core')
        # Fine tassel: two independent sculpted silk strips with flowing profiles.
        sweep('Tassel_chain',[(.07+.25*sin(pi*i/32),-.05,4.54-.82*i/32) for i in range(33)],[.012]*33,'gold',6)
        jewel('Tassel_jewel',.29,-.05,4.10,.048,.07,.06,'glass')
        for j in range(3):leaf('Silk_tassel_%d'%j,(.23+j*.022,-.06,4.0),(.35+j*.08,-.05,3.0-j*.10),.16,.028,.006,'silk')
    else:
        # Closed shell is sculpted around central spine, front/back have depth. Separate articulation pieces.
        loft('Spine_crystal',[(0,.006,.006,0),(.25,.20,.10,0),(.6,.31,.17,0),(1.7,.28,.18,0),(2.65,.38,.19,0),(3.55,.24,.13,0),(3.92,.005,.005,0)],'glass')
        for side in [-1,1]:
            for j,(z,rz,rx) in enumerate([(.47,.45,.20),(1.3,.53,.26),(2.1,.58,.32),(2.9,.55,.27)]):
                leaf('Wing_%s_%d'%(side,j),(side*.02,-.05,z-.35),(side*rx*1.8,.02,z+rz),side*.18,.19,.075,'glass')
                curl('Case_scroll_%s_%d'%(side,j),side*.17,-.20,z,rx,rz,.5*side*pi,'gold',.017,.95)
            leaf('Crown_'+str(side),(0,0,3.12),(side*.39,.02,3.94),side*.22,.12,.072,'silver')
            leaf('Lower_fin_'+str(side),(0,0,.18),(side*.55,.04,1.0),side*.18,.15,.067,'silver')
            sweep('Case_rim_'+str(side),[(side*w,0,z) for z,w in [(0,.006),(.25,.20),(.6,.31),(1.7,.28),(2.65,.38),(3.55,.24),(3.92,.005)]],[.010,.025,.027,.024,.025,.022,.009],'silver')
        jewel('Case_heart',0,-.24,1.85,.25,.33,.18,'core')
        for j in range(3):curl('Heart_halo_'+str(j),0,-.22-j*.025,1.85,.28+j*.06,.36+j*.06,j*1.1,'gold',.016,.99)
    return parts
