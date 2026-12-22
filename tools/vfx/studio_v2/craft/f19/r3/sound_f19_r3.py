#!/usr/bin/env python3
"""Original audio cue synthesis for F19's visual storyboard, no music or gameplay change."""
import argparse,wave
from pathlib import Path
import numpy as np
from scipy.signal import butter,sosfilt
SR=48000;N=round(SR*10.6);rng=np.random.default_rng(1902);mix=np.zeros((N,2))
def clock(d):return np.arange(round(SR*d))/SR
def add(s,x,p=0):
 i=round(s*SR);k=max(0,min(len(x),N-i));mix[i:i+k]+=x[:k,None]*np.sqrt([(1-p)/2,(1+p)/2])
def tone(t,f):return np.sin(2*np.pi*np.cumsum(np.broadcast_to(f,t.shape))/SR)
def noise(t,lo,hi):
 x=sosfilt(butter(3,[lo,hi],fs=SR,btype='bandpass',output='sos'),rng.normal(size=len(t)));return x/(np.std(x)+1e-9)
def chime(s,h,v,d=.65,p=0):
 t=clock(d);x=np.zeros_like(t)
 for k,m in [(1,1),(2.003,.39),(3.13,.12),(4.43,.07)]:x+=m*tone(t,h*k*(1+.018*np.exp(-60*t)))*np.exp(-(4.2+.7*k)*t/d)
 add(s,v*x*(1-np.exp(-250*t)),p)
def sweep(s,d,v,lo,hi,p=0):
 t=clock(d);add(s,noise(t,lo,hi)*np.maximum(0,np.sin(np.pi*t/d))**2.4*v,p)
def strike(s,f,v,p,d=.57,final=False):
 t=clock(d);env=(1-np.exp(-500*t))*np.exp(-4.3*t/d);x=tone(t,f+120*np.exp(-30*t))*env*v
 x+=noise(t,95,850)*env*v*.45+noise(t,900,6100)*env**3*v*.27
 if final:x+=noise(t,45,200)*env*.28
 add(s,x,p)
sweep(.07,.8,.11,90,850,-.38);chime(.45,392,.13,1.25,-.35);chime(.84,587,.14,1.1,-.37);chime(1.4,493.88,.085,1.1,-.35);chime(2.18,783.99,.11,1.25,-.35)
for g,h in enumerate([523.25,659.25,392,783.99,587.33]):
 s=2.8+.95*g;c=s+.8;chime(s-.07,h,.075,.66,-.35)
 for j in range(4):sweep(s+.045*j,.69-.045*j,.055+g*.004,200+g*45,1800+g*330,-.3+j*.25)
 strike(c,[89,76,49,112,70][g],.30 if g!=2 else .47,.26,.66 if g==2 else .53);chime(c+.025,h*1.5,.085,.73,.3)
for g in range(5):sweep(7.56+g*.06,.73-g*.04,.12,180,2450,-.45+g*.23)
strike(8.34,39,.87,.27,1.35,True);chime(8.38,293.66,.17,1.65,.18);sweep(8.60,.54,.085,420,2400,-.1);chime(9.15,523.25,.075,.68,-.38)
mix=np.tanh(mix*.83)*.91;mix*=np.minimum(1,(N-np.arange(N))/(SR*.15))[:,None]
p=argparse.ArgumentParser();p.add_argument('output',type=Path);a=p.parse_args()
with wave.open(str(a.output),'wb') as f:f.setparams((2,2,SR,0,'NONE',''));f.writeframes((mix*32767).astype('<i2').tobytes())
