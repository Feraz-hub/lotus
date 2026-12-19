"""Render print frames or the portrait film using the live page's GLSL choreography."""
from pathlib import Path
import sys, time, subprocess, os
import numpy as np
from PIL import Image, ImageDraw, ImageFont
import moderngl as gl
import imageio_ffmpeg as ff

ROOT=Path(__file__).resolve().parents[1]
os.chdir(ROOT)
WORK=ROOT/'.work'
ASSETS=ROOT/'assets'
sources={}
for x in Path('lotus.glsl').read_text(encoding='utf8').split('// :: ')[1:]:
    name,source=x.split('\n',1)
    sources[name.strip()]=source
def src(name):
    return '#version 330 core\n'+sources['shared']+sources[name]

class Renderer:
    def __init__(self,width):
        height=width*4//5
        self.dims=(width,height)
        self.ctx=c=gl.create_standalone_context()
        c.enable(gl.PROGRAM_POINT_SIZE)
        self.scene=c.texture(self.dims,4)
        self.scene.repeat_x=False
        self.scene.repeat_y=False
        self.frame=c.framebuffer(self.scene,c.depth_renderbuffer(self.dims))
        self.output=c.simple_framebuffer(self.dims,components=4)
        self.programs=[]
        for name in ['flower','screen','dust']:
            prog=c.program(vertex_shader=src(name+'Vertex'),fragment_shader=src(name+'Fragment'))
            if 'resolution' in prog: prog['resolution'].value=self.dims
            self.programs.append(prog)
        flower,screen,dust=self.programs
        self.textures=[]
        for unit,key in enumerate(['words','wing'],1):
            im=Image.open(ASSETS/(key+'.png'))
            tex=c.texture(im.size,len(im.getbands()),im.tobytes())
            tex.build_mipmaps()
            tex.repeat_x=False
            tex.repeat_y=False
            self.textures.append(tex)
            screen[key].value=unit
        self.meshes=[]
        for cols in [37,11]:
            indices=[]
            for y in range(cols-1):
                for x in range(cols-1):
                    k=y*cols+x
                    indices.extend([k,k+1,k+cols,k+cols,k+1,k+cols+1])
            index=c.buffer(np.array(indices,'u2').tobytes())
            self.meshes.append(c.vertex_array(flower,[],index_buffer=index,index_element_size=2))
        self.screen=c.vertex_array(screen,[])
        self.points=c.vertex_array(dust,[])
    def draw(self,t):
        c=self.ctx
        flower,screen,dust=self.programs
        for p in self.programs:p['playhead'].value=t
        self.frame.use()
        self.frame.clear()
        c.enable_only(gl.DEPTH_TEST|gl.PROGRAM_POINT_SIZE)
        for j,n in enumerate([10,9,8,7,164,1]):
            flower['part'].value=j
            flower['columns'].value=11 if j==4 else 37
            self.meshes[int(j==4)].render(instances=n)
        self.output.use()
        c.disable(gl.DEPTH_TEST)
        self.scene.build_mipmaps()
        self.scene.use(location=0)
        for unit,tex in enumerate(self.textures,1): tex.use(location=unit)
        self.screen.render(vertices=3)
        c.enable(gl.BLEND)
        c.blend_func=gl.SRC_ALPHA,gl.ONE
        self.points.render(mode=gl.POINTS,vertices=15200 if t<5.1 else 2600)
        return Image.frombytes('RGB',self.dims,self.output.read(components=3,alignment=1)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)

if __name__=='__main__':
    r=Renderer(int(sys.argv[1]))
    for at in sys.argv[2:]:
        start=time.monotonic()
        img=r.draw(float(at))
        img.save(WORK/('t'+at+'.png'))
        print(at,round(time.monotonic()-start,3),flush=True)
