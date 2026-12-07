#!/usr/bin/env python3
"""Headless Mesa/EGL GLSL texture renderer. No paid dependencies, no game binding."""
import ctypes as C, os
from pathlib import Path
from PIL import Image
import numpy as np
class Shader:
 def __init__(self, width=384, height=216):
  os.environ.setdefault('EGL_PLATFORM','surfaceless');self.w,self.h=width,height
  E=C.CDLL('libEGL.so.1');G=C.CDLL('libGL.so.1');self.E,self.G=E,G;i=C.c_int;p=C.c_void_p;u=C.c_uint;f=C.c_float
  def bind(lib,name,restype,args):
   fn=getattr(lib,name);fn.restype=restype;fn.argtypes=args;return fn
  for k,rt,at in [('eglGetDisplay',p,[p]),('eglInitialize',u,[p,C.POINTER(i),C.POINTER(i)]),('eglBindAPI',u,[u]),('eglChooseConfig',u,[p,C.POINTER(i),C.POINTER(p),i,C.POINTER(i)]),('eglCreatePbufferSurface',p,[p,p,C.POINTER(i)]),('eglCreateContext',p,[p,p,p,C.POINTER(i)]),('eglMakeCurrent',u,[p,p,p,p])]:bind(E,k,rt,at)
  D=E.eglGetDisplay(None);a,b=i(),i();assert E.eglInitialize(D,C.byref(a),C.byref(b));assert E.eglBindAPI(0x30A2);cfg=p();n=i();attrs=(i*13)(0x3033,1,0x3040,8,0x3024,8,0x3023,8,0x3022,8,0x3021,8,0x3038);assert E.eglChooseConfig(D,attrs,C.byref(cfg),1,C.byref(n)) and n.value
  s=E.eglCreatePbufferSurface(D,cfg,(i*5)(0x3057,width,0x3056,height,0x3038));c=E.eglCreateContext(D,cfg,None,(i*1)(0x3038));assert E.eglMakeCurrent(D,s,s,c);self.context=(D,s,c)
  for k,rt,at in [('glGetString',C.c_char_p,[u]),('glCreateShader',u,[u]),('glShaderSource',None,[u,i,C.POINTER(C.c_char_p),C.POINTER(i)]),('glCompileShader',None,[u]),('glGetShaderiv',None,[u,u,C.POINTER(i)]),('glGetShaderInfoLog',None,[u,i,C.POINTER(i),p]),('glCreateProgram',u,[]),('glAttachShader',None,[u,u]),('glLinkProgram',None,[u]),('glGetProgramiv',None,[u,u,C.POINTER(i)]),('glGetProgramInfoLog',None,[u,i,C.POINTER(i),p]),('glUseProgram',None,[u]),('glGetUniformLocation',i,[u,C.c_char_p]),('glUniform1f',None,[i,f]),('glUniform1i',None,[i,i]),('glUniform2f',None,[i,f,f]),('glViewport',None,[i,i,i,i]),('glBegin',None,[u]),('glVertex2f',None,[f,f]),('glEnd',None,[]),('glReadPixels',None,[i,i,i,i,u,u,p]),('glFinish',None,[])]:bind(G,k,rt,at)
  self.info={k:G.glGetString(v).decode() for k,v in [('opengl',0x1F02),('renderer',0x1F01),('glsl',0x8B8C)]}
  def compile(stage,src):
   sid=G.glCreateShader(stage);b=C.c_char_p(src.encode());G.glShaderSource(sid,1,C.byref(b),None);G.glCompileShader(sid);ok=i();G.glGetShaderiv(sid,0x8B81,C.byref(ok))
   if not ok.value:
    buf=C.create_string_buffer(10000);G.glGetShaderInfoLog(sid,10000,None,buf);raise RuntimeError(buf.value.decode())
   return sid
  vs=compile(0x8B31,'#version 120\nvoid main(){gl_Position=gl_Vertex;}');fs=compile(0x8B30,(Path(__file__).parent/'imperial_volume.frag').read_text());prog=G.glCreateProgram();G.glAttachShader(prog,vs);G.glAttachShader(prog,fs);G.glLinkProgram(prog);ok=i();G.glGetProgramiv(prog,0x8B82,C.byref(ok))
  if not ok.value:
   buf=C.create_string_buffer(10000);G.glGetProgramInfoLog(prog,10000,None,buf);raise RuntimeError(buf.value.decode())
  G.glUseProgram(prog);self.loc={k:G.glGetUniformLocation(prog,k.encode()) for k in ['u_res','u_time','u_kind']};G.glViewport(0,0,width,height);G.glUniform2f(self.loc['u_res'],width,height)
 def render(self,kind,t):
  G=self.G;G.glUniform1i(self.loc['u_kind'],kind);G.glUniform1f(self.loc['u_time'],t);G.glBegin(0x0007)
  for x,y in [(-1,-1),(1,-1),(1,1),(-1,1)]:G.glVertex2f(x,y)
  G.glEnd();G.glFinish();a=np.empty((self.h,self.w,4),np.uint8);G.glReadPixels(0,0,self.w,self.h,0x1908,0x1401,a.ctypes.data_as(C.c_void_p));a=np.ascontiguousarray(a[::-1]);a[a[:,:,3]==0]=0;return Image.fromarray(a,'RGBA')
if __name__=='__main__':
 s=Shader();print(s.info);s.render(2,1.82).save('/mnt/data/imperial_vfx/shader_fire_test.png')
