"""2D cinema motion lab; actual Mesa EGL GLSL rasterization, no runtime writes."""
import ctypes as C, os, sys, json, hashlib, subprocess, time
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import numpy as np
os.environ.setdefault('EGL_PLATFORM','surfaceless')
os.environ.setdefault('LIBGL_ALWAYS_SOFTWARE','1')
W,H,FPS,N=2560,1440,60,480
os.environ.setdefault('LP_NUM_THREADS','6')
P=Path(__file__).resolve().parent
E=C.CDLL('libEGL.so.1'); G=C.CDLL('libGL.so.1');i=C.c_int;p=C.c_void_p;u=C.c_uint;f=C.c_float

def bind(lib,name,restype,args):
 fn=getattr(lib,name);fn.restype=restype;fn.argtypes=args;return fn
for k,rt,at in [('eglGetDisplay',p,[p]),('eglInitialize',u,[p,C.POINTER(i),C.POINTER(i)]),('eglBindAPI',u,[u]),('eglChooseConfig',u,[p,C.POINTER(i),C.POINTER(p),i,C.POINTER(i)]),('eglCreatePbufferSurface',p,[p,p,C.POINTER(i)]),('eglCreateContext',p,[p,p,p,C.POINTER(i)]),('eglMakeCurrent',u,[p,p,p,p])]:bind(E,k,rt,at)
D=E.eglGetDisplay(None);a,b=i(),i();assert E.eglInitialize(D,C.byref(a),C.byref(b));assert E.eglBindAPI(0x30A2);cfg=p();n=i();attrs=(i*15)(0x3033,1,0x3040,8,0x3024,8,0x3023,8,0x3022,8,0x3021,8,0x3038);assert E.eglChooseConfig(D,attrs,C.byref(cfg),1,C.byref(n)) and n.value
s=E.eglCreatePbufferSurface(D,cfg,(i*5)(0x3057,W,0x3056,H,0x3038));ctx=E.eglCreateContext(D,cfg,None,(i*1)(0x3038));assert E.eglMakeCurrent(D,s,s,ctx)
for k,rt,at in [('glGetString',C.c_char_p,[u]),('glCreateShader',u,[u]),('glShaderSource',None,[u,i,C.POINTER(C.c_char_p),C.POINTER(i)]),('glCompileShader',None,[u]),('glGetShaderiv',None,[u,u,C.POINTER(i)]),('glGetShaderInfoLog',None,[u,i,C.POINTER(i),p]),('glCreateProgram',u,[]),('glAttachShader',None,[u,u]),('glLinkProgram',None,[u]),('glGetProgramiv',None,[u,u,C.POINTER(i)]),('glGetProgramInfoLog',None,[u,i,C.POINTER(i),p]),('glUseProgram',None,[u]),('glGetUniformLocation',i,[u,C.c_char_p]),('glUniform1f',None,[i,f]),('glUniform1i',None,[i,i]),('glUniform2f',None,[i,f,f]),('glViewport',None,[i,i,i,i]),('glBegin',None,[u]),('glVertex2f',None,[f,f]),('glEnd',None,[]),('glReadPixels',None,[i,i,i,i,u,u,p]),('glFinish',None,[]),('glGenTextures',None,[i,C.POINTER(u)]),('glBindTexture',None,[u,u]),('glTexParameteri',None,[u,u,i]),('glTexImage2D',None,[u,i,i,i,i,i,u,u,p])]:bind(G,k,rt,at)
info={k:G.glGetString(v).decode() for k,v in [('opengl',0x1F02),('renderer',0x1F01),('glsl',0x8B8C)]};print(info,flush=True)
def compile(stage,src):
 sid=G.glCreateShader(stage);bs=C.c_char_p(src.encode());G.glShaderSource(sid,1,C.byref(bs),None);G.glCompileShader(sid);ok=i();G.glGetShaderiv(sid,0x8B81,C.byref(ok))
 if not ok.value:
  buf=C.create_string_buffer(16000);G.glGetShaderInfoLog(sid,16000,None,buf);raise RuntimeError(buf.value.decode())
 return sid
from motion import *
from math import atan2,hypot
# The default pbuffer has an RGB format; this is a composited motion preview, not an RGBA atlas export.
for k,rt,at in [('glClearColor',None,[f,f,f,f]),('glClear',None,[u]),('glEnable',None,[u]),('glDisable',None,[u]),('glBlendFunc',None,[u,u]),('glTexCoord2f',None,[f,f]),('glUniform3f',None,[i,f,f,f]),('glPixelStorei',None,[u,i])]:bind(G,k,rt,at)
vs=compile(0x8B31,'#version 120\nvarying vec2 uv;void main(){gl_Position=gl_Vertex;uv=gl_MultiTexCoord0.xy;}');fs=compile(0x8B30,(P/'material.frag').read_text());prog=G.glCreateProgram();G.glAttachShader(prog,vs);G.glAttachShader(prog,fs);G.glLinkProgram(prog);ok=i();G.glGetProgramiv(prog,0x8B82,C.byref(ok));assert ok.value
G.glUseProgram(prog);loc={k:G.glGetUniformLocation(prog,k.encode()) for k in ['time','opacity','tint','mode','tex']};G.glUniform1i(loc['tex'],0);G.glViewport(0,0,W,H);G.glEnable(0x0BE2);G.glBlendFunc(1,0x0303)
def texture(path):
 im=Image.open(path).convert('RGBA'); a=np.ascontiguousarray(np.array(im));tid=u();G.glGenTextures(1,C.byref(tid));G.glBindTexture(0x0DE1,tid);G.glTexParameteri(0x0DE1,0x2801,0x2601);G.glTexParameteri(0x0DE1,0x2800,0x2601);G.glTexParameteri(0x0DE1,0x2802,0x812F);G.glTexParameteri(0x0DE1,0x2803,0x812F);G.glTexImage2D(0x0DE1,0,0x1908,im.width,im.height,0,0x1908,0x1401,a.ctypes.data_as(p));return tid
