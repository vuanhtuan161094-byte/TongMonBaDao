"""Same-rig native equipment swap; reuses the validated MU renderer."""
import math, json, subprocess
import numpy as np
from PIL import Image,ImageDraw
import imageio_ffmpeg
from mu_native_review import GLB,parts,evalparts,scene,label,OUT,META,W,H

def main():
    master=GLB("Player/player.glb")
    sword=GLB("Item/Sword19.glb"); sw=parts(sword)
    sets={}
    for i in (47,52,54):
        ps=[]
        for slot in ("Helm","Armor","Pant","Glove","Boot"):
            g=GLB(f"Player/{slot}Male{i}.glb")
            # OpenMU links skin indices to parent rig. Assert that every
            # weighted index (not merely a similar bone name) agrees.
            for s in g.j["skins"]:
                ms=master.j["skins"][0]["joints"]
                for j,ni in enumerate(s["joints"]):
                    if j==0:continue
                    assert g.nodes[ni]["name"]==master.nodes[ms[j]]["name"],(g.path,j)
                    p=g.parent.get(ni)
                    mp=master.parent.get(ms[j])
                    if p is not None and p!=s["joints"][0]:
                        assert g.nodes[p]["name"]==master.nodes[mp]["name"],(g.path,j,"parent")
            ps+=parts(g,master)
        sets[i]=ps
        META["sets"][str(i)]={"slots":5,"triangles":sum(len(a[3]) for a in ps)}
    clips=[(4,"SWORD IDLE",.26),(26,"SWORD RUN",.34),(39,"SWORD ATTACK",.25)]
    theta=math.radians(30);el=math.radians(12)
    cam=np.array([math.sin(theta)*math.cos(el),-math.cos(theta)*math.cos(el),math.sin(el)])
    right=np.array([math.cos(theta),math.sin(theta),0]);up=np.cross(right,cam)
    if up[2]<0:up=-up
    bounds=[]
    for act,name,speed in clips:
        dur,chs=master.action(act)
        dt=min(float(t[1]-t[0]) for _,_,t,_,_ in chs if len(t)>1)
        META["clips"][str(act)]={"name":name,"duration":dur,"ratio":speed*25*dt}
        for t in np.linspace(0,dur,24):
            M=master.pose(act,float(t))
            SM=np.einsum("ij,njk->nik",M[master.names["bone_33_knife_gdf"]],sword.pose())
            allv=np.concatenate([v for ps in sets.values() for v,*_ in evalparts(ps,M)]+[v for v,*_ in evalparts(sw,SM)])
            bounds.append(np.column_stack((allv@right,allv@up)))
    b=np.concatenate(bounds);lo=b.min(0);hi=b.max(0)
    scale=min(1080/(hi[0]-lo[0]),540/(hi[1]-lo[1]))
    center=(640-(lo[0]+hi[0])*.5*scale,380+(lo[1]+hi[1])*.5*scale)
    exe=imageio_ffmpeg.get_ffmpeg_exe()
    path=OUT/"MU_shared_skeleton_equipment_swap.mp4"
    p=subprocess.Popen([exe,"-y","-loglevel","error","-f","rawvideo","-pix_fmt","rgb24","-s",f"{W}x{H}","-r","30","-i","-","-an","-c:v","libx264","-preset","fast","-crf","16","-pix_fmt","yuv420p","-movflags","+faststart",str(path)],stdin=subprocess.PIPE)
    schedule=[]; frame=0; sheet=Image.new("RGB",(1536,720),(17,23,31))
    for j,(i,ps) in enumerate(sets.items()):
        im=scene(master,ps,sword,sw,4,0.18*master.action(4)[0],30,scale,(256,center[1]),(512,720))
        label(im,f"SET {i}","Same pose | same skeleton");sheet.paste(im,(j*512,0))
    sheet.save(OUT/"MU_same_pose_three_sets.png")
    try:
        for act,name,speed in clips:
            m=META["clips"][str(act)];dur=m["duration"];ratio=m["ratio"]
            # One continuous action clock, equipment changes at arbitrary
            # times, not at the animation cycle boundary.
            n=max(135,math.ceil(dur/ratio*30*3))
            prev=None
            for k in range(n):
                i=(47,52,54)[min(2,(k*3)//n)]
                t=(k*ratio/30)%dur
                if i!=prev:
                    schedule.append({"frame":frame,"action":act,"set":i,"clip_time":t,"clock_reset":False})
                    prev=i
                im=scene(master,sets[i],sword,sw,act,t,30,scale,center)
                label(im,f"MU | {name} | SET {i}",f"One skeleton / continuous action clock   |   {k/30:.2f} s")
                p.stdin.write(np.asarray(im).tobytes());frame+=1
    finally:p.stdin.close()
    assert p.wait()==0
    subprocess.run([exe,"-v","error","-i",str(path),"-f","null","-"],check=True)
    META.update({"frames":frame,"fps":30,"equipment_switches":schedule,"skeleton_instances":1,"source_joint_count":len(master.j["skins"][0]["joints"]),"source_action_count":len(master.j["animations"]),"scope":"offline source renderer; not original MU client"})
    (OUT/"mu_swap_receipt.json").write_text(json.dumps(META,indent=2))
if __name__=="__main__":main()
