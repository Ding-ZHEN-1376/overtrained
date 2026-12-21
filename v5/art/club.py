"""Breakwater Athletic Club. Original metric parts with separate pivots for each moving assembly."""
import bpy,math,pathlib,random
from mathutils import Vector as V
from math import sin,cos,pi
base=pathlib.Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
random.seed(3)
navy='14243A';steel='344657';iron='536779';silver='ACBFCE';chalk='EFE8D8';teal='067974';foam='15ADA0';gold='FFAE28';fire='F45925';grip='0F1926';cyan='6CF0D0';white='FFF5D7';oak='BF8152';orange='FF732C';rubber='202938'
def conv(a):return (a[0],-a[2],a[1])
mats={}
def material(c):
 if c not in mats:
  m=bpy.data.materials.new(c)
  m.use_nodes=True
  v=[(int(c[j:j+2],16)/255.)**2.2 for j in [0,2,4]]+[1.]
  m.diffuse_color=v
  bs=m.node_tree.nodes.get('Principled BSDF')
  bs.inputs['Base Color'].default_value=v
  bs.inputs['Roughness'].default_value=.34 if c in [silver,iron] else .64
  bs.inputs['Metallic'].default_value=.55 if c in [silver,iron] else .06
  if c in [cyan,white]:
   bs.inputs['Emission Color'].default_value=v
   bs.inputs['Emission Strength'].default_value=1.15
  mats[c]=m
 return mats[c]
verts=[];faces=[];colors=[]
def batch(name,at=(0,0,0),edge=.006):
 me=bpy.data.meshes.new(name)
 me.from_pydata([conv(p) for p in verts],[],faces);me.update()
 pal=list(dict.fromkeys(colors))
 for c in pal:me.materials.append(material(c))
 me.polygons.foreach_set('material_index',[pal.index(c) for c in colors])
 ob=bpy.data.objects.new(name,me)
 bpy.context.collection.objects.link(ob);ob.location=conv(at)
 if edge:
  mod=ob.modifiers.new('Edge highlights','BEVEL')
  mod.width=edge;mod.segments=2;mod.use_clamp_overlap=True;mod.harden_normals=True
  mod=ob.modifiers.new('Panel normals','WEIGHTED_NORMAL');mod.keep_sharp=True
 verts.clear();faces.clear();colors.clear()
 return ob
def shape(v,f,c):
 n=len(verts)
 verts.extend(v)
 faces.extend(tuple(i+n for i in face) for face in f)
 colors.extend([c]*len(f))
def beam(a,b,w,h,c,side=(1,0,0)):
 a,b=V(a),V(b)
 k=(b-a).normalized()
 side=V(side)
 if abs(side.dot(k))>.98:side=V((0,0,1))
 u=k.cross(side).normalized()
 v=u.cross(k).normalized()
 shape([p+u*s*h*.5+v*t*w*.5 for p in [a,b] for t,s in [(-1,-1),(1,-1),(1,1),(-1,1)]],[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],c)
def B(x,y,z,w,h,d,c):beam((x,y-h/2,z),(x,y+h/2,z),w,d,c)
def pipe(a,b,r,c,n=16,r2=None):
 a,b=V(a),V(b);k=(b-a).normalized()
 u=k.orthogonal().normalized();v=k.cross(u)
 points=[p+(u*cos(i*2*pi/n)+v*sin(i*2*pi/n))*rad for p,rad in [(a,r),(b,r2 or r)] for i in range(n)]
 shape(points,[tuple(reversed(range(n))),tuple(range(n,2*n))]+[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)],c)
def X(x,y,z,w,r,c,n=20):pipe((x-w/2,y,z),(x+w/2,y,z),r,c,n)
def Y(x,y,z,w,r,c,n=20):pipe((x,y-w/2,z),(x,y+w/2,z),r,c,n)
def Z(x,y,z,w,r,c,n=20):pipe((x,y,z-w/2),(x,y,z+w/2),r,c,n)
def pad(x,y,z,w,h,d,c=teal):
 # rounded multi-ring upholstery, contrasting seam and underside
 points=[];fs=[];n=20
 for l,(a,b) in enumerate([(-.5,.86),(-.31,.995),(.23,1),(.44,.942),(.5,.81)]):
  for i in range(n):
   t=2*pi*i/n
   points.append((x+math.copysign(abs(cos(t))**.48,cos(t))*w*.5*b,y+a*h,z+math.copysign(abs(sin(t))**.48,sin(t))*d*.5*b))
  if l:
   for j in range(n):
    k=(l-1)*n
    fs.append((k+j,k+j+n,k+(j+1)%n+n,k+(j+1)%n))
 fs.extend([tuple(range(n)),tuple(reversed(range(4*n,5*n)))])
 shape(points,fs,c)
def wheel(x,y,z,r=.091):
 X(x,y,z,.074,r,grip)
 X(x,y,z,.08,r*.76,iron)
 X(x,y,z,.09,r*.41,gold)
 X(x,y,z,.101,r*.21,silver,6)
def plate(x,y,z,r,c,thick=.055,n=32):
 X(x,y,z,thick,r,grip,n)
 X(x,y,z,thick+.005,r*.925,c,n)
 X(x,y,z,thick+.011,r*.822,rubber,n)
 X(x,y,z,thick+.013,r*.675,steel,n)
 X(x,y,z,thick+.015,r*.554,navy,n)
 X(x,y,z,thick+.018,r*.26,silver,n)
for index,(r,c) in enumerate([(.071,foam),(.081,cyan),(.091,gold),(.096,fire),(.105,orange)]):
 X(0,0,0,.294,.015,silver)
 for j in range(10):X(.011*j-.049,0,0,.004,.0156,iron)
 for s in [-1,1]:
  X(.11*s,0,0,.068,r,grip,12)
  X(.116*s,0,0,.065,r*.87,c,12)
  X(.119*s,0,0,.063,r*.737,rubber,12)
  X(.13*s,0,0,.046,r*.59,navy,12)
 batch('Dumb'+str(index),(-6.+index*.45,1.,6.),.001)
for s in [-1,1]:
 for z in [-.205,.205]:
  B(1.13*s,.045,z,.137,.083,.19,navy)
  B(1.13*s,.047,z,.145,.018,.196,fire)
 B(1.13*s,.108,0,.084,.093,.64,iron)
 beam((1.13*s,.12,-.27),(1.13*s,.806,.05),.09,.092,steel)
 Y(1.13*s,.8,.05,.032,.066,orange)
for k in [-1,1]:
 y=.516+k*.154
 B(0,y,k*.166,2.27,.064,.29,steel)
 B(0,y+.02,k*.166,2.26,.044,.267,navy)
 for j in range(10):
  x=(j-4.5)*.219
  for a in [-1,1]:
   B(x+.079*a,y+.052,k*.166,.036,.033,.241,rubber)
  for a in [-1,1]:Z(x+.045*a,y,k*.32,.012,.013,silver,6)
  B(x,y-.036,k*.311,.164,.024,.017,[foam,cyan,gold,fire,orange][j//2])
batch('FreeRack',(-5.,0.,5.))
for idx in range(3):
 X(0,0,0,2.22,.023,silver)
 for s in [-1,1]:
  X(s*.425,0,0,.228,.024,iron)
  X(s*.9,0,0,.398,.036,iron)
  for j in range(1+idx):
   plate(s*(.765+j*.075),0,0,.221-j*.013,[fire,foam,gold][j])
  X(s*(.84+idx*.075),0,0,.044,.069,orange)
  X(s*1.132,0,0,.042,.038,navy)
 batch('Olympic'+str(idx),(idx*2.7,1.46,1),.0022)
for s in [-1,1]:
 x=.624*s
 B(x,.064,0,.105,.112,1.93,steel)
 for z in [-.814,.55]:
  B(x,.032,z,.19,.064,.29,grip)
  B(x,1.156,z,.091,2.26,.094,fire)
  B(x,2.302,z,.111,.068,.116,grip)
  for j in range(20):
   Z(x,.434+j*.085,z,.106,.014,navy,10)
  for y in [.245,1.886,2.176]:Z(x,y,z,.126,.02,silver,6)
 B(x,2.158,-.153,.106,.1,1.531,navy)
 B(x,.724,-.127,.066,.094,1.414,steel)
 B(x,.78,-.127,.074,.035,1.405,rubber)
 B(x,1.348,-.172,.106,.092,.258,navy)
 B(x,1.39,-.061,.096,.092,.035,silver)
 B(x,1.39,-.285,.116,.21,.086,navy)
 for j in range(3):
  y=.393+j*.54
  X(s*.79,y,.55,.37,.026,silver)
  for h in range(3-j):plate(s*(.746+h*.073),y,.55,.211-j*.027,[foam,fire,gold][j])
X(0,2.19,.557,1.285,.04,navy)
B(0,2.164,-.811,1.234,.153,.092,steel)
batch('SquatRack',(0,0,0),.0035)
B(0,.027,0,2.81,.054,2.17,navy)
for j in range(13):B((j-6)*.111,.058,0,.11,.04,2.12,random.choice([oak,'BF8D5A','CA935F']))
for s in [-1,1]:
 B(1.052*s,.055,0,.61,.056,2.1,rubber)
 B(.751*s,.085,0,.023,.009,2.075,orange)
batch('Platform',(0,0,0))
# Suspended bag with stitched seams and rotating chains
Y(0,-1.03,0,1.316,.309,fire,32)
for j in range(12):
 a=j*pi/6
 Y(cos(a)*.307,-1.03,sin(a)*.307,1.23,.0045,'BC3F2A',8)
for y,h,c in [(-.398,.164,navy),(-.532,.034,gold),(-1.,.475,navy),(-1.265,.02,white),(-1.62,.187,grip)]:
 Y(0,y,0,h,.315,c,32)
for s in [-1,1]:
 for j in range(3):
  beam((0,-.895-j*.105,.323),(s*.12,-.951-j*.105,.309),.022,.048,orange)
 for k in [-1,1]:
  pipe((s*.18,-.382,k*.18),(0,0,0),.011,silver)
  for j in range(5):Y(s*.036*j,-.076*j,k*.036*j,.044,.021,iron,8)
batch('PunchBag',(4.,2.6,2),.002)
for s in [-1,1]:
 B(.72*s,.059,0,.136,.118,1.73,steel)
 B(.72*s,1.32,-.457,.09,2.59,.115,steel)
 beam((.72*s,.09,.616),(.72*s,.84,-.457),.07,.083,fire)
 beam((.72*s,2.08,-.457),(.72*s,2.54,.11),.07,.083,fire)
 B(.72*s,2.53,-.127,.09,.13,.78,navy)
X(0,2.54,0,1.58,.065,iron)
Y(0,2.455,0,.153,.049,gold)
batch('PunchStand',(4,0,2))

# Shared selector tower with guide rods and a separated moving weight carriage
for x in [-.225,.225]:
 B(x,.954,0,.079,1.886,.144,steel)
 B(x,.058,0,.126,.116,.426,rubber)
 B(x,.974,.078,.017,1.638,.012,iron)
 Y(.52*x,.94,0,1.73,.013,silver,12)
B(0,1.84,0,.51,.172,.177,iron)
B(0,1.9,0,.525,.075,.19,orange)
B(0,1.47,-.086,.395,.627,.028,navy)
B(0,1.49,.086,.382,.413,.044,navy)
for i in range(6):B(-.026,1.36+i*.029,.115,.195-.029*i,.011,.014,chalk)
for j in range(13):
 y=.149+.052*j
 B(0,y,0,.337,.047,.153,rubber)
 Z(0,y,.08,.007,.013,silver,12)
 B(.111,y,.08,.065,.013,.008,iron)
wheel(0,1.79,0)
batch('Stack',(2.,0.,-1.),.002)
for j in range(6):
 B(0,j*.052,0,.337,.047,.153,steel)
 Z(0,j*.052,.08,.011,.012,silver)
Z(0,.005,.12,.12,.024,gold)
Y(0,.29,0,.109,.024,silver)
batch('Load',(2,.825,-1.),.003)
for k in range(3):
 for s in [-1,1]:
  B(.323*s,.071,.08,.09,.099,1.354,iron)
  for z in [-.53,.671]:B(.323*s,.043,z,.144,.076,.17,grip)
 B(.325,.096,.11,1.49,.09,.147,steel)
 B(.722,.11,.354,.2,.081,.44,steel)
 B(0,.223,.031,.104,.303,.131,iron)
 Y(0,.367,.031,.219,.035,silver)
 Z(0,.293,.147,.138,.035,gold)
 B(0,.413,0,.352,.039,.383,grip)
 pad(0,.483,0,.492,.129,.45)
 B(0,.45,.211,.122,.025,.018,orange)
 if k==0:
  for s in [-1,1]:
   beam((.321*s,.11,-.498),(.321*s,2.29,-.566),.079,.087,steel)
   B(.321*s,1.93,-.541,.092,.17,.113,orange)
   B(.321*s,.66,-.39,.061,.063,.231,iron)
   X(.175*s,.695,-.302,.245,.076,grip)
   X(.175*s,.695,-.302,.254,.057,teal)
   X(.175*s,.695,-.302,.262,.029,silver)
  B(0,2.24,-.56,.82,.096,.11,iron)
  B(0,2.25,-.42,.105,.11,.56,navy)
  wheel(0,2.249,-.233)
  wheel(0,2.249,-.564)
  pipe((.817,1.875,.1),(0,2.305,-.565),.011,steel)
  B(0,.157,-.603,.58,.067,.3,rubber)
 elif k==1:
  B(0,.915,.27,.098,1.64,.086,steel)
  B(0,1.726,.18,1.35,.117,.113,iron)
  for i in [-1,1]:
   wheel(i*.578,1.7,.178)
   beam((i*.319,.11,.611),(i*.582,1.704,.236),.074,.085,steel)
  pipe((.82,1.81,.1),(.515,1.72,.2),.018,navy)
 else:
  for i in [-1,1]:
   beam((i*.319,.118,-.103),(i*.37,.55,-.412),.067,.079,steel)
   Z(i*.319,.605,-.04,.427,.024,iron)
   Z(i*.319,.605,-.12,.185,.03,grip)
   Z(i*.319,.605,-.199,.023,.033,gold)
  X(0,.553,-.416,.83,.034,silver)
  X(.425,.553,-.416,.055,.189,steel)
  X(.425,.553,-.416,.072,.153,rubber)
  X(.425,.553,-.416,.091,.106,orange)
  pipe((.46,.55,-.54),(.827,.159,.1),.012,grip)
  B(0,.82,.24,.093,1.214,.097,steel)
 if k!=0:
  for i in range(7):
   pad(0,.64+i*.101,.181+i*.009,.439-i*.016,.141,.135,teal)
  B(0,.928,.173,.382,.677,.108,teal)
  B(0,1.287,.157,.095,.018,.011,cyan)
 batch(['Pulldown','ChestPress','Knee'][k],(-7+k*3.,0.,-2.),.004)
X(0,0,0,.89,.022,silver)
for s in [-1,1]:
 pipe((s*.421,0,0),(s*.689,-.124,0),.022,silver)
 pipe((s*.478,-.026,0),(s*.66,-.112,0),.029,grip)
 X(.375*s,0,0,.145,.026,navy)
 X(.301*s,0,0,.017,.03,gold)
Y(0,.043,0,.113,.036,steel)
batch('PulleyBar',(-7.,1.84,-2.31),.001)
for s in [-1,1]:
 beam((s*.576,0,0),(s*.52,-.67,-.296),.068,.077,fire)
 Z(s*.52,-.67,-.387,.265,.027,silver)
 X(s*.417,-.67,-.50,.244,.024,silver)
 X(s*.359,-.67,-.50,.154,.03,grip)
 Y(s*.455,-.645,-.501,.29,.026,grip)
 Y(s*.455,-.50,-.501,.021,.029,gold)
 X(s*.576,0,0,.134,.052,silver)
batch('PressLever',(-4.,1.70,-1.822),.004)
B(.371,-.176,-.061,.054,.381,.066,iron)
X(0,-.315,-.092,.788,.028,silver)
for s in [-1,1]:
 X(s*.15,-.315,-.092,.236,.084,teal)
 X(s*.15,-.315,-.092,.25,.063,navy)
 X(s*.15,-.315,-.092,.261,.031,gold)
X(.436,0,0,.126,.044,navy)
batch('Extension',(-1.,.553,-2.416),.003)
# Entrance and architecture. Ceiling baffles, reinforced glass frames, offices on two upper floors.
for s in [-1,1]:
 B(s*12.89,3.2,.0,.21,6.4,24,steel)
 B(s*12.72,1.47,0,.105,2.9,23.99,navy)
 for j in range(120):B(s*12.625,3.36,-11.8+j*.198,.134,1.13,.111,oak if j%3 else 'D49962')
 for z in [-11.8,-7.7,-2.6,2.4,7.1,11.77]:
  B(s*12.367,2.69,z,.49,5.38,.41,steel)
  B(s*12.1,2.95,z,.06,3.99,.123,white)
 for z in [-11.82,-7.54]:
  B(s*7.7,.22,z,10.52,.37,.229,steel)
  for j in range(6):B(s*(2.52+2.07*j),2.3,z,.096,4.6,.118,navy)
  for y in [.439,1.15,3.94]:B(s*7.65,y,z,10.44,.055,.114,navy)
  B(s*2.493,2.093,z,.16,4.186,.23,steel)
  B(s*2.38,2.086,z,.046,4.172,.198,cyan)
  B(0,4.794,z,26,1.496,.326,navy)
  B(0,4.058,z,26,.046,.414,orange)
 for xx in [2.44,5.97,9.67]:
  B(s*xx,5.163,1.96,.128,.217,19.55,iron)
  B(s*xx,5.052,1.96,.09,.04,19.47,white)
 for zz in [-5.72,-.424,4.314,9.42]:
  B(s*6.032,4.879,zz,10.493,.099,.106,grip)
  B(s*6.032,4.817,zz,10.41,.028,.082,white)
  for a in range(7):
   B(s*(.67+a*.243),5.223,zz,.127,.36,3.277,oak)
 for j in range(9):
  z=10.9-j*2.48
  B(s*6.42,5.553,z,12.91,.34,.14,steel)
  for y in [5.396,5.71]:B(s*6.42,y,z,12.91,.031,.36,iron)
 for a in [3.768,8.2,11.35]:
  Z(s*a,5.375,1.58,20.32,.173 if a==8.2 else .051,iron if a==8.2 else fire)
  for j in range(10):Z(s*a,5.375,10.844-j*1.98,.083,.194 if a==8.2 else .066,silver)
B(0,5.82,0,26,.2,24,grip)
B(0,2.856,11.99,26,5.73,.25,navy)
for j in range(156):B(-12.57+j*.163,2.7,11.775,.108,5.31,.136,oak if j%2 else 'AE784A')
for x in [-6.45,6.45]:
 B(x,2.44,11.622,8.4,2.77,.162,navy)
 B(x,3.91,11.605,8.54,.09,.101,white)
for y in [6.03,9.41,12.79]:
 B(0,y,0,26.8,.4,24.47,chalk)
for y in [7.689,11.049]:
 B(0,y,0,25.902,3.337,23.9,steel)
 for j in range(12):
  x=(j-5.5)*2.14
  B(x,y,-12.01,1.98,2.53,.134,'428799' if j%3 else '34647F')
  B(x,y+.82,-12.09,1.97,.054,.107,chalk)
  B(x,y,-12.09,.063,2.62,.079,navy)
 for s in [-1,1]:
  for j in range(11):B(13*s,y,-10.2+j*2.09,.11,2.43,1.842,'4388A7')
B(0,4.78,-12.84,12,.22,2.32,steel)
B(0,4.589,-13.9,12,.069,.17,white)
for s in [-1,1]:
 for j in range(8):B((5.87+j*.12)*s,2.32,-12.25,.077,4.69,.24,oak)
batch('Pavilion',(0,0,0),0)
# front desk, storage and shoe lockers
for s in [-1,1]:
 for j in range(8):
  x=(8.314+j*.47)*s
  B(x,1.258,-8.36,.466,2.364,.621,steel)
  for y in [.666,1.814]:
   B(x,y,-8.701,.445,1.111,.081,iron if j%3 else teal)
   B(x+.136,y,-8.757,.069,.164,.052,navy)
   for q in range(3):B(x,y+.324+q*.037,-8.753,.206,.021,.021,navy)
 B(6.13*s,.444,-9.31,3.244,.842,.75,navy)
 for j in range(34):B(s*(4.553+j*.094),.465,-9.715,.056,.736,.058,oak)
 B(s*6.13,.902,-9.321,3.321,.103,.862,chalk)
 B(5.86*s,1.169,-9.28,.079,.441,.056,grip)
 B(5.86*s,1.368,-9.272,.772,.448,.064,navy)
 B(5.86*s,1.368,-9.233,.722,.393,.013,foam)
 for x in [3.75,10.92]:
  Y(s*x,.412,-10.461,.776,.29,steel)
  Y(s*x,.834,-10.461,.09,.31,orange)
  for j in range(14):
   a=j*2.4
   pipe((s*x,.82,-10.461),(s*x+.336*cos(a),1.2+random.random()*.89,-10.46+.34*sin(a)),.108,random.choice(['268E66','31AE77','68C174']),6,.008)
batch('Lobby',(0,0,0),.003)
bpy.ops.object.select_all(action='DESELECT')
bpy.ops.wm.save_as_mainfile(filepath=str(base/'art'/'BreakwaterClub.blend'))
bpy.ops.export_scene.gltf(filepath=str(base/'game'/'club.glb'),export_format='GLB',export_yup=True,export_apply=True)

