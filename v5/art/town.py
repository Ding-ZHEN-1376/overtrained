"""Breaker Bay. Instanced scenery authored as coloured geometry in metres."""
import bpy,math,pathlib,random
from math import cos,sin,pi
from mathutils import Vector
R=random.Random(15)
root=pathlib.Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
m=bpy.data.materials.new('Enamel');m.use_nodes=True
bs=m.node_tree.nodes.get('Principled BSDF')
col=m.node_tree.nodes.new('ShaderNodeVertexColor');col.layer_name='Paint'
m.node_tree.links.new(col.outputs['Color'],bs.inputs['Base Color'])
bs.inputs['Roughness'].default_value=.8
verts=[];faces=[];colors=[]
def batch(name,p=(0,0,0)):
 mesh=bpy.data.meshes.new(name)
 mesh.from_pydata(verts,[],faces);mesh.update()
 attr=mesh.color_attributes.new(name='Paint',type='BYTE_COLOR',domain='CORNER')
 pal={c:[(int(c[i:i+2],16)/255)**1.55 for i in [0,2,4]]+[1] for c in set(colors)}
 attr.data.foreach_set('color',[a for f,c in zip(faces,colors) for i in f for a in pal[c]])
 mesh.materials.append(m)
 o=bpy.data.objects.new(name,mesh)
 o.location=(p[0],-p[2],p[1])
 bpy.context.collection.objects.link(o)
 verts.clear();faces.clear();colors.clear()
def shape(v,f,c):
 n=len(verts)
 verts.extend((x,-z,y) for x,y,z in v)
 faces.extend(tuple(i+n for i in t) for t in f)
 colors.extend([c]*len(f))
def box(x,y,z,w,h,d,c,r=0):
 v=[(x+u*w*cos(r)/2-t*d*sin(r)/2,y+j*h/2,z+u*w*sin(r)/2+t*d*cos(r)/2) for j in [-1,1] for u,t in [(-1,-1),(1,-1),(1,1),(-1,1)]]
 shape(v,[(0,1,2,3),(7,6,5,4),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)],c)
def disk(x,y,z,r,h,c,k=.9,n=8,wheel=False):
 v=[]
 for j in [0,1]:
  for i in range(n):
   t=(i+.5)*2*pi/n
   a,b,d=r*cos(t)*[1,k][j],h*(j-.5),r*sin(t)*[1,k][j]
   v.append((x+a,y+d,z-b) if wheel else (x+a,y+b,z+d))
 shape(v,[tuple(range(n)),tuple(reversed(range(n,n*2)))]+[(i,i+n,(i+1)%n+n,(i+1)%n) for i in range(n)],c)
ivory='FFEDD2';blue='294462';ink='1A2842';glass='317491';gold='FFBA37';orange='FF5D39';mint='50DCCD';ice='A8DBE4';pink='F08376';gray='A0B1BC';green='76BC66'
def car(c):
 box(0,.54,0,4.3,.52,1.86,c)
 box(-.13,.857,0,3.84,.17,1.83,c)
 box(-.19,1.16,0,2.49,.55,1.67,blue)
 box(-.25,1.47,0,2.45,.119,1.79,c)
 for s in [-1,1]:
  box(-.18,1.19,s*.835,.09,.58,.045,c)
  box(-.19,.94,s*.84,2.5,.05,.04,ice)
  box(.81,1,s*1.002,.26,.11,.2,c)
  box(s*2.15,.46,0,.102,.14,1.86,ink)
  box(s*2.15,.712,0,.107,.154,1.56,ivory if s>0 else orange)
  for t in [-1,1]:
   disk(s*1.32,.392,t*.825,.412,.33,ink,1,12,True)
   disk(s*1.32,.392,t*.825,.214,.351,gray,1,8,True)
   disk(s*1.32,.392,t*.825,.115,.361,ink,1,8,True)
def house(w,d,n,c,style):
 h=n*3.4
 box(0,h/2,0,w,h,d,c)
 for i in range(n):
  y=i*3.4+1.57
  for s in [-1,1]:
   for j in range(int(w/2.73)):
    x=(j-(int(w/2.73)-1)/2)*2.71
    box(x,y,s*d/2,2.17,2.02,.16,blue)
    box(x,y+.19,s*(d/2+.09),1.96,1.39,.05,R.choice([glass,glass,ice,'5084A2']))
    if style==1:box(x,y-1,s*(d/2+.21),2.4,.18,.76,ivory)
   for j in range(int(d/2.72)):
    box(s*w/2,y,(j-(int(d/2.72)-1)/2)*2.71,.14,1.83,1.98,R.choice([glass,blue,glass]))
  if style!=2:box(0,y+1.73,0,w+.36,.24,d+.42,ivory if style==1 else blue)
 box(0,h+.09,0,w+.57,.3,d+.59,ivory)
 if style==0:
  box(0,h+.33,0,w,.28,d,orange)
  for s in [-1,1]:
   for j in range(11):
    box((j-5)*w/11,2.61,s*(d*.5+.48),w/11,.37,1.18,orange if j%2==0 else ivory)
   box(s*(w*.5+.5),2.61,0,1.14,.37,d,orange)
 elif style==1:
  disk(-w*.24,h+1.18,0,1.77,2.1,blue,1)
  disk(-w*.24,h+2.66,0,1.93,.93,gold,.05)
 elif style==2:
  for s in [-1,1]:
   for t in [-1,1]:box(s*w*.49,h*.5,t*d*.49,.53,h+1,.58,ivory)
  disk(0,h+2,0,w*.25,4,blue,.2)
 else:box(0,h+.74,0,w*.42,1.5,d*.58,gray)
 box(0,1.24,d*.5+.16,1.56,2.48,.21,ink)
 box(0,1.5,d*.5+.28,1.39,1.51,.08,glass)
car(gold);batch('Taxi',(-3.6,0,-21.7))
bpy.context.collection.objects['Taxi'].rotation_euler.z=.23
house(11.5,9,3,'F77B47',0)
for x in [-3,3]:box(x,11,4.5,.22,2,.23,ink)
box(0,12.3,4.5,8.34,1.86,.52,orange)
for x in [-2.7,-1.35,0,1.35,2.7]:disk(x,12.3,4.5,.42,.65,ivory,1,5,True)
batch('Hotel',(0,0,-72))
# A destructible office tower, each story has its own pivot.
for j in range(12):
 box(0,2,0,24,4,19,'336984')
 box(0,.23,0,24.6,.48,19.6,ivory)
 for i in [-1,1]:
  box(0,3.7,9.52*i,24,.6,.174,blue)
  for x in range(-11,12,2):
   box(x,2,i*9.58,1.68,2.52,.16,R.choice(['214162','458CA1','75BCC8',glass]))
   box(x+.95,2,i*9.61,.184,4,.25,ivory)
  for z in range(-8,9,2):box(i*12,2,z,.29,3.6,1.86,blue)
  box(9*i,2,0,1.22,4,20.1,orange)
 if j==11:
  box(0,4,0,25,.82,20,ivory)
  box(0,5.68,0,13,3,11,blue)
  for h in range(5):disk(0,7.82+h*1.29,0,.46-h*.07,1.29,orange if h%2 else ivory)
 batch('Floor%02d'%j,(0,j*4,-125))
box(0,-1,-57,276,1.9,290,green)
box(0,-.08,-57,22,.16,290,'52617B')
for x in [-1,1]:
 box(x*13,-.03,-57,4,.17,290,'CBD1CB')
 box(x*11,.016,-57,.21,.07,290,ivory)
 for i in range(-195,86,6):
  if i<-26 or i>13:
   box(x*5.4,.012,i,.14,.024,3,ivory)
   box(x*.19,.013,i,.109,.026,6,gold)
 for a in [55,104]:
  box(x*a,-.041,-57,13,.1,290,'64758B')
  for j in range(-193,80,7):box(x*a,.022,j,.19,.02,3,ivory)
for z in [32,-32,-55,-97,-151]:
 box(0,-.01,z,276,.072,11,'596A81')
 for i in range(-133,134,6):box(i,.03,z,3,.015,.155,ivory)
 for t in [-1,1]:
  for j in range(-9,10): box(j,.04,z+4.46*t,.47,.026,1.5,ivory)
# Curb cuts, forecourt paving and a set-down bay in front of the club.
for i in range(26):
 for j in range(6):
  box(i-12.5,.046,-12.5-j,.988,.104,.988,['ABAFAE','A0ABB3','B1B9B5'][(i*13+j)%3])
for i in [-1,1]:
 box(i*6.66,.098,-17.94,8.65,.118,.226,ivory)
 box(i*7,.15,-17.829,5.59,.094,.256,gold)
 for j in range(20):disk(i*(2.6+j*.39),.11,-16.76,.071,.031,gold,1,10)
 for j in range(3):
  x=i*(3.45+j*3)
  disk(x,.452,-17.13,.108,.87,ink,1)
  disk(x,.774,-17.13,.116,.115,gold,1)
 bay=-20.68 if i>0 else -46.74
 box(8*i,.021,bay,.114,.028,5.11,ivory)
 for z in [bay-2.6,bay+2.6]:box(9.42*i,.023,z,2.82,.034,.116,ivory)
for j in range(-6,7):box(j*.37,.018,-19.65,.22,.027,2.86,ivory)
for z in [-20.01,-23.46]:box(-3.874,.023,z,4.72,.028,.114,ivory,-.21)
batch('Avenues')
# Corner cafes with recessed glazing, fins, kickplates, entrance, awnings and projecting signs.
for s in [-1,1]:
 for zi in [-22.7,-42.8]:
  accent=(orange if s<0 else '068471') if zi>-30 else ('DC3534' if s<0 else '284693')
  x=19.4*s
  box(x,2.52,zi,7.9,5.04,8.31,ivory)
  box(x,4.94,zi,8.41,.412,8.74,ink)
  box(x,3.949,zi,8.23,1.09,8.58,accent)
  box(x,3.29,zi,8.41,.224,8.77,ivory)
  for j in range(4):
   z=zi-3+j*2
   box(s*15.379,1.58,z,.21,2.891,1.97,blue)
   box(s*15.214,1.781,z,.172,2.31,1.745,glass if j%2 else '4399A3')
   box(s*15.07,2.461,z,.114,.07,1.761,ivory)
   box(s*15.07,.481,z,.211,.181,1.961,ink)
   box(x-3+j*2,1.62,zi+4.153,1.932,2.939,.233,blue)
   box(x-3+j*2,1.658,zi+4.289,1.74,2.68,.111,'348293')
   box(x-3+j*2,2.391,zi+4.353,1.785,.067,.124,ivory)
   box(x-3+j*2,.272,zi+4.353,1.98,.294,.223,accent)
  for j in range(18):
   z=zi-4.+j*.47
   c=ivory if j%2 else accent
   box(14.63*s,3.19,z,1.284,.148,.471,c)
   box(14.02*s,3.029,z,.138,.311,.471,c)
   box(x-4+j*.47,3.19,zi+4.923,.471,.148,1.192,c)
   box(x-4+j*.47,3.029,zi+5.474,.471,.311,.14,c)
  for j in [-1,1]:
   box(15*s,1.62,zi+4.134*j,.41,3.204,.284,ivory)
  box(14.132*s,4.12,zi+3.764,2.349,1.041,.316,ink)
  box(14.132*s,4.12,zi+3.942,2.234,.872,.111,accent)
  for j in range(4):
   box(s*(15.68+j*.122),1.89,zi+4.44,.071,2.611,.108,'BE804A')
  batch(('West' if s<0 else 'East')+('Shop' if zi>-30 else 'Jobs'))

for s in [-1,1]:
 for i in range(10):
  z=6-i*15
  if abs(z)>12 and min(abs(z-n) for n in [-32,-55,-97,-151])>7:
   car(R.choice([orange,mint,ivory,blue,pink,gold]))
   batch('Parked%s_%s'%('E' if s>0 else 'W',i),(s*9.417 if i==2 else s*8,0,(-20.68 if s>0 else -46.74) if i==2 else z))
   if i==2:bpy.context.scene.objects['Parked'+('W' if s<0 else 'E')+'_2'].rotation_euler.z=pi/2
 for row,(x,w) in enumerate([(25,14),(41,11),(74,20),(119,17)]):
  for j,z in enumerate([53,9,-12,-43,-74,-84,-113,-134,-172]):
   if row>1 and j in [4,6]:continue
   if R.random()<.14 or (row==0 and j==3):continue
   house(w,8 if j in [4,5] else 13,R.choice([2,3,4,5] if row<2 else [4,7,9,12,14]),R.choice([orange,ice,pink,ivory,'55BFB0','F1BA4A','637DAB']),R.randrange(4))
   batch('Block%03d'%len(bpy.data.objects),(s*x,0,z))
 for j in range(-186,78,9):
  if min(abs(j-n) for n in [-32,-55,-97,-151])<6:continue
  x=(16.3 if abs(j)<13 else 14)*s
  if -48<j<-18:continue
  if j%2:
   disk(x,1.8,j,.24,3.6,'785245')
   disk(x,4,j,1.98,3.33,R.choice(['6BD16E','1AA576','B3D951']),.34)
   disk(x,5.81,j,1.23,2.54,'74CF62',.05)
  else:
   disk(x,3,j,.135,6,blue)
   box(x-s*.96,6,j,2,.21,.18,ink)
   box(x-s*1.56,5.93,j,.93,.23,.5,ivory)
   box(x,4,j,.09,1.7,.85,orange)
  batch(('Pine' if j%2 else 'Lamp')+str(len(bpy.data.objects)))
 for j in range(40):
  a=j*pi/40
  disk(s*235*sin(a),6,-60+231*cos(a),R.uniform(15,32),R.uniform(30,85),'72A6B4',.12,7)
 for x in [s*35,s*90,s*117]:
  for z in [-172,-124,-78,-17,8,53]:
   for t in [-1,1]:
    box(x,.04,z+8*t,29,.09,1.97,gray)
    batch('Pavement'+str(len(bpy.data.objects)))
    for dx in [-10,-5,0,5,10]:
     h=R.uniform(3.6,6.5)
     disk(x+dx,h*.29,z+9.6*t,.163,h*.62,'905742')
     disk(x+dx,h*.72,z+9.6*t,h*.34,h*.66,R.choice(['2E9D6D','419563','72BC78']),.6)
     disk(x+dx,h*1.02,z+9.6*t,h*.21,h*.41,'A6CD5D',.04)
     batch('Tree'+str(len(bpy.data.objects)))
 for z in [-134,-84,-11,41]:
  box(s*91,.01,z,9,.16,18,ivory)
  box(s*91,.099,z,8,.045,17,'49D3DD')
  for t in [-1,1]:box(s*91+2*t,.125,z,.17,.012,17,ivory)
 for z in [-112,-20,46]:
  box(s*63,.03,z,7,.11,28,gray)
  for j in range(8):box(s*63,.1,z-11+j*3,6,.05,.17,ivory)
 box(s*137,.17,-57,2,.52,290,ivory)
 for z in [-55,32,-151]:box(s*152,.05,z,32,.6,5,'AD795F')
 batch('BayWest' if s<0 else 'BayEast')
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(root/'art'/'BreakerBay.blend'))
# V4 archive only. Do not overwrite the V5 district.
bpy.ops.export_scene.gltf(filepath=str(root/'art'/'BreakerBay.glb'),export_format='GLB',export_yup=True)
