import numpy as np, subprocess, wave
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops

W,H,FPS,D=1920,1080,30,8.0
F="/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf"
big=ImageFont.truetype(F%"-Bold",230); mid=ImageFont.truetype(F%"",54); small=ImageFont.truetype(F%"-Bold",34)
clamp=lambda x:max(0.0,min(1.0,x))
ease=lambda x:1-(1-clamp(x))**3

yy,xx=np.mgrid[0:H,0:W]
r=np.sqrt(((xx-W/2)/W)**2+((yy-H/2)/H)**2)
bg=np.clip(np.array([5,6,18])+np.clip(1-r*1.9,0,1)[...,None]*np.array([20,18,55]),0,255).astype(np.uint8)
bg=Image.fromarray(bg)

t_=np.clip((xx-420)/1080,0,1)[...,None]
grad=Image.fromarray((np.array([0,229,255])*(1-t_)+np.array([168,85,247])*t_).astype(np.uint8))

rng=np.random.default_rng(7); N=260
start=rng.uniform([0,0],[W,H],(N,2))
ang=rng.uniform(0,2*np.pi,N)
ring=np.c_[W/2+np.cos(ang)*rng.uniform(560,900,N), H/2+np.sin(ang)*rng.uniform(250,520,N)]
size=rng.uniform(1,4,N)

widths=[big.getlength(c) for c in "HAVRIX"]; gap=28
x0=(W-sum(widths)-gap*5)/2

def center(d,y,text,font,a):
    d.text((W/2,y),text,font=font,fill=int(255*a),anchor="mm")

def frame(t):
    fx=Image.new("RGB",(W,H)); d=ImageDraw.Draw(fx)
    k=ease(t/2.2)
    pos=start*(1-k)+ring*k
    for i,(p,s) in enumerate(zip(pos,size)):
        tw=0.6+0.4*np.sin(t*3+i)
        x=p[0]+np.sin(t*.7+i)*8; y=p[1]-max(0,t-2.2)*6
        col=(0,229,255) if i%2 else (168,85,247)
        d.ellipse([x-s,y-s,x+s,y+s],fill=tuple(int(c*tw) for c in col))

    mask=Image.new("L",(W,H)); md=ImageDraw.Draw(mask)
    x=x0
    for i,c in enumerate("HAVRIX"):
        p=ease((t-1.6-i*0.14)/0.7)
        if p>0: md.text((x,480+(1-p)*110),c,font=big,fill=int(255*p),anchor="lm")
        x+=widths[i]+gap
    p=ease((t-2.9)/0.9)
    if p>0:
        md.rectangle([W/2-600*p,640,W/2+600*p,644],fill=255)
    fx.paste(grad,(0,0),mask)

    q=clamp((t-4.4)/1.1)
    if 0<q<1:
        sx=200+q*1550
        band=Image.new("L",(W,H))
        ImageDraw.Draw(band).polygon([(sx,330),(sx+90,330),(sx-10,630),(sx-100,630)],fill=230)
        band=band.filter(ImageFilter.GaussianBlur(18))
        fx.paste((255,255,255),(0,0),ImageChops.multiply(band,mask))

    small_fx=fx.resize((W//4,H//4))
    glow=small_fx.filter(ImageFilter.GaussianBlur(9)).resize((W,H))
    img=ImageChops.screen(ImageChops.screen(bg,glow),fx)

    txt=Image.new("L",(W,H)); td=ImageDraw.Draw(txt)
    a=ease((t-3.5)/0.8)
    if a>0: center(td,725+(1-a)*30,"Chúc bạn chơi Menu Vui Vẻ",mid,a)
    a=ease((t-4.6)/0.8)
    if a>0: center(td,830,"SÁNG TẠO  •  KHÁC BIỆT  •  BỨT PHÁ",small,a*0.75)
    img.paste((235,240,255),(0,0),txt)

    flash=np.exp(-((t-2.55)/0.12)**2)*0.35
    img=Image.blend(img,Image.new("RGB",(W,H),(190,220,255)),float(flash))
    fade=clamp(t/0.5)*clamp((D-t)/0.8)
    return Image.blend(Image.new("RGB",(W,H)),img,fade)

T0,T1=5.0,1.2
D2=T0+D-T1
L=760
logo=Image.open("/mnt/user-data/uploads/1000079245.jpg").convert("RGB")
w0=logo.width; c0=w0/2; rad=w0*0.482
logo=logo.crop((int(c0-rad),int(c0-rad),int(c0+rad),int(c0+rad))).resize((L,L),Image.LANCZOS)
cm=Image.new("L",(L*4,L*4)); ImageDraw.Draw(cm).ellipse([0,0,L*4-1,L*4-1],fill=255)
cm=cm.resize((L,L),Image.LANCZOS)
title=ImageFont.truetype(F%"-Bold",88)
dirs=np.random.default_rng(3).uniform(0,2*np.pi,160); spd=np.random.default_rng(4).uniform(300,1100,160)

def logo_frame(t):
    fx=Image.new("RGB",(W,H)); d=ImageDraw.Draw(fx)
    cx,cy=W/2,H/2
    for i,(p,s_) in enumerate(zip(start,size)):
        x=(p[0]+np.sin(t+i)*14)%W; y=(p[1]-t*(20+s_*12))%H
        d.ellipse([x-s_,y-s_,x+s_,y+s_],fill=(168,85,247) if i%3 else (232,140,255))
    u=t-2.0
    p=clamp((t-1.7)/0.9)
    if u>0:
        for a_,v in zip(dirs,spd):
            r0=300+v*ease(u/1.6); f=max(0,1-u/1.6)
            if f>0: d.line([cx+np.cos(a_)*r0,cy+np.sin(a_)*r0,cx+np.cos(a_)*(r0+60*f),cy+np.sin(a_)*(r0+60*f)],fill=(int(215*f),int(120*f),int(255*f)),width=4)
        for lag in (0,0.18):
            v=u-lag
            if 0<v<1:
                R=300+900*ease(v); f=1-v
                d.ellipse([cx-R,cy-R,cx+R,cy+R],outline=(int(190*f),int(110*f),int(255*f)),width=int(3+14*f))
    if p>0:
        for R,sp,wd in ((420,110,9),(455,-70,4),(492,45,2)):
            R=R*(1.35-0.35*ease(p))
            for k in range(3):
                a0=t*sp+k*120
                d.arc([cx-R,cy-R,cx+R,cy+R],a0,a0+70,fill=(int(180*p),int(90*p),int(255*p)),width=wd)
    glow=fx.resize((W//4,H//4)).filter(ImageFilter.GaussianBlur(8)).resize((W,H))
    img=ImageChops.screen(ImageChops.screen(bg,glow),fx)
    if p>0:
        k=p-1; scale=1+2.2*k**3+1.2*k**2
        n=max(2,int(L*(0.2+0.8*scale)*(1+0.012*np.sin(t*4))))
        lg=logo.copy()
        q=clamp((t-3.0)/1.0)
        if 0<q<1:
            sx=-250+q*(L+500)
            band=Image.new("L",(L,L))
            ImageDraw.Draw(band).polygon([(sx,0),(sx+80,0),(sx-170,L),(sx-250,L)],fill=150)
            lg.paste((255,235,255),(0,0),band.filter(ImageFilter.GaussianBlur(20)))
        lg=lg.resize((n,n),Image.LANCZOS)
        m=cm.resize((n,n)).point(lambda v:int(v*ease(p*1.6)))
        img.paste(lg,(int(cx-n/2),int(cy-n/2)),m)
    a=ease((t-0.3)/0.6)*(1-clamp((t-1.6)/0.35))
    if a>0:
        txt=Image.new("L",(W,H))
        ImageDraw.Draw(txt).text((cx,cy+(1-ease((t-0.3)/0.8))*50),"CHÀO MỪNG ĐẾN VỚI HAVRIX",font=title,fill=int(255*a),anchor="mm")
        halo=txt.filter(ImageFilter.GaussianBlur(16))
        img.paste((168,85,247),(0,0),halo)
        img.paste((245,235,255),(0,0),txt)
    flash=np.exp(-((t-2.05)/0.11)**2)*0.5
    img=Image.blend(img,Image.new("RGB",(W,H),(215,180,255)),float(flash))
    return Image.blend(Image.new("RGB",(W,H)),img,clamp(t/0.4))

def timeline(t):
    if t<T0-0.4: return logo_frame(t)
    if t<T0: return Image.blend(logo_frame(t),frame(T1),clamp((t-T0+0.4)/0.4))
    return frame(T1+t-T0)

sr=44100; t=np.arange(int(sr*D))/sr
pad=sum(np.sin(2*np.pi*f*t) for f in (110,164.81,220,277.18))*0.05*np.clip(t/2,0,1)
noise=np.convolve(rng.standard_normal(len(t)),np.ones(30)/30,"same")
whoosh=noise*np.exp(-((t-2.0)/0.35)**2)*1.2
u=np.clip(t-2.5,0,None)
hit=np.sin(2*np.pi*55*u)*np.exp(-u*2.5)*0.6*(t>=2.5)
chime=sum(np.sin(2*np.pi*f*t)*np.exp(-np.clip(t-s,0,None)*2.2)*(t>=s) for f,s in ((880,3.5),(1108.7,3.75),(1318.5,4.0)))*0.08
au=(pad+whoosh+hit+chime)*np.clip((D-t)/1.2,0,1)
au=(au/np.abs(au).max()*0.8*32767).astype(np.int16)
head=int(sr*(T0-T1))
tl=np.arange(int(sr*D2))/sr
v=np.clip(tl-2.05,0,None)
extra=(np.convolve(np.random.default_rng(9).standard_normal(len(tl)),np.ones(30)/30,"same")*np.exp(-((tl-1.6)/0.3)**2)*1.2
      +np.sin(2*np.pi*55*v)*np.exp(-v*2.2)*0.7*(tl>=2.05))
full=extra*9000
full[head:head+len(au)]+=au[:len(full)-head]*np.clip((tl[head:head+len(au)]-head/sr)/1.0,0,1)
au=np.clip(full,-32767,32767).astype(np.int16)
with wave.open("a.wav","wb") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr); w.writeframes(au.tobytes())

ff=subprocess.Popen(["ffmpeg","-y","-loglevel","error","-f","rawvideo","-pix_fmt","rgb24","-s",f"{W}x{H}","-r",str(FPS),"-i","-","-i","a.wav","-c:v","libx264","-crf","19","-preset","fast","-pix_fmt","yuv420p","-c:a","aac","-shortest","/mnt/user-data/outputs/HAVRIX_intro_v3.mp4"],stdin=subprocess.PIPE)
for i in range(int(D2*FPS)):
    ff.stdin.write(timeline(i/FPS).tobytes())
ff.stdin.close(); assert ff.wait()==0
timeline(10.0).save("check.png")
