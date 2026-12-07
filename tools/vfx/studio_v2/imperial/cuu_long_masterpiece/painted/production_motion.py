"""Wide-stage film choreography. 2D isometric ground, visual height only."""
import numpy as np
from math import sin,cos,pi
CAST=np.array([155.,574.]); FOCUS=np.array([638.,322.]); END=np.array([1110.,270.]); START=CAST+[32,-53]
AXIS=(END-START)/np.linalg.norm(END-START);NORMAL=np.array([-AXIS[1],AXIS[0]])
def clamp(x):return max(0.,min(1.,x))
def ease(a,b,t):
 u=clamp((t-a)/(b-a));return u*u*(3-2*u)
def bez(a,b,c,d,u):return (1-u)**3*a+3*(1-u)**2*u*b+3*(1-u)*u*u*c+u**3*d
def project(x,y,z=0.):return np.array([25*(x-y),13*(x+y)-z])
def birth(j):return .48+j*.115
def orbit(j,t):
 tier=j//3;slot=j%3;theta=2*pi*slot/3+t*(1.23+.075*tier)+tier*.78
 r=7.1+1.75*tier; center=START+(FOCUS-START)*(.66+.34*ease(.7,3.2,t))+[0,38]
 return center+project(r*cos(theta),r*sin(theta),30+37*tier+13*sin(theta+.4))
def pos(j,t):
 b=birth(j)
 if t<=b:return START.copy()
 if t<3.2:
  u=ease(b,b+.92,t);return START*(1-u)+orbit(j,t)*u
 a=orbit(j,3.2);v=(orbit(j,3.201)-orbit(j,3.199))/.002
 dst=FOCUS+NORMAL*((j-4)*7)+AXIS*(-abs(j-4)*11)
 if j==8:dst=FOCUS.copy()
 if t<4.8:return bez(a,a+v*.20,dst-AXIS*(100+12*(j//3))+NORMAL*((-1 if j%2 else 1)*(48+15*(j//3))),dst,ease(3.2,4.8,t))
 if t<5.3:return dst-AXIS*22*ease(4.8,5.25,t)
 return dst-AXIS*22+(END-dst+AXIS*22)*ease(5.3,6.05,t)
def visible(j,t):return ease(birth(j),birth(j)+.5,t)*(1-ease(4.20,5.05,t) if j!=8 else 1-ease(6.2,7.65,t))
def points(j,t):
 span=.92+.13*(j//3)
 if j==8:span+=1.5*ease(4.7,5.9,t)
 ts=np.linspace(max(birth(j),t-span),max(birth(j)+1e-5,t),64)
 p=np.array([pos(j,float(q)) for q in ts]);head=pos(j,t)
 if j==8 and t>=4.55:
  a=np.linspace(0,1,64);tail=START+AXIS*35
  q=tail[None,:]+(head-tail)[None,:]*a[:,None]+NORMAL[None,:]*np.sin(a[:,None]*pi*2.2-t*4.4)*np.sin(a[:,None]*pi)*(45+10*sin(t*3))
  blend=ease(4.55,4.86,t);p=p*(1-blend)+q*blend
 return p
