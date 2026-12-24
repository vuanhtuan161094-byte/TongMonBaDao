"""Reshape the donor T bind, preserving vertex order, to match asymmetric R4 limb lengths."""
import numpy as np,json
from pathlib import Path
B,F=json.load(open('ref.json'))
T={k:np.array(v) for k,v in json.load(open('marks.json')).items()}
C=-.057
def smooth(x):
    a=np.clip(x,0,1)
    return a*a*(3-2*a)
def warp(v):
    x,y,z=v.T
    X=x*np.interp(z,[0,.80,.945,1.105,1.22,1.39,1.515,1.64,1.83],[.70,.75,.84,.64,.635,.67,.72,.78,.79])
    Y=y*np.interp(z,[0,.95,1.1,1.42,1.58,1.75],[.66,.77,.65,.60,.63,.75])+np.interp(z,[0,.95,1.2,1.4,1.55,1.7],[-.097,-.097,-.078,-.086,-.091,-.091])
    Z=np.interp(z,[-.003,.135,.531,.953,1.076,1.268,1.4,1.495,1.564,1.655,1.84],[0,.096,.432,.837,.937,1.09,1.205,1.289,1.349,1.422,1.577])
    P=np.stack([X+C,Y,Z],1)
    for side,sg in [('Left',1),('Right',-1)]:
        arm,elbow,wrist,hip,knee,ankle=[T[side+n] for n in ['Arm','ForeArm','Hand','UpLeg','Leg','Foot']]
        L1,L2,L3,L4=[np.linalg.norm(u-w) for u,w in [(arm,elbow),(elbow,wrist),(hip,knee),(knee,ankle)]]
        a=sg*x
        radial=np.interp(a,[0,.18,.3,.48,.65,.75,1.0],[.61,.63,.64,.632,.62,.625,.633])
        span=np.interp(a,[0,.177,.48,.75,1.0],[-.13,0,L1,L1+L2,L1+L2+.16])
        A=arm+np.stack([span*sg,(y-.097)*radial,(z-1.495)*radial],1)
        blend=smooth((a-.086)/.145)*smooth((z-1.325)/.113)
        P=P+(A-P)*blend[:,None]
        # Fit a neutral foot stance. Match the close, staggered reference stance in a separate pose.
        level=np.interp(z,[-.003,.135,.531,.953,1.18],[0,.095,.095+L4,.095+L4+L3,1.033])
        x0=np.interp(z,[0,.135,.531,.953],[.171,.171,.142,.09])
        xpos=np.interp(z,[0,.135,.531,.953],[.098,.098,.083,.060])
        ypos=np.interp(z,[0,.135,.531,.953],[-.048,-.048,-.102,hip[1]])
        depth=np.interp(z,[0,.135,.531,.953],[.081,.081,.018,.005])
        scale=np.interp(z,[0,.135,.37,.531,.77,.953],[.715,.73,.7,.685,.663,.75])
        leg=np.stack([C+sg*(xpos+(a-x0)*scale),ypos+(y-depth)*scale,level],1)
        alpha=(1-smooth((z-.75)/.22))*smooth(a/.045)
        P+=(leg-P)*alpha[:,None]
    return P
J=dict(zip(B,warp(np.array([q[0] for q in B.values()]))))
J['Root']=np.array([C,-.085,0])
J['Hips']=np.array([C,-.0945,.837])
for side,sg in [('Left',1),('Right',-1)]:
    arm,fore,wrist,hip,knee,ankle=[T[side+n] for n in ['Arm','ForeArm','Hand','UpLeg','Leg','Foot']]
    J[side+'Shoulder']=np.array([C+.022*sg,-.092,1.293])
    J[side+'Arm']=arm
    J[side+'ForeArm']=arm+[sg*np.linalg.norm(fore-arm),0,0]
    J[side+'Hand']=J[side+'ForeArm']+[sg*np.linalg.norm(wrist-fore),0,0]
    for k in ['Arm','ForeArm']:
        nxt={'Arm':'ForeArm','ForeArm':'Hand'}[k]
        J[side+k+'Roll']=.5*(J[side+k]+J[side+nxt])
    J[side+'UpLeg']=hip
    for k,n in [('UpLeg','Leg'),('Leg','Foot')]:
        a=J[side+k];p=J[side+n]
        J[side+n]=a+(p-a)/np.linalg.norm(p-a)*np.linalg.norm(T[side+n]-T[side+k])
        J[side+k+"Roll"]=.5*(a+J[side+n])
# Refit the toe joint along the donor's ball-of-foot direction. The body
# shoe volume is constructed around this new rest position, not the old boot.
for side in ['Left','Right']:
    base=J[side+'Foot']
    u=J[side+'ToeBase']-base
    J[side+'ToeBase']=base+u/np.linalg.norm(u)*np.linalg.norm(T[side+'ToeBase']-T[side+'Foot'])
    hand=J[side+'Hand']
    for k in J:
        if k.startswith(side+'Hand') and k!=side:
            J[k][1]=hand[1]+(J[k][1]-hand[1])*1.19
Path('rig.json').write_text(json.dumps({k:[list(p),B[k][1]] for k,p in J.items()},indent=1))
