from PIL import Image, ImageFilter, ImageEnhance, ImageChops, ImageDraw
import numpy as np, colorsys, json, os
SRC='/mnt/user-data/uploads/Pictures/TheDeepIcons/coral_photos/cands/'
T=204
PICK=[ # sid, file, crop(l,t,r,b fractions) or None, hue target deg or None, glow
('reef_common','reef_common_6',(0.25,0.15,0.75,0.95),None,0),
('pebble_brain','pebble_brain_0',None,None,0),
('sand_finger','sand_finger_2',(0.3,0.15,0.75,0.85),None,0),
('puffball_tubes','reef_rare_0',(0.1,0.0,0.9,1.0),None,0),
('reef_uncommon','reef_uncommon_5',(0.2,0.05,0.8,0.95),None,0.15),
('pink_lace','pink_lace_3',(0.15,0.2,0.85,1.0),None,0.15),
('butter_staghorn','reef_uncommon_4',(0.05,0.05,0.85,0.85),None,0.15),
('mint_bubble','mint_bubble_0',(0.0,0.0,1.0,1.0),None,0.25),
('reef_rare','reef_rare_3',(0.45,0.15,1.0,0.95),None,0.35),
('plum_feather','plum_feather_3',None,None,0.35),
('ember_fan','ember_fan_1',(0.25,0.1,0.85,1.0),None,0.4),
('tidepipe_organ','pink_lace_0',(0.3,0.0,1.0,1.0),None,0.35),
('reef_epic','reef_epic_0',None,275,0.6),
('velvet_crown','velvet_crown_5',(0.1,0.12,0.9,0.95),280,0.6),
('glowvein_lattice','reef_epic_1',None,190,0.6),
('wisp_tubes','velvet_crown_2',None,265,0.6),
('reef_legendary','reef_uncommon_0',(0.25,0.15,0.75,1.0),'gold',0.7),
('abyss_bloom','starlit_crown_0',(0.15,0.0,0.85,1.0),None,0.8),
('starlit_crown','starlit_crown_1',None,None,0.8),
('kraken_spire','kraken_spire_0',None,None,0.35),
]
FUT=['pebble_brain_1','pink_lace_2','plum_feather_0','reef_rare_1','sand_finger_5','velvet_crown_4','pink_lace_5','reef_common_1','plum_feather_5','reef_rare_5','pebble_brain_7','wisp_tubes_1','pink_lace_6','reef_uncommon_1','plum_feather_1','reef_rare_6','butter_staghorn_4','velvet_crown_0','pebble_brain_6','reef_common_4','plum_feather_4','reef_rare_7','pink_lace_7','sand_finger_7','reef_rare_2']
def sq(im,crop):
    w,h=im.size
    if crop: im=im.crop((int(crop[0]*w),int(crop[1]*h),int(crop[2]*w),int(crop[3]*h))); w,h=im.size
    s=min(w,h); l=(w-s)//2; t=(h-s)//2
    return im.crop((l,t,l+s,t+s)).resize((T,T),Image.LANCZOS)
def hue_to(im,deg):
    a=np.asarray(im.convert('HSV')).astype(np.float32)
    # rotate hue so the image's dominant saturated hue lands on deg
    h=a[...,0]; s=a[...,1]; mask=s>80
    dom=np.median(h[mask]) if mask.any() else 0
    a[...,0]=(h+(deg/360*255-dom))%255
    return Image.fromarray(a.astype(np.uint8),'HSV').convert('RGB')
def vignette(im,k=0.55):
    w,h=im.size; y,x=np.ogrid[:h,:w]; r=np.sqrt(((x-w/2)/(w/2))**2+((y-h/2)/(h/2))**2)
    m=np.clip(1-k*np.clip(r-0.45,0,1)**1.4,0,1)[...,None]
    return Image.fromarray((np.asarray(im).astype(np.float32)*m).astype(np.uint8))
def grade(im,glow):
    a=np.asarray(im).astype(np.float32)/255
    deep=np.array([4,27,45])/255
    a=a*0.92+deep*0.08  # slight water cast
    im=Image.fromarray((np.clip(a,0,1)*255).astype(np.uint8))
    im=ImageEnhance.Contrast(im).enhance(1.08); im=ImageEnhance.Color(im).enhance(1.1)
    if glow>0:
        lum=np.asarray(im.convert('L')).astype(np.float32)/255
        br=np.clip((lum-0.55)/0.45,0,1)[...,None]*np.asarray(im).astype(np.float32)
        b=Image.fromarray(br.astype(np.uint8)).filter(ImageFilter.GaussianBlur(9))
        im=ImageChops.add(im,ImageEnhance.Brightness(b).enhance(glow*1.6))
    return vignette(im)
def locked(im,dark=0.68):
    g=im.convert('L'); g=ImageEnhance.Contrast(g).enhance(0.9)
    a=np.asarray(g).astype(np.float32)/255
    tint=np.array([0.80,0.90,0.96])
    out=(a[...,None]*tint*dark*255).astype(np.uint8)
    return vignette(Image.fromarray(out),0.7)
def atlas(tiles):
    A=Image.new('RGB',(1020,1020),(4,27,45))
    for i,t in enumerate(tiles): A.paste(t,((i%5)*T,(i//5)*T))
    return A
col=[];grey=[]
for sid,f,crop,hue,glow in PICK:
    im=sq(Image.open(SRC+f+'.jpg').convert('RGB'),crop)
    if hue=='gold':
        from PIL import ImageOps
        g=ImageOps.colorize(im.convert('L'),black='#1a0f00',mid='#FFB649',white='#FFF1B4')
        im=Image.blend(im,g,0.75)
    elif hue is not None: im=hue_to(im,hue)
    c=grade(im,glow); col.append(c); grey.append(locked(c))
fut=[locked(grade(sq(Image.open(SRC+f+'.jpg').convert('RGB'),(0.15,0.1,0.85,0.95)),0),0.42) for f in FUT]
os.makedirs('/mnt/user-data/outputs/coralatlas',exist_ok=True)
atlas(col).save('/mnt/user-data/outputs/coralatlas/book_colour.png')
atlas(grey).save('/mnt/user-data/outputs/coralatlas/book_grey.png')
atlas(fut).save('/mnt/user-data/outputs/coralatlas/book_future.png')
meta=json.load(open(SRC+'meta.json'))
cred={sid:meta[f+'.jpg'] for sid,f,*_ in PICK}
cred.update({'future_%d'%i:meta[f+'.jpg'] for i,f in enumerate(FUT)})
json.dump(cred,open('/mnt/user-data/outputs/coralatlas/credits.json','w'),indent=1)
prev=Image.new('RGB',(1020*2+20,1020)); prev.paste(atlas(col),(0,0)); prev.paste(atlas(grey),(1040,0)); prev.resize((1030,510)).save('/tmp/prev.jpg')
atlas(fut).resize((510,510)).save('/tmp/fut.jpg')
