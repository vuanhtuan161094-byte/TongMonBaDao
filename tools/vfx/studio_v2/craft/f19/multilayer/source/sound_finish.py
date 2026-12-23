#!/usr/bin/env python3
"""F19 event-driven original SFX, no melodic chimes/music. Matches visual fixture clock."""
import argparse,wave
from pathlib import Path
import numpy as np
from scipy.signal import butter,sosfilt
p=argparse.ArgumentParser();p.add_argument('output',type=Path);p.add_argument('--groups',type=int,choices=[3,5],default=5);p.add_argument('--terminal',action='store_true');a=p.parse_args()
SR=48000;duration=10.6 if a.groups==5 else 7.8;N=round(SR*duration);rng=np.random.default_rng(1919);mix=np.zeros((N,2));starts=[2.66,3.68,4.55,5.84,6.56];hits=[3.36,4.17,5.51,6.36,7.45];shifts=[[0,.07,.13,.038],[.025,0,.048,.081],[.12,.03,0,.075],[.04,0,.064,.023],[0,.10,.055,.14]]
def clock(d):return np.arange(round(SR*d))/SR
def add(s,x,pan=0):
 i=round(s*SR);k=max(0,min(len(x),N-i));mix[i:i+k]+=x[:k,None]*np.sqrt([(1-pan)/2,(1+pan)/2])
def noise(t,lo,hi):
 x=sosfilt(butter(2,[lo,hi],fs=SR,btype='bandpass',output='sos'),rng.normal(size=len(t)));return x/(np.std(x)+1e-9)
def sweep(s,d,v,lo,hi,pan):
 t=clock(d);u=t/d;env=np.sin(np.pi*u)**1.8*(.38+.62*u);add(s,noise(t,lo,hi)*env*v,pan)
def snap(s,d,v,lo,hi,pan):
 t=clock(d);env=(1-np.exp(-t*650))*np.exp(-t*7/d);add(s,noise(t,lo,hi)*v*env,pan)
def impact(s,g,final=False):
 d=1.32 if final else [.49,.43,.76,.42,.55][g];t=clock(d);pan=.28;v=.64 if final else [.28,.34,.43,.29,.33][g]
 env=(1-np.exp(-t*320))*np.exp(-t*5.0/d)
 low=[88,105,52,125,75][g] if not final else 43
 thump=np.sin(2*np.pi*np.cumsum(low+95*np.exp(-t*32))/SR)*np.exp(-t*11/d)*(1-np.exp(-t*500))
 x=v*(thump*.82+noise(t,95,900)*env*.65+noise(t,1450,8500)*env**2*.38)
 if final or g==2:x+=noise(t,35,160)*env*.30
 add(s,x,pan);snap(s+.025,d*.48,v*.36,2300,9700,pan)
 if final or g==2:sweep(s+.08,d*.7,v*.23,70,540,.28)
sweep(.05,.79,.12,100,980,-.4);sweep(.72,1.35,.085,470,3700,-.38);snap(.63,.22,.07,1750,7200,-.35);snap(1.83,.26,.05,1150,8200,-.37)
for g in range(a.groups):
 s=starts[g];h=hits[g];sweep(s-.23,.23,.045,900,5700,-.37)
 for j,off in enumerate(shifts[g]):sweep(s+off,max(.10,h-s-off),.065+g*.007,[260,520,160,880,350][g],[2600,4900,2100,6800,3800][g],-.35+j*.18)
 impact(h,g)
if a.terminal and a.groups==5:
 sweep(7.57,.76,.18,130,2100,.21);impact(8.34,0,True);sweep(8.62,.55,.07,350,2400,-.1)
else:sweep(hits[a.groups-1]+.43,.59,.07,350,2400,-.1)
mix=np.tanh(mix*.90)*.93;mix*=np.minimum(1,(N-np.arange(N))/(SR*.15))[:,None]
with wave.open(str(a.output),'wb') as f:f.setparams((2,2,SR,0,'NONE',''));f.writeframes((mix*32767).astype('<i2').tobytes())
