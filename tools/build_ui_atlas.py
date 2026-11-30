import numpy as np
from PIL import Image, ImageFilter
rng=np.random.default_rng(4)
W=1024
A=np.zeros((W,W,4),np.float32)
# ---- backdrop 1024x640: deep water, light shafts, caustics, specks, vignette, grain
H=640
y,x=np.mgrid[0:H,0:W].astype(np.float32)
top=np.array([21,94,117])/255; mid=np.array([11,47,74])/255; bot=np.array([4,27,45])/255
t=y/H
col=np.where(t[...,None]<0.45, top*(1-t[...,None]/0.45)+mid*(t[...,None]/0.45), mid*(1-(t[...,None]-0.45)/0.55)+bot*((t[...,None]-0.45)/0.55))
# shafts: angled bands from top
sh=np.zeros((H,W),np.float32)
for i in range(9):
    cx=rng.uniform(0.05,0.95)*W; w=rng.uniform(18,70); ang=rng.uniform(-0.28,-0.12); a=rng.uniform(0.25,0.6)
    d=np.abs((x-cx)-(y)*ang*-1)
    sh+=a*np.exp(-(d/w)**2)*np.clip(1-y/(H*rng.uniform(0.6,1.0)),0,1)**1.5
sh=np.array(Image.fromarray((np.clip(sh,0,1)*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(6))).astype(np.float32)/255
col=col+sh[...,None]*np.array([0.62,0.96,1.0])*0.35
# caustics: abs of summed sines, top area
c=np.zeros((H,W),np.float32)
for i in range(5):
    k=rng.uniform(0.012,0.03); ph=rng.uniform(0,6); a2=rng.uniform(0,6.28)
    c+=np.sin((x*np.cos(a2)+y*np.sin(a2))*k+ph+np.sin(y*k*0.7+i)*2)
c=np.clip(1-np.abs(c)/1.2,0,1)**6*np.clip(1-y/(H*0.55),0,1)
pass
# far reef silhouettes at bottom (soft noise ridge)
n=np.zeros(W)
for f in (3,7,15,31):
    n+=np.interp(np.arange(W),np.linspace(0,W,f+1),rng.uniform(0,1,f+1))/f**0.3
ridge=H*0.80-n/n.max()*H*0.18
mask=(y>ridge[None,:]).astype(np.float32)
mask=np.array(Image.fromarray((mask*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(8))).astype(np.float32)/255
col=col*(1-mask[...,None]*0.55)
# vignette
r=np.sqrt(((x-W/2)/(W/2))**2+((y-H*0.4)/(H*0.7))**2)
col=col*np.clip(1-0.55*np.clip(r-0.5,0,1),0,1)[...,None]
# specks
for i in range(120):
    sx,sy=rng.uniform(0,W),rng.uniform(0,H); rr=rng.uniform(0.6,2.2); b=rng.uniform(0.2,0.8)
    d2=(x-sx)**2+(y-sy)**2; col+= (b*np.exp(-d2/(2*rr*rr)))[...,None]*np.array([0.62,0.96,1])*0.6
col+=rng.normal(0,0.012,(H,W,1))
A[:H,:,:3]=np.clip(col,0,1); A[:H,:,3]=1
# ---- glow sprite 256 at (0,640)
g=np.mgrid[0:256,0:256].astype(np.float32); d=np.sqrt((g[0]-128)**2+(g[1]-128)**2)/128
A[640:896,0:256,:3]=1; A[640:896,0:256,3]=np.clip(np.exp(-(d*2.2)**2),0,1)
# ---- soft ring 256 at (256,640)
A[640:896,256:512,:3]=1; A[640:896,256:512,3]=np.exp(-((d-0.82)/0.07)**2)
# ---- frosted glass panel 9-slice 256 at (512,640): dark glass with noise + top shine
gl=np.zeros((256,256,4),np.float32)
gy,gx=g
inside=1.0
noise=np.array(Image.fromarray((rng.uniform(0,255,(256,256))).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.2))).astype(np.float32)/255
base=np.array([8,40,62])/255
gl[...,:3]=base+ (noise[...,None]-0.5)*0.05 + (np.clip(1-gy/90,0,1)**2)[...,None]*0.08
gl[...,3]=0.82
# rounded corner radius 40 + rim
cx=np.minimum(gx,255-gx); cy=np.minimum(gy,255-gy)
dc=np.where((cx<40)&(cy<40),np.sqrt((40-cx)**2+(40-cy)**2),40-np.minimum(cx,cy)+0)
edge=np.where((cx<40)&(cy<40),dc,40-np.minimum(cx,cy))
alpha=np.clip(40.5-edge,0,1)
rim=np.exp(-((edge-38)/1.6)**2)
gl[...,:3]=gl[...,:3]*(1-rim[...,None]*0.6)+rim[...,None]*np.array([0.62,0.96,1])*0.6
gl[...,3]=np.maximum(gl[...,3],rim*0.9)*alpha
A[640:896,512:768]=gl
# ---- light shaft sprite 256 at (768,640): vertical soft beam
bx=np.exp(-((g[1]-128)/40)**2)*np.clip(1-g[0]/256,0,1)**1.3
A[640:896,768:1024,:3]=1; A[640:896,768:1024,3]=bx
Image.fromarray((np.clip(A,0,1)*255).astype(np.uint8),'RGBA').save('/tmp/cp/ui_atlas.png')
prev=Image.fromarray((np.clip(A,0,1)*255).astype(np.uint8),'RGBA'); bg=Image.new('RGBA',prev.size,(60,60,60,255)); bg.alpha_composite(prev); bg.convert('RGB').resize((512,512)).save('/tmp/uiprev.jpg')
