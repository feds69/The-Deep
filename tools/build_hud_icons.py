from PIL import Image, ImageDraw
import math
S=4; W=512
im=Image.new('RGBA',(W*S,W*S),(0,0,0,0)); d=ImageDraw.Draw(im)
w=7*S  # stroke
def cell(cx,cy): return cx*128*S, cy*128*S
def L(pts,ox,oy): d.line([(ox+x*S,oy+y*S) for x,y in pts],fill='white',width=w,joint='curve')
def arc(ox,oy,box,a0,a1): d.arc([ox+box[0]*S,oy+box[1]*S,ox+box[2]*S,oy+box[3]*S],a0,a1,fill='white',width=w)
def circ(ox,oy,cx,cy,r,fill=False):
    b=[ox+(cx-r)*S,oy+(cy-r)*S,ox+(cx+r)*S,oy+(cy+r)*S]
    d.ellipse(b,fill='white' if fill else None,outline='white',width=w)
# store: shell (scallop)
ox,oy=cell(0,0)
L([(24,58),(64,104),(104,58)],ox,oy); arc(ox,oy,(24,22,104,96),180,360)
for x in (44,64,84): L([(64,104),(x,30)],ox,oy)
# bag: net pouch
ox,oy=cell(1,0)
L([(30,48),(98,48),(90,106),(38,106),(30,48)],ox,oy); arc(ox,oy,(46,20,82,64),180,360)
L([(44,70),(84,70)],ox,oy); L([(48,88),(80,88)],ox,oy)
# book
ox,oy=cell(2,0)
L([(64,38),(64,104)],ox,oy)
L([(64,38),(44,30),(22,32),(22,96),(44,94),(64,104),(84,94),(106,96),(106,32),(84,30),(64,38)],ox,oy)
# settings: compass/wheel
ox,oy=cell(3,0)
circ(ox,oy,64,64,28); circ(ox,oy,64,64,8,True)
for k in range(8):
    a=k*math.pi/4; L([(64+math.cos(a)*30,64+math.sin(a)*30),(64+math.cos(a)*48,64+math.sin(a)*48)],ox,oy)
# pearl (filled soft)
ox,oy=cell(0,1); circ(ox,oy,64,64,34,True)
# air: bubbles
ox,oy=cell(1,1); circ(ox,oy,54,78,24); circ(ox,oy,86,46,14); circ(ox,oy,82,92,8)
# heart
ox,oy=cell(2,1)
d.polygon([(ox+64*S,oy+106*S),(ox+24*S,oy+62*S),(ox+104*S,oy+62*S)],fill='white')
d.ellipse([ox+22*S,oy+30*S,ox+66*S,oy+74*S],fill='white'); d.ellipse([ox+62*S,oy+30*S,ox+106*S,oy+74*S],fill='white')
# pick
ox,oy=cell(3,1); L([(40,100),(84,44)],ox,oy); arc(ox,oy,(44,22,124,92),200,300)
# arc gauge (semicircle) in rows 2-3: 512x256 area, center (256,248), r 220, thick 30
oy=256*S; t=30*S
d.arc([ (256-220)*S, oy+(248-220)*S, (256+220)*S, oy+(248+220)*S],180,360,fill='white',width=t)
im=im.resize((W,W),Image.LANCZOS); im.save('/tmp/cp/icons.png')
bg=Image.new('RGBA',(W,W),(10,40,60,255)); bg.alpha_composite(im); bg.convert('RGB').save('/tmp/iconprev.png')
