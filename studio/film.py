"""Portrait delivery and static first-paint artwork for the page."""
import math
from render import *

def smooth(a,b,t):
    x=min(1,max(0,(t-a)/(b-a)))
    return x*x*(3-2*x)

def text_plate(face,size,text,color):
    font=ImageFont.truetype(str(WORK/(face+'.ttf')),size)
    plate=Image.new('RGBA',(1080,300))
    d=ImageDraw.Draw(plate)
    d.text((540,142),text,font=font,anchor='mm',fill=color)
    return plate

def ornament():
    scale=3
    img=Image.new('RGBA',(420*scale,80*scale))
    pen=ImageDraw.Draw(img)
    for side in (-1,1):
        for x in range(33,192):
            a=round(190*(1-(x-33)/159)**1.6)
            pen.line(((210+x*side)*scale,40*scale,(210+(x+1)*side)*scale,40*scale),fill=(253,195,147,a),width=4)
        mid=210+side*37
        pen.polygon([(x*scale,y*scale) for x,y in [(mid-5,40),(mid,36),(mid+5,40),(mid,44)]],fill='#efb38a')
    pts=[]
    for x in np.linspace(0,math.tau,201):
        pts.append((scale*(210+16*math.sin(x)**3),scale*(38-(13*math.cos(x)-5*math.cos(2*x)-2*math.cos(3*x)-math.cos(4*x)))))
    pen.line(pts,fill='#ffc497',width=6)
    return img.resize((420,80),Image.Resampling.LANCZOS)

words=text_plate('letter',70,'I love you and I cherish you forever,','#fff0e5')
name=text_plate('signature',186,'Minaye.','#ffaac3')
heart=ornament()
rng=np.random.default_rng(485)
stars=rng.uniform(0,1,(295,5))
r=Renderer(1080)
def portrait(t,save=False):
    im=Image.new('RGB',(1080,1920),(3,2,6))
    draw=ImageDraw.Draw(im)
    for x,y,radius,alpha,seed in stars:
        k=alpha**2*(.44+.41*math.sin(t*1.45+seed*math.tau))
        color=(int(205*k)+3,int(133*k)+2,int((75+seed*85)*k)+6)
        rad=radius**4*2.2
        xx=x*1080
        yy=y*1920-10*math.sin(t*.4+seed*30.)
        draw.ellipse((xx-rad,yy-rad,xx+rad,yy+rad),fill=color)
    pic=r.draw(t)
    if save:
        pic.save(ASSETS/'lotus.webp',quality=96,method=6)
    im.paste(pic,(0,317))
    for plate,start,offset in [(words,6.97,1122),(name,7.9,1295),(heart,8.68,1582)]:
        amt=smooth(start,start+1.23,t)
        if amt>0:
            im.paste(plate,((1080-plate.width)//2,offset+int((1-amt)*22)),plate.getchannel('A').point(lambda a:round(a*amt)))
    return im

if '--preview' in sys.argv:
    pic=portrait(20.87,True)
    pic.resize((540,960),Image.Resampling.LANCZOS).save(WORK/'portrait.png')
    pic.resize((810,1440),Image.Resampling.LANCZOS).save(ASSETS/'preview.jpg',quality=94)
    sys.exit()

cmd=[ff.get_ffmpeg_exe(),'-hide_banner','-loglevel','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s','1080x1920','-framerate','30','-i','-',
     '-i',str(WORK/'score.wav'),'-af','afade=t=in:st=0:d=0.35,afade=t=out:st=18.65:d=2.35','-t','21','-c:v','libx264','-crf','16','-preset','veryfast',
     '-threads','3','-pix_fmt','yuv420p','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-vf','scale=out_color_matrix=bt709',
     '-c:a','aac','-b:a','192k','-movflags','+faststart','-metadata','title=For Minaye','Minaye.mp4']
proc=subprocess.Popen(cmd,stdin=subprocess.PIPE)
start=time.monotonic()
for i in range(630):
    proc.stdin.write(portrait(i/30).tobytes())
    if i%60==0: print(i,round(time.monotonic()-start,1),flush=True)
proc.stdin.close()
if proc.wait()!=0:raise SystemExit('Encoder failed')
print('Finished',round(time.monotonic()-start,1))
