"""望江镇 / master plan. Coordinates shared by the game and its navigation map.
Run blender -b -t 6 --factory-startup --python-exit-code 1 -P art/wangjiang.py
Game (x,y,z) in m -> Blender (x,-z,y). Each liftable prop has its own origin.
"""
import sys,pathlib,json
sys.path.insert(0,str(pathlib.Path(__file__).parent))
from wangjiang_parts import *
shopfronts()
from math import hypot,atan2,sqrt,tau
W='F6F3E7'; S='CFD6D9'; STEEL='607C8A'; STONE='C4BAAC'; SNOW='FFFDFA'
NAVY='142D46'; ASPH='3D4B60'; AQUA='1DAEC1'; G='6CAE56'; PINK='FF91A1'
LEAF=['69B84C','379760','83BF52','4DA054','94BE47']
CANE='80503A';WOOD='A87045'; LIME='A6E863'; SUN='FFCD25'
A={'extent':[-169,-194,166,62],'roads':[],'blocks':[],'water':[],'trees':[],'poi':[],'solid':[],'signs':[],'tags':{},'streams':[]}
B=box
D=disk
def sign(o,x,y,z,text,sz,color=W,ang=0):
 A['signs'].append([o,x,y,z,text,sz,color,ang])
def solid(o,x,y,z,w,h,d):
 A['solid'].append([o,x,y,z,w,h,d])
def block(x,z,w,d,kind):
 A['blocks'].append(dict(x=x,z=z,w=w,d=d,kind=kind))
def place(name,x,z,rot=0,y=0):
 batch(name,(x,y,z))
 ob=bpy.data.objects[name];ob.rotation_euler.z=rot
 return ob
def register(name,x,z,w,d,h,label,kind='home',collide=True):
 block(x,z,w,d,kind)
 if collide:solid(name,x,h/2,z,w,h,d)
 A['tags'][name]=label
 place(name,x,z)
def copy(ob,name,x,z,rot=0,size=1,y=0):
 q=ob.copy(); q.data=ob.data
 q.name=name;q.location=(x,-z,y);q.rotation_euler.z=rot;q.scale=(size,)*3
 bpy.context.collection.objects.link(q)
 return q
def prism(p,y,h,c,taper=1,off=0):
 n=len(p)
 v=[(x*k+off*j,y+h*j,z*k) for j,k in [(0,1),(1,taper)] for x,z in p]
 shape(v,[tuple(range(n)),tuple(reversed(range(n,n*2)))]+[(i,i+n,(i+1)%n+n,(i+1)%n) for i in range(n)],c)
def rounded(w,d,r,n=5,x=0,z=0):
 return [(x+a*(w*.5-r)+r*cos((j+i/n)*pi/2),z+b*(d*.5-r)+r*sin((j+i/n)*pi/2)) for j,(a,b) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)]) for i in range(n+1)]
def seg(a,b,width,y,c,h=.035,over=.04):
 x,z=a;u,v=b;B((x+u)/2,y,(z+v)/2,hypot(u-x,v-z)+over,h,width,c,atan2(v-z,u-x))
def path(points,w,y,c,h=.03,link=False):
 for a,b in zip(points,points[1:]+points[:int(link)]):seg(a,b,w,y,c,h)
def ring(x,z,w,d,y,col,thick=.15,n=28):
 path([(x+w*cos(i*tau/n),z+d*sin(i*tau/n)) for i in range(n)],thick,y,col,.025,True)
def stamp(points,w,kind='street',lane=True):
 A['roads'].append(dict(points=points,width=w,kind=kind))
 for a,b in zip(points,points[1:]):
  x,z=a; u,v=b; length=hypot(u-x,v-z)
  r=atan2(v-z,u-x); U=cos(r);V=sin(r)
  def dash(s,o,d,l,c=SNOW,y=.026):B(x+U*s-V*o,y,z+V*s+U*o,d,.013,l,c,r)
  seg(a,b,w+1.12,-.035,'8D9CA1',.038,.01)
  seg(a,b,w,-.015 if kind=='main' else -.019,ASPH if kind=='main' else '566274',.022,.02)
  if not lane:continue
  for i in range(int(length/4)):
   s=(i+.5)*4
   if any(abs(x+U*s-cx)<7.6 and abs(z+V*s-cz)<7.6 for cx,cz in CROSS):continue
   if w>=11:
    for k in [-1,1]:dash(s,.125*k,3.99,.107,'F9B743');dash(s,3.43*k,1.96,.124)
   else:dash(s,0,1.67,.13,'FFCD6B')
   for k in [-1,1]:dash(s,(w/2-.3)*k,3.9,.135)
def crossing(x,z,d=0,width=11):
 for j in range(-int(width/.98/2),int(width/.98/2)+1):
  B(x+j*.96*cos(d),.048,z+j*.96*sin(d),.52,.019,2.43,W,d)
def band(x,z,w,d,col,height=.05):
 B(x,-.11+height/2,z,w,.16+height,d,col)
# River, islands, express way & lake. Lake shoreline obstacles are generated
# as strips sharing the actual ellipse, with a jetty inset on its south side.
rim=[(-147+2.38*sin(i*.47),-216+12*i) for i in range(27)]
A['water'].append([[-240,-216]]+rim+[[-240,96]])
B(33,-.476,-59,356,.738,313,'B8B8AE')
B(-139,-1.26,-60,270,1.02,360,'188BB1')
for j in range(24):
 x,z=rim[j];u,v=rim[j+1]
 seg((x,z),(u,v),3.28,-.48,'C8C2AD',1.02,.48)
 for i in range(8):
  zz=z+i*1.5;xx=x+(u-x)*i/8-1.1
  B(xx,.56,zz,.108,1.18,.102,STEEL)
  for y in [.32,1.13]:B(xx,y,zz+.747,.105,.079,1.565,S)
 for i in range(12):
  B(x-6-R.uniform(0,69),-.71,z+R.uniform(0,12),.13,.023,R.uniform(.72,3.96),R.choice(['5BC7DA','AFE9EA','58B3CA']))
 if -177<z<38:
  for i in range(3):D(x-1.56,.022,z+4*i,.32,.18,STEEL,1,10)
batch('Riverside')
for i in range(3):
 x=-172-i*13;z=-90+i*45
 prism(rounded(4.8,14,1.96),-.62,1.2,'ED662A',.94)
 B(0,1,0,3.6,1.,7,SNOW)
 B(0,1.58,0,3.1,.63,4.55,glass)
 B(0,2,0,3.6,.16,5,SNOW);D(0,2.88,0,.1,1.73,ASPH,1)
 for j in range(6):B(0,1.26,j-2.5,3.66,.31,.74,blue)
 place('Ferry%d'%i,x,z,.1*i)
# Split batches before use of local coordinates.
B(33,-.067,-60,355,.079,313,'BEC3BE')
# Exterior gym apron & covered passages, touchable pavements.
for s in [-1,1]:
 for j in range(3):
  x=s*(3.45+j*3)
  D(x,.445,-17.13,.104,.92,NAVY,1,12)
  D(x,.711,-17.13,.113,.15,SUN,1,12)
  D(x,.945,-17.13,.081,.118,S,0,12)
 for zi in [-22.7,-42.8]:
  block(19.4*s,zi,8.5,8.58,'store')
 for i in range(4):B(s*(4.4+.83*i),.035,-15.4,.53,.032,2.76,W)
block(0,0,26,24,'gym')
B(0,-.005,-15.22,27,.058,5.82,'CAD2D0')
for i in range(-15,16):B(i*.86,.026,-15.22,.016,.007,5.59,'909CAB')
for j in range(7):B(0,.027,-17.62+j*.794,26.66,.005,.019,'909CAB')
B(0,.035,-14.2,26.7,.018,.286,'EDBE52')
batch('Pavement')
# Motif: yellow barbell on the raised upper facade, readable at street level.
for side in [-1,1]:
 B(0,9.419,12.18*side,11.42,5.416,.48,NAVY)
 B(0,9.294,12.67*side,8.3,.38,.52,SUN)
 for s in [-1,1]:
  for k in range(2):
   B(s*(2.57+k*.74),9.294,12.68*side,.61,3.44-k*.94,.913,SUN)
  for j in range(4):B(s*(8.7+j*.588),9.454,12.231*side,.13,6.416,.46,S)
B(0,13.2,0,26,.43,24,'6D92A4')
for j in range(32):B((j-15.5)*.795,13.48,0,.061,.13,24.4,'9CB2C1')
batch('GymCrown')
CROSS=[(x,z) for x in [-134,-53,-16,16,118] for z in [-56,-106]]+[(0,-56),(0,-31),(-53,-31),(-53,42),(46,42)]
stamp([(-151,-56),(170,-56)],13.6,'main')
stamp([(-136,-106),(136,-106)],9.)
stamp([(-134,-192),(-134,60)],9.)
stamp([(-53,-104),(-53,59)],8.2)
stamp([(-16,-188),(-16,-56)],8.6)
stamp([(16,-188),(16,-56)],8.6)
stamp([(-135,42),(159,42)],10.)
stamp([(47,42),(118,-56),(141,-82),(145,-105),(144,-188)],9.)
stamp([(0,-56),(0,-18.13)],11.55,'main')
stamp([(-60,-31),(52,-31)],7.17)
stamp([(-67.34,-31),(-59.79,-31)],6.98,'street',False)
stamp([(-102,-106),(-102,-56)],6.5)
stamp([(86,-56),(77,-31),(49,-31)],6.5)
stamp([(-134,-180),(143,-180)],7.8)
stamp([(-134,10),(-53,10)],6.5)
for x in [-134,-53,0,118]:
 for s in [-1,1]:
  crossing(x+7.74*s,-56,pi*.5,12)
  if x==0 and s<0:continue
  crossing(x,-56+s*8.98,0,10 if x==0 else 8)
for x in [-16,16]:
 for z in [-56,-106]:crossing(x,z-8.82,0,7)
for x in [-53,0]:crossing(x+5.7,-31,pi/2,6)
for x in range(-140,160,20):
 if min(abs(x-c) for c in (-134,-53,-16,0,16,118))<11:continue
 for s in (-1,1):
  z=-56-s*2
  B(x,.05,z,2.4,.023,.175,W)
  for r in [-1,1]:B(x-.756*s,.051,z+r*.27,.951,.023,.157,W,r*s*.61)
for s in [-1,1]:
 for a,b in [(-125,-62),(-46,-23),(23,107)]:
  z=-56+s*7.061
  for i in range(int((b-a)/2)):B(a+1+i*2,.06,z,1.983,.142,.33,'CDD4D7' if i%2 else '999FA5')
  for i in range((b-a)//6):B(a+3+i*6,.017,z+s*.712,5.9,.03,.312,'EFC054')
# Parking, public pickup lanes and scooter parking.
for s in [-1,1]:
 for z in [-21.34,-39.92]:
  B(8.26*s,.008,z,3.19,.057,7.95,'707E8D')
  for j in [-1,1]:
   B(s*8.26+j*1.42,.05,z,.123,.045,7.75,W)
   B(8.26*s,.05,z+j*3.8,2.9,.045,.12,W)
for x in [-43,32,98,-93]:
 for j in range(9):B(x+j*2.67,.029,28,.096,.042,5.53,W)
B(-3.65,.038,-21.74,4.83,.021,2.36,'455263',-.23)
for s in [-1,1]:B(-3.65+.263*s,.053,-21.74+1.23*s,4.85,.023,.122,W,-.23)
batch('Avenues')
# Branches use simple coloured glazing, pilasters and inset doors. Front is +z.
def doors(x,z,wide,accent,glazing=True):
 B(x,1.575,z,wide+.28,3.15,.22,NAVY)
 for s in [-1,1]:
  B(x+s*wide*.25,1.538,z+.14,wide*.5-.058,2.933,.119,'548BA0' if glazing else accent)
  B(x+s*.18,1.56,z+.281,.05,.678,.136,S)
  B(x+s*wide*.51,1.574,z+.19,.163,3.3,.29,W)
  B(x+s*wide*.25,1.016,z+.208,wide*.49,.089,.039,accent)
 B(x,3.23,z+.5,wide+1,.268,1.565,accent)
 B(x,3.119,z+1.18,wide+.85,.065,.228,SNOW)
def roof(w,d,h):
 B(0,h,0,w+.48,.312,d+.46,W)
 B(0,h+.166,0,w-.475,.068,d-.49,'8C999D')
 for s in [-1,1]:
  B(0,h+.288,s*d*.5,w+.24,.36,.212,S)
  B(s*w*.5,h+.29,0,.21,.36,d,S)
 B(-w*.166,h+1.,-d*.171,w*.31,1.766,d*.338,'D3CBB7')
 B(-w*.166,h+1.964,-d*.171,w*.33,.21,d*.358,S)
 for q in range(2):
  x=w*.311-q*2.46
  B(x,h+.74,d*.219,2.21,1.09,1.56,S)
  B(x,h+.899,d*.219+.793,1.941,.439,.071,STEEL)
  D(x,h+1.295,d*.219,.542,.103,STEEL,1,12)
  for r in range(4):B(x-.253+r*.176,h+1.351,d*.219,.052,.031,.72,S)
def wing(w,d,n,base,trim,style=0,side=True):
 h=3.42*n; nw=max(3,round(w/3.1)); step=w/nw
 B(0,h*.5,0,w,h,d,base)
 for s in [-1,1]:
  if not side and s==-1:continue
  for j in range(n):
   y=1.783+j*3.42
   B(0,y,s*d*.5,w-.832,2.126,.123,'233D55')
   for i in range(nw):
    x=step*(i+.5)-w*.5
    tint=R.choice(['337895','337895','518EA6','296381','88B7C0','3C748C']) if s>0 else '4E7C91'
    B(x,y,s*(d*.5+.094),step-(.398 if i in [0,nw-1] else .25),1.89,.122,tint)
    if s>0:
     B(x,y+.431,d*.5+.159,step-.236,.073,.059,'B3D2D3')
     B(x+.32,y-.285,d*.5+.17,.077,1.37,.082,STEEL)
     if style==1 and i%3 in [0,1] and j:
      B(x,y-.984,d*.5+.429,step,.242,.971,trim)
      B(x,y-.618,d*.5+.836,step-.058,.64,.11,'5D929F')
      B(x,y-.293,d*.5+.844,step,.058,.159,STEEL)
      B(x+step*.5-.079,y-.662,d*.5+.43,.083,.787,.99,S)
     if style==1 and i%3==2:
      B(x+.53,y-.689,d*.5+.363,.96,.598,.641,W)
      D(x+.47,y-.689,d*.5+.714,.211,.063,gray,1,8,True)
   B(0,y+1.279,s*(d*.5+.065),w+.085,.367,.332,trim if j==n-1 or style==2 else base)
   if side:
    B(s*w*.5,y,0,.126,1.907,d*.71,STEEL)
    for k in range(3):
     B(s*(w*.5+.087),y,(k-1)*d*.244,.115,1.726,d*.21,glass)
    B(s*w*.5,y+1.286,0,.244,.343,d,trim if style==2 else S)
  B(s*(w/2-.244),h/2,d/2+.18,.516,h,.56,trim)
  if style in (1,2):B(s*(w/2-1.288),h/2,d/2+.433,.714,h,.74,base if style==1 else trim)
 B(0,.33,d*.5+.081,w,.64,.442,'6B808A')
 roof(w,d,h)
def emblem(x,y,z,s,col):
 B(x,y,z,s,.343*s,.209,col);B(x,y,z+.021,.343*s,s,.21,col)
def terrace(x,z,w,d,y=.038):
 B(x,y-.033,z,w,.06,d,'D5CCBC')
 for j in range(int(w/3)):B(x-w/2+j*3,y,z,.046,.018,d,'ADAAA0')
 for j in range(int(d/3)):B(x,y+.004,z-d/2+j*3,w,.015,.043,'B6AD9F')
def bed(x,z,w,d,foliage=True):
 B(x,.18,z,w,.36,d,'F4E8D2')
 B(x,.369,z,w-.2,.059,d-.2,'68904B')
 if foliage:
  B(x,.54,z,w-.331,.32,d-.32,'40925E')
  for j in range(round(max(w,d)/1.79)):
   D(x+R.uniform(-.345,.345)*w,.74,z+R.uniform(-.314,.314)*d,.421,.291,R.choice(['E98B49','F9C654','C9D454','ED7489']),.86,7)
# Outpatients building: white ceramic tile, glazed skywalk, bay and ambulance.
terrace(-76,-79.8,41.,32)
for x in [-91,-61]:bed(x,-66.2,5.81,1.92)
for x in [-82,-70]:
 for i in range(3):B(x+i*.642,.377,-66.81,.18,.76,.18,STEEL)
for j in range(11):
 B(-95.1+j*.665,.066,-70,.272,.033,4.183,W)
batch('HealthPlaza')
wing(35,12,4,'E8E7DE','4C9DBE',0)
B(0,8.528,6.291,9.02,17.03,1.46,SNOW)
B(0,6.168,7.133,8,11.19,.395,'247695')
for i in range(-4,5):B(i*.841,6.49,7.38,.083,10.34,.151,'9CCFD0')
for i in range(5):B(0,3.63+i*1.692,7.394,8,.09,.13,SNOW)
emblem(0,14.505,7.17,3.844,'168CE0')
B(0,4.818,8.846,11.95,.509,4.67,'1580B3')
B(0,5.121,8.846,11.98,.166,4.72,SNOW)
B(0,3.96,7.632,10.04,1.383,.451,'195889')
doors(0,7.47,4.,'3797C8')
for s in [-1,1]:
 B(s*5.409,2.315,10.545,.533,4.652,.59,'EAE6D8')
 B(s*12.16,14.494,6.041,10.57,1.916,.72,'126D9C')
sign('BlockClinic',0,3.98,7.91,'门 诊 大 厅',.77)
sign('BlockClinic',-12.16,14.52,6.482,'望 江 镇 医 院',1.12)
sign('BlockClinic',12.16,14.52,6.482,'24 H   急 诊',1.09)
register('BlockClinic',-76,-83,35,13.9,17.2,'门诊楼','hospital')
for s in [-1,1]:solid('BlockClinic',-76+s*5.409,2.31,-72.455,.533,4.65,.59)
wing(16,12,5,'DEDDD5','89BEC4')
doors(0,6.31,3.4,AQUA)
register('BlockWard',-114,-82,16,12.8,18.,'住院楼','hospital')
# Public school. Two school wings around a playground and an athletics track.
terrace(-59,-139,71,56)
B(-103,.019,-144,50,.115,62,'679B55')
block(-103,-144,50,62,'field')
cx,cz=-103,-144
def stadion(r):
 return [(cx+r*cos(j*pi+i*pi/16),cz+(12 if j==0 else -12)+r*sin(j*pi+i*pi/16)) for j in range(2) for i in range(17)]
prism(stadion(18.41),.077,.056,'C95140')
prism(stadion(12.87),.134,.037,'439653')
for i in range(6):path(stadion(13.26+i*.967),.081,.161,SNOW,.013,True)
block(cx,cz,36.8,60.77,'track')
for j in range(12):B(cx,.174,cz-20.136+j*3.68,21,.02,3.669,'509F51' if j%2 else '63AD55')
for s in [-1,1]:
 B(cx+s*10.5,.202,cz,.105,.025,43,SNOW)
 B(cx,.202,cz+21.49*s,21,.025,.12,SNOW)
 B(cx,.202,cz+16.76*s,11,.025,.12,SNOW)
 for k in [-1,1]:
  B(cx+5.5*k,.202,cz+s*19.084,.113,.025,4.74,SNOW)
  B(cx+3.26*k,1.34,cz+s*21.52,.145,2.34,.145,W)
 B(cx,2.54,cz+s*21.52,6.67,.152,.141,W)
 for i in range(-8,9):B(cx+i*.398,1.34,cz+s*22.1,.023,2.24,.023,S)
B(cx,.19,cz,21,.032,.119,SNOW)
ring(cx,cz,3.5,3.5,.21,W,.12)
for i in range(12):
 B(-125.566,.68,-164+i*3.6,.138,1.361,.129,STEEL)
 B(-125.566,3.995,-164+i*3.6,4.,.178,3.592,W)
for j in range(4):B(-124.4-j*.812,.361+j*.372,-144,1.2,.528,42,blue if j%2 else AQUA)
batch('Track')
def court(x,z):
 block(x,z,16,25,'court')
 B(x,.012,z,16.83,.162,26.44,'D3684A')
 B(x,.109,z,15.64,.076,25.3,'289285')
 for s in [-1,1]:
  B(x+s*7.15,.159,z,.111,.016,23.4,SNOW);B(x,.16,z+11.7*s,14.3,.02,.102,SNOW)
  B(x,.163,z+9.3*s,4.9,.025,4.65,'DB704B')
  ring(x,z+s*6.94,1.8,1.8,.19,W,.08)
  B(x,.196,z+s*6.94,4.9,.025,.11,W)
  B(x,1.58,z+s*12.5,.211,3.21,.201,STEEL)
  B(x,3.17,z+s*11.82,.143,.13,1.653,STEEL)
  B(x,3.286,z+s*11,1.82,1.045,.076,W)
  ring(x,z+s*10.66,.26,.26,3.066,orange,.068,12)
 B(x,.164,z,14.3,.014,.11,SNOW);ring(x,z,1.8,1.8,.174,SNOW,.09)
court(-68,-126.1)
court(32,.74)
batch('Playgrounds')
for i,(x,z,w,d,n) in enumerate([(-48,-152,43,12,4),(-67,-161,17,16,3),(-38,-131,22,14,3)]):
 ob='BlockSchool%d'%i
 wing(w,d,n,'E7D6B9','E77B2F',2)
 doors(0,d/2+.422,3.86,'EF9327')
 if i==2:
  B(0,8.312,7.51,9.5,4.92,.62,SNOW)
  D(0,8.312,7.909,1.92,.215,'233F56',1,28,True)
  D(0,8.312,8.071,1.73,.167,W,1,28,True)
  B(.494,8.3,8.18,1.031,.11,.117,NAVY)
  B(0,8.916,8.196,.128,1.336,.117,NAVY)
  B(0,4.327,7.71,9.5,1.33,.72,'C95529')
  sign(ob,0,4.324,8.166,'新 湖 中 学',.88)
 register(ob,x,z,w,d+1.32,n*3.42+.5,'教学楼','school')
for x in [-47,-29]:
 B(x,1.5,-114,1.7,3,2.03,'A04735')
 B(x,3.04,-114,1.89,.184,2.19,W)
for j in range(9):B(-52+j*.5,1.68,-114,.173,3.36,.19,WOOD)
B(-57.5,1.39,-114,10.8,2.78,.365,STONE)
sign('SchoolGate',-57.5,1.59,-113.79,'新 湖 中 学',1.2,'AD3F2A')
solid('SchoolGate',-57.5,1.39,-114,10.8,2.78,.365)
batch('SchoolGate')
# Civic hall and its public square.
terrace(45,-139,44,50)
for x in [30,60]:
 for z in [-121,-133]:bed(x,z,6.75,6.273)
for k in [-1,1]:B(45+9*k,.067,-126,.471,.046,22,'BC9675')
for j in range(4):B(45,.056,-119-j*5,20,.05,.329,'A09682')
batch('CivicSquare')
wing(34,16,4,'DFDCD1','BDB3A2')
B(0,7.18,8.567,14,14.33,1.26,'2C708D')
for i in range(-5,6):B(i*1.119,7.14,9.26,.091,14.31,.151,'9EC3C5')
for j in range(5):B(0,3.879+j*2.46,9.32,14,.133,.239,S)
for x in [-7.25,7.25]:
 B(x,7.573,9,1.41,15.22,2.44,W)
 B(x*.736,2.157,11.218,.434,4.314,.621,S)
B(0,14.518,9,15.931,1.71,2.441,W)
sign('BlockHall',0,14.521,10.341,'望 江 镇 人 民 政 府',1.068,'904935')
B(0,4.41,10.69,13.74,.36,3.11,'C68E61')
doors(0,9.379,5.,'BC8352')
register('BlockHall',45,-149,34,18.6,15.38,'镇政府','hall')
# Curved atrium at the commercial centre. Multi-storey extruded curtain wall.
terrace(66,-80,72,34.3)
for x in [46,81,96]:bed(x,-66,6,1.61)
batch('RetailPlaza')
def curtain(w,d,r,levels,accent):
 p=rounded(w,d,r,7)
 prism(p,.1,levels*4.21,'32879F')
 for j in range(levels):
  y=j*4.21+.108
  path(p,.418,y,accent,.57,True)
  path(p,.215,y+2.841,'B5D1D1',.12,True)
  for a,b in zip(p,p[1:]+p[:1]):
   x,z=a;u,v=b
   n=max(1,round(hypot(u-x,v-z)/2))
   for k in range(n):B(x+(u-x)*k/n,y+2.071,z+(v-z)*k/n,.178,4.225,.189,NAVY)
 path(p,.568,levels*4.21,accent,.762,True)
 prism(p,levels*4.21+.26,.255,W)
 path(p,.328,levels*4.21+.744,S,.63,True)
def awning(x,z,w,color):
 for j in range(12):
  B(x+(j-5.5)*w/12,3.625,z+.97,w/12,.211,2.157,W if j%2 else color)
  B(x+(j-5.5)*w/12,3.419,z+2.,w/12,.373,.137,W if j%2 else color)
curtain(51,21,7.45,4,'FF9C36')
for k in [-1,1]:
 B(k*13.337,11.26,10.671,10.416,8.568,.527,'F48236')
 for j in range(15):B(k*(8.694+j*.665),11.288,11.137,.306,8.65,.686,'F6B958')
 B(k*13.331,10.85,11.557,6.55,6.326,.23,'C84434' if k<0 else '10809E')
 sign('BlockMall',k*13.331,10.8,11.75,'影 城' if k<0 else '书 店',1.64)
 for j in range(2):
  x=k*(8.634+j*6.36)
  doors(x,10.713,4.93,'B33F24')
  awning(x,10.871,5.795,'EB5934' if j==0 else 'E7AE26')
  B(x,4.885,10.774,5.754,1.111,.369,NAVY)
  sign('BlockMall',x,4.906,11.011,(['冰室','潮玩社'] if k<0 else ['鲜花','烤面包'])[j],.831)
  B(13*k,17.54,2.13+j*3.4,8.,1.77,3.13,'CFD4DB')
  for s in [-1,1]:D(13*k+s*1.68,18.398,2.17+j*3.4,1.,.231,gray,1,16)
B(0,15.295,10.72,15.44,3.452,.676,'C75421')
sign('BlockMall',0,15.293,11.101,'橙 光 广 场',2.138)
B(0,6.4,10.841,10.,12.423,.771,'164061')
for j in range(-4,5):B(j*1.176,6.8,11.27,.074,12,.122,W)
for j in range(3):B(0,4.21+j*4.,11.295,10.096,.138,.196,W)
doors(0,11.476,7.11,'E57329')
B(0,4.012,12.428,12,.469,4.215,SUN)
register('BlockMall',66,-83,51,23.2,18.522,'橙光广场','mall',False)
solid('BlockMall',66,8.6,-83,43,17.2,21.7)
solid('BlockMall',66,8.6,-83,50.97,17.2,13.6)
solid('BlockMall',66,6,-72,10,12,1.7)
# A rippling lake, planted island, causeway, shoreline trail.
lx,lz=105,-143
def lakeside(rr,dd,n=48):
 return [(lx+rr*cos(i*tau/n)*(1+.058*sin(i*3*tau/n)),lz+dd*sin(i*tau/n)) for i in range(n)]
edge=lakeside(29,25)
A['water'].append(edge)
prism(edge,-.049,.132,'22A6C1')
path(lakeside(30,26),2.83,.096,'DFCBAC',.087,True)
path(edge,.46,.234,'E5DABC',.351,True)
for j in range(20):
 zz=-23.75+j*2.5
 w=28.4*sqrt(max(0,1-(zz/25)**2))*(1+.058*sin(3*math.asin(zz/25)))
 if j>15:
  for s in [-1,1]:solid('Lake',lx+s*(w+2.7)/2,.6,lz+zz,max(.05,w-2.7),1.2,2.58)
 else:solid('Lake',lx,.6,lz+zz,2*w,1.2,2.6)
for j in range(95):
 a=R.random()*tau;r=.9*R.random()
 B(lx+28*r*cos(a),.093,lz+25*r*sin(a),R.uniform(.47,2.45),.01,.12,R.choice(['80EBDE','8BD2E3','22CAE8']))
D(lx,lz*0+.22,lz,7.979,.566,'D7C47C',.95,24)
D(lx,.641,lz,7.521,.367,'7FB541',.97,24)
for j in range(24):
 a=R.random()*tau
 D(lx+6.72*cos(a),.98,lz+6.72*sin(a),.862,.744,R.choice(LEAF),.737,7)
 D(lx+6.76*cos(a),1.47,lz+6.76*sin(a),.423,.36,R.choice([PINK,'E88BB8','FC9A56']),.754,6)
for j in range(24):B(105,.165,-126.911+j*.49,5.47,.27,.464,'AD7948' if j%2 else 'C28D58')
for s in [-1,1]:
 B(105+2.6*s,.879,-121.496,.086,.115,11.561,'9A5337')
 for j in range(8):B(105+2.6*s,.506,-126.9+j*1.612,.157,.96,.152,'A36846')
for s in [-1,1]:B(105+s*1.84,.53,-126.94,.161,.92,.173,WOOD)
B(105,.93,-126.94,3.714,.116,.144,WOOD)
block(lx,lz,14,14,'park')
batch('Lake')
# The hotel's visible shop floor and stackable glass tower.
wing(11.5,9,3,'ED9951','FE6038')
doors(0,4.566,3.,orange)
B(0,11.94,4.538,9.55,2.313,.49,'DA4D25')
for x in [-3,3]:B(x,10.727,4.5,.22,1.621,.23,ink)
for x in [-2.9,-1.45,0,1.45,2.9]:
 star=[(x+(.587 if j%2==0 else .278)*sin(j*pi/5),11.958+(.587 if j%2==0 else .278)*cos(j*pi/5),4.852) for j in range(10)]
 shape(star+[(x,11.959,4.853)],[(10,(i+1)%10,i) for i in range(10)],SUN)
B(0,4.25,4.821,7.,1.247,.448,'98441D')
# The same localized marquee is attached to both instances in Godot.
block(0,-72,11.5,10.5,'hotel')
place('Hotel',0,-72)
for j in range(12):
 r=4.55
 p=rounded(24,19,r,5)
 prism(p,0,4,'207394' if j%3!=1 else '267D97')
 path(p,.54,.23,W if j%4==0 else 'A5D1D7',.44,True)
 path(p,.322,3.261,blue,.15,True)
 for a,b in zip(p,p[1:]+p[:1]):
  x,z=a;u,v=b;n=max(1,round(hypot(u-x,v-z)/2.37))
  for k in range(n):B(x+(u-x)*k/n,2,z+(v-z)*k/n,.131,4,.131,'9ED7DE')
 for s in [-1,1]:
  B(s*5.969,2,9.62,.771,4,.69,'E6EFE0')
  B(s*5.572,2,9.831,.18,4,.262,'F5A744')
 if j==0:doors(0,9.86,7.9,'CEB693')
 if j==11:
  prism(p,4,.514,W)
  B(0,5.943,0,13,3.13,10,STEEL)
  for h in range(5):D(0,8.1+h*1.29,0,.421-h*.072,1.29,orange if h%2 else ivory)
 place('Floor%02d'%j,0,-125,0,j*4)
block(0,-125,24,19,'tower')
# Mixed residential courtyards and a public lobby on the delivery trail.
for i,(x,z,w,d,n) in enumerate([(-79,-31,14,19,7),(-91,-5,21,13,5),(-114,-28,20,12,6),(-83,25,23,12,7),(-117,26,19,11,4),(105,5,18,13,6),(131,16,15,17,7),(83,17,17,12,6),(138,-29,17,12,5),(6,25,20,11,4),(-25,14,13,23,5),(134,32,16,8,2),(-3,-161,14,14,7),(128,-80,12,12,4),(-32,-8,21,11,3)]):
 name='BlockHome%02d'%i
 tint=['E2D5BF','E8E2D3','B2C4CE','DEE0D8','D2BFAA'][i%5]
 accent=['966D52','BF7643','53768B','B7997E'][i%4]
 wing(w,d,n,tint,accent,1)
 doors(0,d/2+.358,2.791,'9C6C4D')
 B(w*.26,3.649,d/2+.952,2.28,1.124,.192,'156175')
 sign(name,w*.26,3.676,d/2+1.082,'%02d 栋'%(i+1),.818)
 if i==0:
  # Recessed lobby. Origin at -79,-31. No collision through the open doorway.
  B(8.94,3.671,0,4.8,.32,8.72,'B28A5E')
  B(8.996,.036,0,4.62,.116,8.7,'EFE4CB')
  for s in [-1,1]:
   B(9.,1.847,4.21*s,4.75,3.694,.233,'BF9562')
   B(11.093,1.681,2.791*s,.171,3.361,2.477,'518194')
   B(11.196,1.722,1.548*s,.172,3.494,.142,STEEL)
   B(11.187,1.1,2.849*s,.152,.14,2.66,S)
   B(7.2,1.821,s*2.73,.231,2.763,2.069,'A68158')
   for a in range(3):
    for b in range(4):B(7.357,1.112+a*.481,s*(1.949+b*.49),.233,.412,.437,'ECDEBE')
   solid(name,x+8.919,1.846,z+4.21*s,4.75,3.69,.23)
   solid(name,x+11.118,1.72,z+2.869*s,.26,3.46,2.58)
  B(7.26,1.474,0,.46,2.94,2.51,'715E5C')
  for s in [-1,1]:B(7.512,1.419,s*.534,.084,2.838,1.036,'C1A994')
  B(7.267,3.051,0,.348,.379,.698,NAVY)
  sign(name,7.47,3.062,0,'↑  01',.265,SUN,pi/2)
  B(11.211,3.89,0,.51,1.074,8.59,NAVY)
  sign(name,11.514,3.943,0,'梧 桐 里   ·   1 号 楼',.636,W,pi/2)
  for k in range(3):B(9.51,3.43,(k-1)*2,2.388,.161,.327,SNOW)
  solid(name,x+9.121,3.68,z,4.726,.348,8.721)
 register(name,x,z,w,d+1.18,3.42*n+1.86,'梧桐里' if i==0 else '住宅楼')
for i,(x,z) in enumerate([(-106,-3),(-31,26),(113,28),(43,-25),(-33,-92),(105,-26)]):
 h=1.92
 for s in [-1,1]:
  B(x+s*5.161,h,z,.234,h*2,.267,WOOD)
  for k in [-1,1]:B(x+s*5.16,h,z+k*2.38,.213,h*2,.234,STEEL)
 for j in range(16):B(x-5.25+j*.7,3.76,z,.382,.163,5.629,WOOD)
 solid('Pergolas',x-5.16,1.92,z,.331,3.86,4.91);solid('Pergolas',x+5.16,1.92,z,.331,3.86,4.91)
batch('Pergolas')
# Exact movement anchors shared by map, street labels, photos and route endpoints.
for i,(title,kind,x,z,tx,tz) in enumerate([
 ('镇医院','hospital',-76,-68,-76,-83),('新湖中学','school',-38,-115,-38,-131),
 ('橙光广场','mall',66,-66,66,-83),('镇政府','hall',45,-125,45,-147),
 ('湖滨公园','park',105,-121,105,-143),('梧桐里','home',-66,-31,-72,-31),
 ('健身房','gym',.08,-16,0,0),('滨江步道','river',-142,-85,-158,-88)]):
 A['poi'].append(dict(id=104+i,name=title,kind=kind,x=x,z=z,look=[tx,tz]))
def write_atlas():
 (root/'game'/'district.json').write_text(json.dumps(A,ensure_ascii=False,separators=(',',':')),encoding='utf-8')
write_atlas()
print('ATLAS',len(A['blocks']),len(A['roads']),len(A['solid']),len(A['trees']))
# Road actors share mesh data with their parked counterparts. Car nose is +x.
def sedan(color,cab=False,van=False,bus=False):
 w=9.23 if bus else 5.04 if van else 4.34
 d=2.39 if bus else 2.03 if van else 1.849
 a=w/2;e=d/2
 y=1.22 if bus else .92
 prism(rounded(w,d,.335,3),.25,y-.28,color)
 prism(rounded(w+.036,d+.029,.331,3),.278,.141,NAVY)
 if bus or van:
  top=3.22 if bus else 2.32
  prism(rounded(w-.154,d-.055,.271,3),y-.09,top-y,color)
  prism(rounded(w-.106,d-.02,.271,3),y+.18,top-y-.52,'20405C')
  prism(rounded(w-.145,d-.154,.251,3),top-.146,.181,W)
  B(-.5,top+.12,0,1.72,.28,1.275,S)
  if bus:B(a-.033,2.581,0,.155,.485,1.827,'142739')
  else:
   B(0,top+.171,0,.37,.192,1.26,'0482CA')
   B(0,top+.183,0,.4,.196,.37,W)
  for s in [-1,1]:
   for j in range(8 if bus else 4):
    x=(j-3.5)*1.065 if bus else (j-1.5)*1.05
    B(x,top-.937,s*e,.076,1.45,.068,STEEL)
   if bus:
    B(0,.951,e*s,w-.428,.501,.051,W)
    for x in [3.14,-1.14]:
     B(x,1.486,e*s,1.236,2.429,.057,'16334A')
     B(x,1.483,s*(e+.036),.063,2.43,.047,S)
   else:
    B(-.57,1.534,s*e,2.576,1.432,.032,W)
    B(0,.679,s*e,4.512,.159,.05,'1B97C9')
    emblem(-.787,1.524,s*(e+.092),1.028,'278CD5')
 else:
  prism(rounded(4.12,1.805,.341,3),.834,.192,color,.954)
  prism(rounded(3.099,1.749,.25,3, -.159),.992,.535,'1E485D',.745,-.114)
  prism(rounded(2.283,1.365,.213,3,-.234),1.524,.09,color)
  for s in [-1,1]:
   B(-.244,1.231,s*(e-.142),.111,.553,.056,color)
   B(.98,1.042,s*(e+.032),.242,.142,.183,ink)
   B(.965,1.071,s*(e+.054),.214,.114,.17,color)
   B(-.239,1.024,s*(e-.016),2.735,.043,.055,'A3C8CC')
   for x in [-.901,.322]:B(x,.853,s*e,.217,.059,.053,STEEL)
  if cab:
   B(-.11,1.705,0,.35,.195,.755,ink)
   B(-.107,1.779,0,.31,.223,.724,'FDEAA7')
   for s in [-1,1]:
    B(0,.762,s*e,3.631,.201,.06,'008367')
    for j in range(12):B(-.834+j*.136,.748+(j%2)*.064,s*(e+.035),.123,.083,.03,W)
 for s in [-1,1]:
  B(s*a,.586,0,.041,.294,1.353,'30536B')
  B(s*(a+.037),.519,0,.092,.16,.456,'1078C3' if cab or bus else '399C74')
  B(s*(a+.096),.523,0,.011,.07,.343,S)
  for t in [-1,1]:
   B(s*(a-.018),.806,t*.607,.099,.151,.442,'FCFADD' if s>0 else 'E7361F')
   if s==1:B(a+.033,.805,t*.784,.033,.128,.124,'FFAD1D')
   x=s*(3.09 if bus else 1.632 if van else 1.325); rad=.525 if bus else .388
   D(x,rad,t*(e-.079),rad,.339,NAVY,1,12,True)
   D(x,rad,t*(e+.02),rad*.719,.158,'9DAEBA',1,12,True)
   D(x,rad,t*(e+.106),rad*.458,.057,'365065',1,6,True)
   D(x,rad,t*(e+.124),rad*.195,.063,W,1,6,True)
# Two cross-town routes, ambulance bay and bus loop
sedan('F9BF35',True); place('Taxi',-3.6,-21.7,.23)
for i,(color,z,rate,start) in enumerate([('36B4DB',-58.6,9.65,61.1),('FD7651',-53.4,-11.56,-26.04),('F5F1DD',-58.6,9.65,-85.3),('2F96D4',-53.4,-11.56,102.58),('0BA1BE',-61.32,7.4,-47.66),('FFB530',-104.,-8.42,47.),('33B0A2',-108.,8.03,-87.)]):
 name='Commuter%02d'%i; sedan(color,i==5,False,i==4)
 place(name,start,z,pi if rate<0 else 0)
 A['streams'].append(dict(name=name,z=z,v=rate,x=start,bus=i==4))
sedan('FDFBEB',False,True)
place('ParkedAmb',-86.42,-70.93)
for i,(x,z,a) in enumerate([(-9.42,-46.64,0.),(8.255,-21.24,-pi/2),(-41.6,28,pi/2),(35.89,28,pi/2),(-92,28,pi/2),(103,-70,.12),(-94,-90,pi/2),(-122,-78,pi/2),(-66,-25.714,.063),(107,28,-pi/2),(54,-123,pi/2),(34,-133,pi/2),(85,-36,pi),(16.1,15,-pi/2),(124,-20,pi),(101,-163,0),(71,-11,pi/2),(-113,-166,pi/2)]):
 if i in [15,17]:continue
 if i==4:x=-99
 if i==6:z=-94.
 if i==7:x=-125
 if i==8:x=-61.3;z=-24.273
 if i==12:z=-16.
 sedan(['2867B3','F6902A','FDF7EA','7E889E','E95144','309B9F'][i%6])
 place('ParkedW_2' if i==0 else 'ParkedE_2' if i==1 else 'ParkedCar%02d'%i,x,z,a)
# Bus shelter, modern lightbox, bicycle parking & scooters
for i,(x,z) in enumerate([(-37,-64.851),(38,-47.281),(85,-64.756)]):
 nm='BusStop%d'%i
 for s in [-1,1]:
  B(s*3.76,1.56,0,.132,3.14,.227,STEEL)
  B(s*2.89,1.87,0,1.56,2.451,.143,NAVY)
  B(s*2.89,1.856,.092,1.386,2.242,.09,'00A0B7' if s<0 else 'FED34B')
  B(s*2.89,1.856,-.092,1.386,2.242,.09,'D45D31' if s<0 else '1A73A7')
  for k in range(3):
   B(s*2.889,1.22+k*.232,.154,.923-.152*k,.087,.064,W)
  sign(nm,s*2.89,2.306,.151,'望江' if s<0 else '公交',.412,W if s<0 else NAVY)
 B(0,3.226,.231,8.5,.177,2.46,AQUA)
 B(0,2.97,.076,8.354,.517,.431,'045A77')
 B(0,1.66,0,3.989,1.748,.087,'639CAB')
 B(0,.544,.38,4.308,.153,.561,WOOD)
 for s in [-1,1]:B(s*1.81,.267,.378,.167,.527,.358,ink)
 sign(nm,0,2.972,.329,'05 路   /   '+['门诊大楼','南广场','橙光广场'][i],.344)
 sign(nm,0,2.972,-.329,'05 路   /   '+['门诊大楼','南广场','橙光广场'][i],.344,W,pi)
 place(nm,x,z,pi if i==1 else 0)
 solid(nm,x,1.378,z,8.176,2.755,1.163)
def scooter(c):
 for x in [-.568,.568]:
  D(x,.253,0,.246,.151,NAVY,1,12,True)
  D(x,.253,0,.15,.16,S,1,8,True)
 B(0,.347,0,1.174,.171,.376,c)
 B(-.339,.634,0,.728,.448,.488,c)
 B(-.35,.898,0,.761,.152,.471,NAVY)
 B(.51,.729,0,.137,.927,.212,STEEL)
 B(.63,.98,0,.22,.324,.375,c)
 B(.75,.97,0,.04,.16,.318,W)
 B(.44,1.236,0,.17,.1,.76,ink)
 for s in [-1,1]:B(.489,1.361,.33*s,.08,.27,.058,STEEL); B(.49,1.54,.333*s,.123,.11,.212,blue)
for i,(x,z,a) in enumerate([(-25,-29.,1.61),(-25.856,-29.,1.69),(26,-26,1.2),(11.32,-15.06,-2.4),(-12.,-15.24,2.),(29,-44.,2.98),(49,-68.,-.1),(52.72,-67,1.5),(-42,-118,1.5),(-43.09,-118,1.46),(-44.08,-118,1.49),(-62,-37,1.45),(123,27,2.72)]):
 scooter([SUN,'ED7578','FCFCDA',AQUA][i%4])
 place('Scooter%02d'%i,x,z,a)
# Canopy silhouettes, collar, and branching trunk; linked copies keep GLB and draw state compact.
def twig(p,q,r,c):
 a=Vector(p);b=Vector(q)
 e=(b-a).normalized();n=e.cross(Vector((1,0,0))).normalized();t=e.cross(n)
 shape([tuple(w+rr*(n*cos(k*pi/3)+t*sin(k*pi/3))) for w,rr in [(a,r),(b,r*.6)] for k in range(6)],[(k,(k+1)%6,(k+1)%6+6,k+6) for k in range(6)],c)
def plant(i):
 D(0,1.673,0,.248,3.364,CANE,.76,8)
 D(0,.411,0,.267,.824,W,.91,8)
 D(0,.118,0,.488,.234,'84654A',.65,7)
 palettes=[['5DAB4C','A6CA4C','44984C'],['267E68','6AC161','408657'],['4C993F','92B657','5BAB52'],['DC6193','FFADA4','F77D8B'],['339E59','89C452','5BBF66']]
 cols=palettes[i]
 for j in range(5):
  a=j*1.57+i*.77
  x,z=1.812*cos(a),1.812*sin(a)
  y=3.21+.3*j
  if j==4:x=0;z=0;y=5.529
  else:twig((0,1.568+.21*j,0),(x*.85,y+.33,z*.85),.154,'875039')
  x*=.77;z*=.77
  if i!=4:
   D(x,y+.021,z,1.241,1.475,cols[2],1.29,7)
   D(x,y+1.182,z,1.606,1.013,cols[0],.71,7)
   D(x,y+1.981,z,1.148,.698,cols[1],.27,7)
  else:
   D(x,y,z,1.398,1.45,cols[0],.52,8)
   for k in range(4):
    u=x+1.26*cos(1.57*k);v=z+1.26*sin(1.57*k)
    D(u,y-.419,v,.258,2.974,cols[k%3],1.72,6)
trees=[];lib={}
def tree(x,z,i=None,size=1):
 if z==-47.22:
  if x in [-29,60,72,78,51]:z=-35.8
  if x in [-22,22]:x=26.9*(1 if x>0 else -1)
 if x in (127,142) and z==35.3:z=24.73
 if x==56 and z==-39:z=-35.2
 if x==-127 and z==26:x=-128.22
 if x==-86 and z==-33:x=-88.6
 if any(hypot(x-v[0],z-v[1])<3.33 for v in trees):return
 if i is None:i=R.choice([0,1,2,0,2])
 n='Tree%03d'%len(trees);sc=size*R.uniform(.84,1.05)
 if i not in lib:
  plant(i);lib[i]=place(n,x,z); lib[i].scale=(sc,)*3
 else:copy(lib[i],n,x,z,R.random()*tau,sc)
 trees.append([x,z,sc]);A['trees'].append([x,z,round(2.128*sc,3)])
 solid(n,x,1.485*sc,z,.581*sc,2.97*sc,.581*sc)
for z in range(-175,40,8):tree(-141,z,4 if z%3==0 else 1,.975)
for x in [-129,-122,-113,-105,-97,-89,-64,-58,-46,-29,-22,22,29,51,60,72,78,94,101,111,127,135]:
 for z in [-47.22,-64.733]:
  if (x in (29,51) and z> -60) or (x==-64 and z< -60):continue
  tree(x,z,3 if x%7==0 else None,.94)
for z in [-172,-163,-154,-145,-136,-124,-116,-98,-90,-80,-72]:
 for x in [-9.51,9.51] if z<=-117 and z>=-134 else [-22.28,22.28]:
  if -136<z<-111:continue
  tree(x,z)
for x in [-129,-119,-105,-92,-84,-74,-60,-42,-29,-19,-9,0,11,20,31,55,65,83,99,115,127,142]:
 tree(x,35.3)
for z in [-39,-24,-16,-8,0,7,16,26]:
 for x in [-127,-59,56,115]:
  if x==56 and z>15:continue
  tree(x,z,3 if z==0 else None)
for x,z in [(-10.6,-27.6),(10.6,-27.7),(-20,-10),(19,-13),(17.4,6),(-16,5),(-29,-36),(29,-36),(-34,-26),(32,-26),(-22,-16),(26,-14),(-35,-16),(38,-15),(-89,-17),(-86,-33),(-91,-42),(-95,-43),(-99,-45),(-48,-24),(-47,-37),(-69,-15),(-70,-44),(-31,-86),(-32,-68),(-82,-119),(-72,-144),(-42,-142),(-129,-127),(-128,-146),(-128,-171),(-74,-175),(-44,-169),(-31,-169),(31,-116),(57,-115),(71,-125),(71,-137),(69,-151),(86,-169),(95,-172),(117,-172),(136,-160),(136,-143),(135,-129),(123,-118)]:
 tree(x,z,3 if abs(z)%4==0 else None)
for i in range(6):
 ang=i*pi*.334
 tree(105+31.1*cos(ang),-143+27.7*sin(ang),4,1.02)
# Inland furniture / background. Never block the striped paths.
for i,(x,z) in enumerate([(x,z) for x in [-118,-72,-23,23,73,112] for z in [-49.03,-62.98]]+[(x,z) for x in [-12.3,12.3] for z in [-36,-82,-103,13]]+[(x,-114) for x in (26,65,83,120)]+[(-143,z) for z in (-120,-50,21)]):
 if x==-143 and z==-120:z=-125.6
 s=1 if z<-56 else -1
 D(0,3.465,0,.119,6.94,STEEL,.642)
 D(0,.376,0,.192,.752,NAVY,.723)
 B(0,6.835,s*.99,.243,.246,2.28,NAVY)
 B(0,6.737,s*1.87,.514,.178,1.48,W)
 B(.361,4.695,0,.553,1.505,.076,'06B5AC' if i%2 else 'EC6936')
 B(.361,5.287,0,.526,.085,.144,W)
 nm='Lamp%02d'%i;place(nm,x,z);solid(nm,x,3.37,z,.347,6.74,.347)
# Raised verges, promenades and pocket gardens: shallow inlaid pavers are
# walkable. Solid elements (walls, kiosks, ping-pong tables) are registered.
def lawn(x,z,w,d,color='84B764',rnd=1.14):
 r=min(w*.317,d*.317,rnd)
 prism(rounded(w,d,r,3,x,z),-.091,.146,'9AAB93')
 prism(rounded(w-.18,d-.18,r*.912,3,x,z),.056,.016,color)
 if w*d>14:block(x,z,w,d,'lawn')
def hedge(x,z,w,d):
 col=R.choice(['A7C950','79A738','69A655'])
 B(x,.177,z,w,.273,d,'427749')
 B(x,.348,z,w-.123,.157,d-.106,col)
def tile(x,z,w,d):
 B(x,.021,z,w,.051,d,'CEBFA8')
 for i in range(int(w/1.7)):B(x-w/2+i*1.7,.047,z,.019,.012,d,'A8AAA1')
 for i in range(int(d/2)):B(x,.046,z-d/2+i*2,w,.012,.018,'A8AAA1')
# Gardens flanking the eastbound diagonal and apartment yards.
for row in [(-114,-42,25,5),(-94,-35,10,18),(-90,-25,5.7,14),(-105,-10,4,13),(-101,-40,4,8),(-106,-3,16,10),(-119,-13,10,7),(-124,3,8,7),(-74,-9,16,8),(-64,-12,7,14),(-61,-23,5,6),(-69,-42,10,5),(-96,22,5,15),(-103,26,5,16),(-61,25,6,19),(-111,34,23,3.9),(-70,33,20,4),(-33,-17,13,3.8),(-29,0,16,5),(-38,16,7,18),(-38,-39,20,5),(-33,-22,18,5),(-22,32,17,5),(-13,22,6,13),(-2,32,16,5),(18,27,5.5,16),(23,-11,7,7),(32,-15,16,3.8),(32,16,17,3.22),(44,5,4,23),(60,-8,17,9),(55,-18,20,5),(57,-38,21,9),(78,-40,6,9),(98,-17,7,17),(109,-23,14,7),(117,-15,21,4),(113,15,9,6),(93,7,4,12),(144,24,5.3,17),(94,34,26,4.7),(126,34,8,4),(70,26,6.,11),(35,-40.,18,6),(120,-35,7,12),(122,-3,6,14),(127,3,12,3),(60,15,8,4)]:
 lawn(*row)
for x in [-95,-65,-40,34,68,111]:
 tile(x,-35.96,9,1.82)
for x,z in [(-62,-12),(-75,-10),(-92,-35),(-114,-42),(-117,-13),(-124,3),(-73,33),(-111,34),(-37,16),(-38,-39),(-31,-17),(73,-40),(35,-40),(53,-38),(94,34),(111,-23),(138,34),(118,-15),(118,-3),(23,-11)]:
 hedge(x,z,4.68,1.33)
# Public campus, park walk and the east bank.
for row in [(-111,-65.1,19,2.72),(-108,-95.4,22,3.31),(-124,-84,4.6,17),(-101,-83,3,21),(-97,-144,9,6),(-76,-146,8,6),(-46,-143,22,3.16),(-33,-118,6.3,2.7),(-60,-174,38,2.027),(-26,-132,4,27),(-24,-166,4,18),(29,-122,3,15),(60,-121,4,16),(45,-161,31,2.8),(28,-167,8,8),(55,-167,19,5),(112,-93,24,6),(104,-80,6,11),(117,-71,21,4),(36,-89,5,20),(28,-73,10,5),(30,-94,10,4),(-24,-79,3,23),(-45,-81,4,23),(-39,-68,9,3),(9,-82,4,27),(-9,-82,4,27),(-1,-98,17,3),(0,-146,18,5),(-113,-112,18,2.57),(-88,-112,15,2.62),(30,-114,13,2.68),(53,-114,16,2.68),(119,-114,13,2.661),(78,-114,15,2.66)]:
 if row[0] in [-97,-101,-76]:continue
 lawn(*row,color='75B268')
for x in [-120,-111,-62,-40,29,57,72,92,117]:
 if x in [-62,72,92,117,57]:continue
 hedge(x,-65,5.6,1.14)
tile(-34,-76,14,13)
tile(0,-83,12,18)
tile(0,-141,20,5)
tile(109,-75,5,14)
tile(-128,-141,2.6,46)
# A double-line jogging trail and its kilometre marks.
seg((-143.02,-183),(-143.02,47),2.64,.041,'BF5941',.048)
for s in [-1,1]:B(-143.02+1.16*s,.083,-68,.118,.028,230,W)
for z in range(-178,45,7):
 for s in [-1,1]:B(-143.02+.192*s,.093,z,.107,.028,.81,W,.58*s)
for i in range(28):
 B(-140,.153,-186+i*8.5,.78,.209,3.15,gray)
 hedge(-140,-186+i*8.5,.79,2.86)
# Field lights, a perforated school fence and stands.
for x in [-125,-82]:
 for z in [-169,-119]:
  D(x,6.419,z,.123,12.81,STEEL,.724,9)
  B(x,12.81,z,2.89,1.47,.177,gray)
  for j in range(5):
   for k in [-1,1]:B(x+(j-2)*.57,12.804+k*.32,z+.101,.503,.532,.129,W)
  solid('TownParks',x,6.4,z,.281,12.8,.281)
for k in range(19):
 x=-127+k*3.36
 B(x,1.42,-112,.119,2.79,.144,'449789')
 if k<18:
  for y in [.39,1.38,2.66]:B(x+1.692,y,-112,3.39,.066,.079,'539A89')
  for j in range(5):B(x+.56*(j+1),1.511,-112,.036,2.223,.036,'519278')
solid('TownParks',-96.7,1.37,-112,60.5,2.74,.2)
# Walking loops, wavelet glints and the small planted island.
for x,z in [(74,-140),(72,-150),(100,-171),(119,-172),(136,-149),(128,-162),(128,-126),(132,-119)]:
 lawn(x,z,5,4,'80AC55')
for s in [1,2,3]:
 path(lakeside(29.21+.285*s,25.25+.273*s),.053,.164,'BF9E6B',.038,True)
for i in range(0,360,8):
 a=i*pi/180
 if abs(i-90)<15:continue
 u=lx+34*cos(a)*(1+.046*sin(3*a));v=lz+30*sin(a)
 if v< -175.1 or u>138:continue
 D(u,-.01,v,2.32,.221,'7FAF58',.98,9)
 for j in range(3):
  x=u+1.323*cos(j*2.1);z=v+1.426*sin(j*2.1)
  D(x,.391,z,.771,.564,R.choice(LEAF),.78,8)
  D(x,.785,z,.39,.34,R.choice(['FFE58F',PINK,'FF795B']),.67,6)
for k in range(5):
 x=lx+3.77*cos(k*tau/5)
 z=lz+3.77*sin(k*tau/5)
 D(x,2.21,z,.31,3.12,CANE,.77)
 for i in range(8):
  a=tau*i/8
  D(x+1.68*cos(a),3.456,z+1.68*sin(a),.471,3.734,R.choice(['569D43','8AB449','6D9947']),1.26,7)
 D(x,5.43,z,2.104,2.16,'6CAC4F',.44,9)
# Pedestrian approach lights and tree grates. Every grate stays after uprooting its tree.
for x,z,_ in trees:
 if abs(z+144)<32 and x>66:continue
 D(x,.078,z,.69,.079,'879497',1,8)
 D(x,.131,z,.561,.039,'89684B',1,8)
for z in [-15.26,-37.7,-25.6]:
 for s in [-1,1]:B(11.7*s,.053,z,2.947,.027,.29,'E4BD59')
batch('TownParks')
# Apartment courtyards: roofed covered entrance, cycle storage, lawn approach.
for n,(x,z) in enumerate([(-65,-35.77),(-65,-26.23),(101,14)]):
 B(x,1.101,z,.44,2.202,.476,'685D50')
 D(x,2.486,z,.221,.74,W,1)
 B(x,2.942,z,.881,.145,.77,'625549')
 hedge(x-2.1,z,3.79,.954)
 solid('Estate',x,1.45,z,.44,2.9,.51)
for i in range(4):
 x=-75+i*1.21
 B(x,1.017,-41.47,1.181,2.034,.661,'157D88')
 for j in range(3):B(x,.384+.633*j,-41.094,1.04,.591,.121,'39AEB8')
B(-73.17,2.263,-41.471,5.1,.56,.764,'146275')
sign('Estate',-73.18,2.262,-41.021,'梧 桐 里   快 递 柜',.435)
solid('Estate',-73.17,1.13,-41.47,5.07,2.3,.78)
batch('Estate')
# Street stalls, sunscreen umbrellas and storefronts to break up broad pavements.
def booth(color):
 B(0,.473,0,3.58,.945,1.76,WOOD)
 for x in (-1.59,1.59):
  for z in (-.721,.721):B(x,1.67,z,.068,2.41,.078,STEEL)
 for j in range(10):
  col=color if j%2 else W
  B(-1.806+j*.403,2.811,0,.406,.149,2.821,col)
  B(-1.806+j*.403,2.638,1.322,.406,.261,.166,col)
  B(-1.806+j*.403,2.638,-1.322,.406,.261,.166,col)
 B(0,1.021,0,3.742,.198,1.901,'EDD1AD')
 for j in range(4):
  x=-1.345+j*.89
  B(x,1.163,0,.872,.162,1.522,'DFA46D')
  for k in range(5):D(x+R.uniform(-.206,.206),1.337,k*.243-.49,.146,.252,[SUN,'E94925','B7D442','ED995D'][j])
for i,(x,z,a) in enumerate([(28,-37.8,0),(33,-37.8,0),(38,-37.8,0),(-40,-19.,.15),(-45.63,-19.,.15),(40,-67.,-.2),(98,-66.,.2)]):
 nm='Kiosk%02d'%i
 booth([orange,AQUA,SUN,'2785BF','EC7342'][i%5])
 place(nm,x,z,a);solid(nm,x,1.14,z,3.76,2.28,1.954)
def retail(w,hue,word,n):
 wing(w,9,2,'DFD0B6',S,2)
 awning(-w/4,4.944,w*.42,hue)
 awning(w/4,4.944,w*.42,hue)
 for j in [-1,1]:doors(j*w/4,4.815,w*.32,NAVY)
 B(0,4.82,4.798,w,1.651,.476,hue)
 sign(n,0,4.806,5.11,word,1.035)
for i,(x,z,w,c,title) in enumerate([(-36,-42.77,15,'287CAF','飞 轮 车 铺'),(54,-43.,16,'1A8271','江 畔 鲜 生'),(75,-43,16,'BE4855','麦 香 烘 焙'),(84,-12,16,'2A649B','小 镇 便 利 店'),(99,-26,13,'317985','桥 北 眼 镜'),(30,-88.,15,'C07637','黄 金 牛 肉 面'),(110,-84.,12,'207386','时 光 影 院'),(92,-162,12,'146B91','湖 畔 书 社')]):
 if i in [4,5,7]:continue
 nm='BlockRetail%d'%i
 retail(w,c,title,nm)
 register(nm,x,z,w,10.,7.11,title.replace(' ',''),'store')
# Small recreational court kiosks, wayfinding and a civic trophy art installation.
for n,(x,z,a) in enumerate([(-37,-89,0),(-37,-94,0),(41,-16,.13),(28,-23,-.12),(-108,1,0)]):
 B(0,.795,0,2.772,.106,1.56,'22639D')
 B(0,.863,0,2.765,.029,.049,W)
 B(0,.949,0,.052,.29,1.584,W)
 for s in [-1,1]:
  B(s*1.16,.399,0,.097,.786,1.28,STEEL)
  B(0,.849,s*.762,2.75,.041,.056,W)
 nm='Table%d'%n
 place(nm,x,z,a);solid(nm,x,.455,z,2.76,.91,1.56)
for n,(x,z,a,word,word2) in enumerate([(-6.543,-26.525,0,'梧桐里  ←','医院  ↑'),(6.542,-35.,0,'学校  ↖','商场  ↗'),(-23.111,-62.,pi/2,'新湖中学  ↑','门诊  →'),(23.16,-62.,-pi/2,'湖滨  ↑','政府  ←'),(42,-113.16,0,'镇政府  ↑','湖滨公园  →'),(-30,-112.25,0,'新湖中学  ↑','江岸  ←')]):
 nm='Post%d'%n
 D(0,1.678,0,.079,3.41,NAVY,1,8)
 for k,wording in enumerate([word,word2]):
  B(0,3.105-k*.616,0,2.722,.604,.154,W)
  B(0,3.105-k*.616,.086,2.673,.532,.047,'157292' if k==0 else '26815D')
  sign(nm,0,3.106-k*.616,.132,wording,.368)
  B(0,3.105-k*.616,-.086,2.673,.532,.047,'157292' if k==0 else '26815D')
  sign(nm,0,3.106-k*.616,-.132,['望 江 镇','健身房  ↑'][k] if n<2 else ['江滨步道','主干道  →'][k],.368,W,pi)
 place(nm,x,z,a);solid(nm,x,1.7,z,.21,3.42,.21)
# Skyline green belt: deeper, varied background beyond roads and roofline.
for i in range(67):
 x=-144+i*4.84
 for z in [-193.,56.86]:
  a=R.uniform(1.9,4.11);h=R.uniform(4.23,8.8)
  D(x,h*.47,z,a,h,R.choice(LEAF),.56,7)
  D(x,h*.93,z,a*.671,h*.43,R.choice(LEAF),.137,8)
for j in range(34):
 x=-140+j*9.78
 for z in [-206,73]:
  w=R.uniform(7.4,13.3);h=R.uniform(6.7,22)
  B(x,h*.5,z,w,h,12,R.choice(['B4C2C1','C7BCAB','AEAFA2','6F8FA1']))
  for k in range(int(h/3.2)):B(x,2.1+3.222*k,z,w+.302,1.42,12.31,'527789')
for j in range(29):
 z=-187+j*8.312
 for x in [-191,160]:
  D(x,2.8,z,5.16,9.31,'428565',.463,7)
  D(x,8.3,z,3.97,4.78,'669853',.132,8)
B(30,-.68,0,350,.771,700,'708A60')
B(16,-.74,0,341,.422,838,'7F9C67')
B(198,-.674,-46,97,.762,389,'659966')
B(-238,-.81,-44,104,.971,570,'72955C')
batch('GreenBelt')
# Skyline cutouts and moving-cloud backdrops beyond reachable city.
for j in range(90):
 a=j*tau/90
 x=231*cos(a);z=-64+209*sin(a);h=R.uniform(9,63);w=R.uniform(12,26)
 if -2.87<a-pi< -2.51:continue
 B(x,h/2-2,z,w,h,w,R.choice(['8FA8B3','90B2BD','81A2AD','647D92','8E9EB0']))
 B(x,h-2,z,w*.66,4.,w*.71,'ABBCBC')
 for k in range(2,round(h),4):B(x,k-2,z,w+.34,.46,w+.36,'93A9B5')
batch('Distance')
write_atlas()
print('FINAL',len(bpy.data.objects),len(A['solid']),len(A['trees']))
bpy.context.preferences.filepaths.save_version=0
for screen in bpy.data.screens:
 for area in screen.areas:
  if area.type=='VIEW_3D':
   area.spaces.active.region_3d.view_location=(0,67,1.7)
   area.spaces.active.region_3d.view_distance=255
   area.spaces.active.clip_end=1600
   area.spaces.active.shading.color_type='VERTEX'
bpy.ops.wm.save_as_mainfile(filepath=str(root/'art'/'Wangjiang.blend'))
bpy.ops.export_scene.gltf(filepath=str(root/'game'/'town.glb'),export_format='GLB',export_yup=True)
