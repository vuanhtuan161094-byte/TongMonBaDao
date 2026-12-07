"""Cuu Long cinematic motion study. 2D projected coordinates, not game events."""
import numpy as np
from math import pi,sin,cos
DURATION=8.0
CAST=np.array([225.,546.]); FOCUS=np.array([600.,330.]); END=np.array([1110.,235.])
AXIS=(END-CAST)/np.linalg.norm(END-CAST); NORMAL=np.array([-AXIS[1],AXIS[0]])
def clamp(x): return min(1.,max(0.,x))
def ease(a,b,t):
    u=clamp((t-a)/(b-a)); return u*u*(3.-2.*u)
def bez(a,b,c,d,u): return (1-u)**3*a+3*(1-u)**2*u*b+3*(1-u)*u*u*c+u**3*d
def project(x,y,z=0.): return np.array([25*(x-y),13*(x+y)-z])
def orbit(j,t):
    tier=j//3; slot=j%3
    theta=2*pi*slot/3+t*(1.40+0.14*tier)+tier*.62
    # Elliptical ground-plane orbit from exact 25:13 projected axes, with visual altitude.
    r=5.35+1.50*tier
    centre=CAST+(FOCUS-CAST)*(.38+.56*ease(.65,3.2,t))+np.array([0.,-28.])
    return centre+project(r*cos(theta),r*sin(theta),38+24*tier+15*sin(theta+.6))
def birth(j): return .52+.105*j
def position(j,t):
    start=birth(j)
    if t<=start: return CAST+np.array([0.,-42.])
    if t<3.2:
        u=ease(start,start+.8,t)
        return (CAST+np.array([0.,-42.]))*(1-u)+orbit(j,t)*u
    tier=j//3; slot=j%3; sign=-1 if j%2 else 1
    a=orbit(j,3.2); tangent=(orbit(j,3.201)-orbit(j,3.199))/.002
    # Each group exits tangentially, then approaches one focus through separated lanes.
    dst=FOCUS+NORMAL*((j-4)*5.5)+AXIS*(-abs(j-4)*10)
    if j==8: dst=FOCUS.copy()
    if t<4.8:
        return bez(a,a+tangent*.27,dst-AXIS*(95+12*tier)+NORMAL*(sign*(35+10*tier)),dst,ease(3.2,4.8,t))
    if t<5.3: return dst+AXIS*(-18*ease(4.8,5.25,t))
    if j==8: return FOCUS-AXIS*18+(END-FOCUS+AXIS*18)*ease(5.3,6.03,t)
    return dst+(END-dst)*ease(5.3,5.95,t)
def visibility(j,t):
    base=ease(birth(j),birth(j)+.45,t)
    if j!=8:return base*(1-ease(4.32,5.14,t))
    return base*(1-ease(6.22,7.60,t))
def width(j,t):
    if j==8:return 23+24*ease(3.75,4.95,t)+21*ease(5.3,5.7,t)
    return 14.5+1.6*(j//3)
def head_width(j,t):
    return (94+67*ease(3.75,4.95,t)+65*ease(5.3,5.72,t)) if j==8 else 76+5*(j//3)
def trail_points(j,t,n=44):
    span=.74+.16*(j//3)
    if j==8:span=.95+1.05*ease(4.9,5.75,t)
    ts=np.linspace(max(birth(j),t-span),max(birth(j)+.00001,t),n)
    p=np.array([position(j,float(q)) for q in ts])
    # At release the whole authored line illuminates immediately; the long dragon body is visual expansion only.
    if j==8 and t>=5.3:
        u=ease(5.3,5.86,t); a=np.linspace(0.,1.,n); head=position(j,t)
        tail=CAST+AXIS*28+np.array([0.,-43.]); q=tail[None,:]+(head-tail)[None,:]*a[:,None]
        q+=NORMAL[None,:]*(sin(pi*clamp(u))*5+22)*np.sin(a[:,None]*2.4*pi-t*5)*np.sin(pi*a[:,None]); p=p*(1-u)+q*u
    return p
