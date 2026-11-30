"""Textures for the sea-worn pirate Coral Book (v3): parchment pages, barnacled leather cover, brass porthole, wax seal."""
import numpy as np
from PIL import Image, ImageFilter, ImageDraw
rng=np.random.default_rng(11)
def blur(a,r): return np.asarray(Image.fromarray((np.clip(a,0,1)*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(r))).astype(np.float32)/255
def fbm(h,w,octs=6,base=4):
    out=np.zeros((h,w),np.float32); amp=1; tot=0
    for o in range(octs):
        f=base*2**o; small=rng.random((int(h/w*f)+2,f+2)).astype(np.float32)
        out+=amp*np.asarray(Image.fromarray((small*255).astype(np.uint8)).resize((w,h),Image.BICUBIC)).astype(np.float32)/255
        tot+=amp; amp*=0.55
    return out/tot
def save(a,p): Image.fromarray((np.clip(a,0,1)*255).astype(np.uint8),'RGBA').save(p)

# ---------- ATLAS A (1024x1024): parchment page 1024x640 + parts row
A=np.zeros((1024,1024,4),np.float32)
H,W=640,1024
n=fbm(H,W,7,6); n2=fbm(H,W,5,3)
base=np.array([0.86,0.78,0.60]); dark=np.array([0.55,0.42,0.26])
col=base*(1-0.35*n2[...,None])+ (n[...,None]-0.5)*0.12
# water stains: rings
for i in range(9):
    cx,cy=rng.uniform(0,W),rng.uniform(0,H); r=rng.uniform(40,170)
    y,x=np.mgrid[0:H,0:W]; d=np.sqrt((x-cx)**2+(y-cy)**2)
    ring=np.exp(-((d-r)/rng.uniform(3,7))**2)*rng.uniform(0.25,0.5)
    inside=(d<r)*rng.uniform(0.03,0.08)
    col=col*(1-(ring+inside)[...,None]*0.6)+ (ring+inside)[...,None]*dark*0.6
# fibres / scratches
fib=blur(rng.random((H,W))>0.997,0.6)*0.6
col=col-fib[...,None]*0.15
# edge burn + torn alpha
y,x=np.mgrid[0:H,0:W].astype(np.float32)
edge=np.minimum(np.minimum(x,W-1-x),np.minimum(y,H-1-y))
tear=edge-fbm(H,W,5,12)*26
alpha=np.clip(tear/3,0,1)
burn=np.clip(1-tear/60,0,1)**1.6
col=col*(1-burn[...,None]*0.75)+burn[...,None]*np.array([0.22,0.13,0.06])*0.75
# centre fold (book gutter)
g=np.exp(-((x-W/2)/38)**2)
col=col*(1-g[...,None]*0.35)
A[:H,:,:3]=np.clip(col,0,1); A[:H,:,3]=alpha

# brass porthole ring 256 at (0,640): verdigris + barnacles
S=256; y,x=np.mgrid[0:S,0:S].astype(np.float32); d=np.sqrt((x-128)**2+(y-128)**2)
ring=((d>98)&(d<124)).astype(np.float32); ring=blur(ring,0.8)
nz=fbm(S,S,6,8)
brass=np.array([0.72,0.55,0.25])*(0.75+0.35*nz[...,None])
light=np.clip(((128-y)/128*0.5+0.5),0,1)[...,None]
brass=brass*(0.7+0.5*light)
verd=np.clip((fbm(S,S,5,6)-0.5)*3,0,1)*((d>104)&(d<124))
brass=brass*(1-verd[...,None])+verd[...,None]*np.array([0.30,0.62,0.52])
# rivets
rivA=np.zeros((S,S))
for k in range(8):
    a=k*np.pi/4; rx,ry=128+np.cos(a)*111,128+np.sin(a)*111
    rd=np.sqrt((x-rx)**2+(y-ry)**2); rivA=np.maximum(rivA,np.clip(1-rd/6,0,1))
brass=brass+rivA[...,None]*0.25
# barnacles on bottom-left of ring
barn=np.zeros((S,S)); bc=np.zeros((S,S,3))
for k in range(14):
    a=rng.uniform(2.2,3.9); rr=rng.uniform(100,124); bx,by=128+np.cos(a)*rr,128+np.sin(a)*rr; s=rng.uniform(5,11)
    bd=np.sqrt((x-bx)**2+(y-by)**2); m=np.clip(1-bd/s,0,1)
    hole=np.clip(1-bd/(s*0.35),0,1)
    barn=np.maximum(barn,(m>0)*1.0)
    shade=0.85-0.4*hole
    bc=np.where((m>0)[...,None]&(m[...,None]>=barn[...,None]*0),np.stack([shade*0.88,shade*0.85,shade*0.78],-1),bc)
ringA=np.maximum(ring,barn)
rgb=np.where(barn[...,None]>0,bc,brass)
A[640:896,0:256,:3]=np.clip(rgb,0,1); A[640:896,0:256,3]=ringA

# wax seal 256 at (256,640)
blob=d+ (fbm(S,S,4,10)-0.5)*18
sealA=np.clip((70-blob)/2,0,1)
inner=np.clip((48-d)/2,0,1)
wax=np.array([0.62,0.10,0.12])*(0.7+0.5*np.clip((128-y)/128*0.5+0.6,0,1))[...,None]
wax=wax*(1-inner[...,None]*0.25)+np.exp(-((d-50)/3)**2)[...,None]*0.12
A[640:896,256:512,:3]=np.clip(wax,0,1); A[640:896,256:512,3]=sealA

# ink compass rose / splash 256 at (512,640)
im=Image.new('L',(S*4,S*4),0); dr=ImageDraw.Draw(im)
c=S*2
for k in range(8):
    a=k*np.pi/4; L=(0.9 if k%2==0 else 0.55)*c*0.9
    tip=(c+np.cos(a)*L,c+np.sin(a)*L); l=(c+np.cos(a+1.57)*c*0.12,c+np.sin(a+1.57)*c*0.12); r=(c+np.cos(a-1.57)*c*0.12,c+np.sin(a-1.57)*c*0.12)
    dr.polygon([tip,l,(c,c),r],fill=255 if k%2==0 else 170)
dr.ellipse([c-c*0.6,c-c*0.6,c+c*0.6,c+c*0.6],outline=200,width=10)
cm=np.asarray(im.resize((S,S),Image.LANCZOS)).astype(np.float32)/255
A[640:896,512:768,:3]=np.array([0.24,0.16,0.09]); A[640:896,512:768,3]=cm*0.9

# coral-slot paper well 256 at (768,640): darker stained oval inset with soft edge
well=np.clip((112-d)/14,0,1)
wc=np.array([0.70,0.60,0.43])*(0.85+0.2*fbm(S,S,5,8))[...,None]
A[640:896,768:1024,:3]=np.clip(wc,0,1); A[640:896,768:1024,3]=well*0.85
save(A,'/tmp/cp/book_atlasA.png')

# ---------- ATLAS B (1024x640): sea-worn leather cover with brass corners + barnacles
H,W=640,1024
y,x=np.mgrid[0:H,0:W].astype(np.float32)
n=fbm(H,W,7,5)
leather=np.array([0.20,0.13,0.09])*(0.7+0.6*n[...,None])
cr=blur((rng.random((H,W))>0.9985).astype(np.float32),1.2)*2
leather=leather-cr[...,None]*0.08
# salt crust / sea bleaching toward bottom
salt=np.clip((fbm(H,W,5,6)-0.55)*3,0,1)*np.clip(y/H*1.2-0.2,0,1)
leather=leather*(1-salt[...,None]*0.5)+salt[...,None]*np.array([0.55,0.58,0.52])*0.5
# stitched inner border
bord=np.minimum(np.minimum(x,W-1-x),np.minimum(y,H-1-y))
stitch=((np.abs(bord-26)<2)&(((x+y)//12)%2==0)).astype(np.float32)
leather=leather*(1-stitch[...,None]*0.5)+stitch[...,None]*np.array([0.55,0.45,0.30])*0.5
# brass corners with verdigris
for cx,cy in ((0,0),(W,0),(0,H),(W,H)):
    dd=np.abs(x-cx)+np.abs(y-cy)
    m=np.clip((110-dd)/2,0,1)
    bn=fbm(H,W,4,10) if cx==0 and cy==0 else bn
    b=np.array([0.70,0.53,0.24])*(0.75+0.4*bn[...,None])
    v=np.clip((bn-0.55)*4,0,1)
    b=b*(1-v[...,None])+v[...,None]*np.array([0.30,0.60,0.50])
    leather=leather*(1-m[...,None])+b*m[...,None]
# barnacle cluster bottom-right
for k in range(40):
    bx,by=rng.normal(W-150,60),rng.normal(H-70,30); s=rng.uniform(5,14)
    bd=np.sqrt((x-bx)**2+(y-by)**2); m=np.clip((s-bd)/1.5,0,1); hole=np.clip(1-bd/(s*0.35),0,1)
    sh=(0.82-0.45*hole)
    leather=leather*(1-m[...,None])+np.stack([sh*0.86,sh*0.84,sh*0.78],-1)*m[...,None]
r=np.sqrt(((x-W/2)/(W/2))**2+((y-H/2)/(H/2))**2)
leather=leather*np.clip(1.15-0.45*r,0,1)[...,None]
yy=np.minimum(np.minimum(x,W-1-x),np.minimum(y,H-1-y)); ca=np.ones((H,W))
B=np.dstack([np.clip(leather,0,1),ca]).astype(np.float32)
save(B,'/tmp/cp/book_cover.png')
