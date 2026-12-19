"""Build the editable pivot-based low-poly kit. Blender axes map to Godot x, y up, -z forward."""
import bpy, math, random, pathlib
from mathutils import Vector
from math import sin,cos,pi
random.seed(19)
root=pathlib.Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
mats={}
def mat(hex):
 if hex not in mats:
  m=bpy.data.materials.new(hex)
  m.diffuse_color=[(int(hex[i:i+2],16)/255.)**2.2 for i in (0,2,4)]+[1]
  m.use_nodes=True
  shader=m.node_tree.nodes.get('Principled BSDF')
  shader.inputs['Base Color'].default_value=m.diffuse_color
  shader.inputs['Roughness'].default_value=.67
  m.roughness=.67
  mats[hex]=m
 return mats[hex]
def v(x,y,z):return Vector((x,-z,y))
def gp(name,pos):
 global pivot,group
 pivot=v(*pos)
 group=bpy.data.objects.new(name,None)
 bpy.context.collection.objects.link(group)
 group.location=pivot
 group.empty_display_size=.05
def finish(o,c):
 o.data.materials.append(mat(c))
 o.parent=group
 o.location-=pivot
 return o
def ell(p,s,c,rot=0,level=2):
 bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=level, radius=1,location=v(*p))
 o=bpy.context.object
 o.scale=(s[0],s[2],s[1])
 o.rotation_euler[1]=-rot
 return finish(o,c)
def box(p,s,c,r=0,bevel=0):
 bpy.ops.mesh.primitive_cube_add(size=1,location=v(*p))
 o=bpy.context.object
 o.scale=(s[0],s[2],s[1])
 o.rotation_euler[1]=-r
 if bevel:
  bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
  m=o.modifiers.new('Chamfer','BEVEL');m.width=bevel;m.segments=2
 return finish(o,c)
def rod(a,b,r,c,r2=None,n=12):
 a,b=v(*a),v(*b)
 bpy.ops.mesh.primitive_cone_add(vertices=n,radius1=r,radius2=r if r2 is None else r2,depth=(a-b).length,location=(a+b)/2)
 o=bpy.context.object
 o.rotation_euler=(b-a).to_track_quat('Z','Y').to_euler()
 return finish(o,c)
def loft(rings,c,n=12):
 vs=[];fs=[]
 for j,(y,w,d,z) in enumerate(rings):
  for i in range(n):
   a=(i+.5)*2*pi/n
   vs.append(v(sin(a)*w,y,-cos(a)*d+z))
   if j:
    h=(j-1)*n;i2=(i+1)%n
    fs.append((h+i,h+i2,h+i2+n,h+i+n))
 fs+= [tuple(range(n-1,-1,-1)),tuple(range(len(vs)-n,len(vs)))]
 mesh=bpy.data.meshes.new('Profile');mesh.from_pydata(vs,[],fs);mesh.update()
 o=bpy.data.objects.new('Profile',mesh);bpy.context.collection.objects.link(o);finish(o,c)
skin='CB7049'; light='E5905D'; shade='A74D36';navy='152038';dark='0C1526';slate='354567';white='F9F5DE';lime='C4FC36';orange='FF582B';gold='FFB52D';steel='8FAEBF';cyan='3EE4DA'
gp('Core',(0,1,0))
loft([(.87,.15,.117,.0),(1.0,.156,.111,0),(1.14,.148,.115,.003),(1.34,.20,.133,.01),(1.51,.211,.126,.005),(1.55,.151,.102,0)],skin)
ell((0,1.56,.0),(.089,.12,.089),skin)
gp('Chest',(0,1.39,0))
ell((0,1.394,-.006),(.224,.143,.138),skin)
# Separate mirrored muscle bellies. Numbered from front deltoid to calf.
for i,s in [(-1,'L'),(1,'R')]:
 for j,(x,y,z,w,h,d,r,col) in enumerate([
    (.257,1.445,-.059,.091,.104,.079,-.12,light),(.296,1.448,0,.083,.097,.086,-.19,light),
    (.261,1.438,.062,.087,.092,.071,.14,skin),(.246,1.278,-.045,.076,.139,.065,0,light),
    (.245,1.288,.043,.078,.145,.065,0,skin),(.25,1.022,-.005,.078,.124,.079,0,light),
    (.108,1.444,-.105,.135,.077,.084,-.16,light),(.109,1.37,-.104,.135,.077,.087,.065,'DF8353'),
    (.093,1.489,.073,.148,.077,.072,-.4,skin),(.16,1.335,.052,.089,.188,.087,-.36,skin),
    (.094,1.397,.101,.107,.121,.07,-.49,light),(.052,1.16,-.107,.055,.052,.035,0,light),
    (.125,1.157,-.065,.053,.135,.053,-.15,skin),(.053,1.182,.094,.042,.171,.046,.04,light),
    (.102,.897,.102,.114,.115,.095,-.19,navy),(.174,.956,.049,.065,.1,.101,.09,slate),
    (.128,.668,-.049,.093,.203,.093,.07,light),(.123,.684,.05,.092,.181,.086,-.08,skin),
    (.062,.728,.001,.066,.154,.082,-.12,skin),(.118,.337,.033,.073,.15,.079,-.04,light)]):
  gp('U%02d'%j+s,(x*i,y,z))
  if j==11:
   for q in [-1,0,1]:ell((x*i,y+q*.077,z-q*.009),(w,h,d),col,0,3)
  elif j in [16,17,18]:
   ell((x*i,y,z),(w*.92,h*.79,d*.91),col,r*i,3)
  else:ell((x*i,y,z),(w,h,d),col,r*i,3)
gp('Build',(0,1.16,0))
loft([(.941,.237,.194,-.047),(.985,.325,.276,-.068),(1.06,.367,.325,-.08),(1.155,.377,.341,-.083),(1.259,.361,.313,-.068),(1.368,.335,.258,-.031),(1.456,.315,.218,-.012),(1.507,.265,.163,.003),(1.55,.105,.1,0)],'DD8355',28)
ell((0,1.101,-.41),(.016,.013,.009),shade)
for i in [-1,1]:
 ell((i*.149,1.36,-.159),(.189,.119,.137),'E28856',-.04*i,3)
gp('Chin',(0,1.634,0))
ell((0,1.614,-.01),(.142,.061,.123),'D87F51',0,3)
gp('Head',(0,1.57,0))
loft([(1.575,.066,.073,-.042),(1.633,.109,.112,-.015),(1.716,.124,.119,-.012),(1.809,.108,.105,.001),(1.842,.066,.09,.001)],light,10)
ell((0,1.68,-.126),(.022,.026,.018),skin)
box((0,1.643,-.143),(.069,.01,.009),'713830',-.07)
for i in (-1,1):
 ell((i*.112,1.684,0),(.028,.039,.024),skin)
 box((i*.048,1.702,-.128),(.055,.019,.01),white,.14*i)
 box((i*.038,1.705,-.134),(.015,.021,.006),dark)
 box((i*.047,1.724,-.133),(.074,.016,.009),dark,.22*i)
 box((i*.107,1.73,-.046),(.024,.089,.066),dark,0,.007)
ell((0,1.778,.022),(.144,.126,.144),navy)
for j in range(11):
 x=(j%4-1.5)*.047
 rod((x,1.798,-.065+.06*(j//4)),(x+.045,1.93-random.random()*.05,.03+.065*(j//4)),.062,navy if j%3 else slate,.004,6)
rod((0,1.737,-.001),(0,1.782,-.001),.146,orange,.147,16)
box((0,1.76,-.146),(.045,.016,.006),white,-.3)
for i in [-1,1]:
 box((i*.045,1.711,.149),(.035,.157,.031),orange,i*.56)
ell((0,1.564,0),(.138,.042,.126),navy)
gp('Belt',(0,.95,0))
loft([(.818,.204,.139,0),(.948,.177,.128,0),(1.018,.163,.128,0)],navy)
rod((0,.965,0),(0,1.0,0),.162,orange)
box((0,.982,-.15),(.078,.048,.028),dark,0,.009)
box((0,.982,-.167),(.044,.012,.006),lime,-.35)
for i,s in [(-1,'L'),(1,'R')]:
 x=i*.245
 gp('Bicep'+s,(x,1.452,0))
 ell((x,1.447,0),(.105,.117,.112),light)
 ell((x,1.302,.022),(.081,.16,.081),skin)
 ell((x,1.284,-.038),(.06,.13,.051),skin)
 rod((x,1.121,0),(x,1.305,0),.06,skin,.07)
 if i>0:
  rod((x,1.336,0),(x,1.369,0),.095,navy)
  rod((x,1.328,0),(x,1.336,0),.094,lime)
 gp('Fore'+s,(x,1.124,0))
 ell((x,1.112,0),(.067,.071,.074),skin)
 rod((x,.829,0),(x,1.061,0),.043,light,.084)
 ell((x,1.037,.0),(.082,.113,.083),light)
 rod((x,.823,0),(x,.929,0),.063,white,.072)
 for y in [.846,.884,.917]:rod((x,y,0),(x,y+.009,0),.071,steel,.072)
 gp('Glove'+s,(x,.802,0))
 box((x,.775,0),(.163,.178,.179),dark,0,.036)
 box((x+i*.04,.756,.0),(.109,.166,.19),orange,0,.029)
 for j in range(4):
  z=(j-1.5)*.042
  box((x-.017*i,.694,z),(.132,.072,.041),navy,0,.013)
  box((x+.033*i,.692,z),(.05,.058,.038),gold,0,.012)
 ell((x-i*.062,.784,-.071),(.054,.06,.045),orange)
 rod((x,.825,0),(x,.875,0),.095,navy,.082)
 rod((x,.85,0),(x,.866,0),.092,lime,.09)
 for j in [0,1]:box((x+i*.098,.729+.047*j,.0),(.01,.022,.09),white)
 x=i*.118
 gp('Thigh'+s,(x,.885,0))
 ell((x,.673,0),(.1,.23,.112),skin)
 ell((x,.613,-.04),(.077,.146,.067),light)
 gp('Hem'+s,(x,.885,0))
 rod((x,.68,0),(x,.9,0),.138,navy,.137,22)
 rod((x,.672,0),(x,.694,0),.14,slate,.14,22)
 box((x+.132*i,.786,0),(.014,.219,.061),orange)
 box((x+.142*i,.725,0),(.008,.052,.06),lime)
 box((x+.088*i,.732,-.105),(.043,.017,.019),orange,.18*i)
 gp('Shin'+s,(x,.467,0))
 ell((x,.47,-.024),(.078,.093,.081),skin)
 ell((x,.331,.022),(.064,.134,.068),skin)
 rod((x,.12,0),(x,.42,0),.05,skin,.061)
 rod((x,.072,0),(x,.251,0),.069,navy,.068)
 rod((x,.22,0),(x,.238,0),.07,orange)
 gp('Boot'+s,(x,.105,0))
 box((x,.087,-.044),(.161,.139,.272),navy,0,.04)
 box((x,.036,-.044),(.167,.072,.275),white,0,.024)
 box((x,.105,-.125),(.163,.091,.131),orange,0,.03)
 box((x,.117,.082),(.132,.068,.036),lime)
for kind,y,z,w in [('Curl',1,1.3,.34),('Squat',1,2.5,1.25)]:
 gp(kind,(0,y,z))
 rod((-w,y,z),(w,y,z),.033 if w<1 else .046,steel)
 for i in [-1,1]:
  for j in range(2 if w<1 else 3):
   h=w-.082-j*(.061 if w<1 else .112)
   def disk(a,b,r,c):rod((i*(h+a),y,z),(i*(h+b),y,z),r,c,None,12)
   t=.055 if w<1 else .105
   r=.162 if w<1 else .345
   disk(-t,0,r,navy if j!=1 else orange)
   disk(-.012,.002,r*1.015,slate if j!=1 else gold)
   disk(0,.008,r*.72,dark)
   if not j:disk(.008,.096,r*.35,lime)
gp('Bag',(2,1.53,0))
for y,h,r,c in [(-.84,1.67,.395,orange),(-.88,.14,.406,navy),(.72,.16,.409,navy),(-.37,.62,.403,navy),(-.4,.025,.41,white),(.25,.025,.41,white)]:
 rod((2,1.53+y,0),(2,1.53+y+h,0),r,c,None,24)
for j in range(3):
 for i in [-1,1]:box((2+.074*i,1.34+.127*j,.405),(.18,.063,.026),lime,-.48*i)
for i in [-1,1]:rod((2+.265*i,2.36,0),(2,3.16,0),.027,steel)
gp('Oak',(5,1.6,0))
rod((5,0,0),(5,5.9,0),.42,'723E38',.183,9)
for j in range(8):
 a=j*2.4
 rod((5,.56,0),(5+cos(a)*.84,-.39,sin(a)*.83),.22,'643540',.039,6)
 y=3.17+.32*j
 p=(5+1.31*cos(a),y+1.07,1.31*sin(a))
 rod((5,y,0),p,.158,'945039',.061,7)
 ell(p,(1.63,1.31,1.63),['0A8A75','33B86F','62CF70','94D853'][j//2])
ell((5,6.6,0),(1.89,1.39,1.89),'ACDF54')
for y in [.96,1.14,2,2.21]:rod((5,y,0),(5,y+.084,0),.396,orange if y<2 else lime)
# Collapse each articulated unit to a single multi-material mesh, preserving pivots
for g in [o for o in bpy.context.scene.objects if o.type=='EMPTY']:
 bpy.ops.object.select_all(action='DESELECT')
 objs=list(g.children)
 for o in objs:o.select_set(True)
 bpy.context.view_layer.objects.active=objs[0]
 bpy.ops.object.convert(target='MESH')
 bpy.ops.object.join()
 o=bpy.context.object
 bpy.context.scene.cursor.location=g.location
 bpy.ops.object.origin_set(type='ORIGIN_CURSOR')
 name=g.name
 mw=o.matrix_world.copy();o.parent=None;o.matrix_world=mw
 bpy.data.objects.remove(g,do_unlink=True)
 bpy.ops.object.transform_apply(location=False,rotation=True,scale=True)
 o.name=name;o.data.name=name
bpy.context.scene.cursor.location=(0,0,0)
bpy.ops.object.select_all(action='DESELECT')
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(root/'art'/'Breaker.blend'))
bpy.ops.export_scene.gltf(filepath=str(root/'game'/'kit.glb'),export_format='GLB',export_yup=True)
