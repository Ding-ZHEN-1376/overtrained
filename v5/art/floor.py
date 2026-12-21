"""Build an editable, cutaway floor layout from BreakwaterClub.blend. No runtime dependencies."""
import bpy, pathlib, math
from mathutils import Euler
root=pathlib.Path(__file__).resolve().parents[1]
bpy.ops.wm.open_mainfile(filepath=str(root/'art'/'BreakwaterClub.blend'))
bpy.context.preferences.filepaths.save_version=0
scene=bpy.context.scene
scene.unit_settings.system='METRIC'
assets={ob.name:ob for ob in list(scene.objects)}
with bpy.data.libraries.load(str(root/'art'/'AdjustableIron.blend'),link=False) as (project,out):
 out.objects=list(project.objects)
assets.update({ob.name:ob for ob in out.objects if ob})
def group(name):
 c=bpy.data.collections.new(name)
 scene.collection.children.link(c)
 return c
envelope=group('01 | Outer shell - toggle eye to inspect')
surface=group('02 | Flooring and entry')
def v(x,y,z):return (x,-z,y)
def add(c,k,x,y,z,turn=0):
 ob=assets[k].copy()
 c.objects.link(ob)
 ob.location=v(x,y,z)
 ob.rotation_euler.z=turn
 return ob
def slab(x,y,z,w,h,d,key):
 bpy.ops.mesh.primitive_cube_add(size=1,location=v(x,y,z))
 o=bpy.context.object
 for c in list(o.users_collection):c.objects.unlink(o)
 surface.objects.link(o)
 o.scale=(w,d,h)
 o.name='Lane / '+key
 o.data.materials.append(bpy.data.materials[key])
 return o
shell=add(envelope,'Pavilion',0,0,0)
shell.hide_set(True)
add(surface,'Lobby',0,0,0)
slab(0,.068,0,26,.135,24,'344657')
slab(0,.137,1.93,3.05,.009,19.05,'BF8152')
slab(0,.137,-9.75,25.8,.012,4.35,'536779')
for s in (-1,1):
 slab(s*1.56,.14,1.93,.064,.009,19.04,'F45925')
 for j in (5.38,9.017):slab(s*j,.14,1.67,.042,.009,18.4,'ACBFCE')
 for z in (-5.32,-.52,4.28,8.94):slab(s*7.17,.14,z,10.49,.009,.039,'ACBFCE')
 side='West' if s<0 else 'East'
 c=group(side+' | Free weights')
 for x,z in ([(-2.862,6.47)] if s<0 else []):
  add(c,'FreeRack',x,.145,z)
  for r in [-1,1]:
   for j in range(5):
    for w in [-1,1]:
     add(c,'Dumb'+str(j),x+(j-2)*.438+w*.11,.145+.642+r*.154,z+.166*r,math.pi/2)
 for x,z,name in [(s*7.025,6.47,'Deadlift'),(s*3.93,-3.28,'Squat')]:
  c=group(side+' | '+name)
  add(c,'Platform',x,.145,z)
  if name=='Squat':
   add(c,'SquatRack',x,.145,z)
  else:
   for sign in [-1,1]:add(c,'BarCradle',x+.591*sign,.238,z)
  bar_at=(1.578,z-.177) if name=='Squat' else (.449,z)
  add(c,'LoadBar',x,*bar_at)
  np=2 if name=='Deadlift' and s>0 else 1
  for sign in [-1,1]:
   add(c,'BarLock',x+sign*(.744+.057*np),*bar_at)
   for j in range(np):add(c,'Bumper'+str(j),x+sign*(.742+.057*j),*bar_at)
 c=group(side+' | Boxing')
 add(c,'PunchStand',s*10.76,.145,6.19)
 add(c,'PunchBag',s*10.76,2.615,6.19)
 for x,k in [(s*3.22,0 if s<0 else 1),(s*7.,2),(s*10.58,1 if s<0 else 0)]:
  name=['Pulldown','ChestPress','Knee'][k]
  c=group(side+' | '+name)
  add(c,name,x,.145,1.87)
  slots=5 if k==2 else 4
  add(c,'SelectorFrame',x+.82,.145,1.97)
  add(c,'SelectorHead',x+.82,1.097,1.97)
  add(c,'Sheave',x+.82,1.943,1.97)
  add(c,'SelectorPin',x+.82,1.056-.048*(slots-1),1.97)
  for j in range(16):add(c,'PlateOn' if j<slots else 'PlateOff',x+.82,1.056-.048*j,1.97)
  add(c,['PulleyBar','PressLever','Extension'][k],x,.145+[1.875,1.7,.553][k],1.87+[-.384,.178,-.416][k])
with bpy.data.libraries.load(str(root/'art'/'BayMarket.blend'),link=False) as (project,out):
 out.objects=['Diner','Pharmacy','Depot','Unload','TwistBase','TwistBall','Bench','BenchPad']
c=group('03 | Market and freight')
for o,at,angle in zip(out.objects,[(-14.895,.08,-22.7),(14.895,.08,-22.7),(14.16,.08,-42.8),(-14.16,.08,-42.8),(10.97,.145,-3.17),(10.97,.515,-3.731),(2.862,.145,6.47),(2.862,.557,6.47)],[math.pi/2,-math.pi/2,-math.pi/2,math.pi/2,0,0,0,0]):
 c.objects.link(o)
 o.location=v(*at)
 o.rotation_euler.z=angle
 if o.name.startswith('Bench'):
  for s in [-1,1]:
   q=o.copy();c.objects.link(q);q.location.x=s*8.24;q.location.y=2.34
   if o.name=='BenchPad':q.rotation_euler.x=(.56 if s<0 else 1.34)
 if o.name.startswith('Twist'):
  left=o.copy();c.objects.link(left);left.location.x=-10.97
for o in assets.values():bpy.data.objects.remove(o,do_unlink=True)
bpy.ops.object.select_all(action='DESELECT')
for screen in bpy.data.screens:
 for area in screen.areas:
  if area.type!='VIEW_3D':continue
  s=area.spaces.active
  s.shading.color_type='MATERIAL'
  s.shading.show_cavity=True
  s.overlay.show_overlays=False
  s.region_3d.view_distance=26.
  s.region_3d.view_location=(0.,0.,1.)
  s.region_3d.view_rotation=Euler((.71,0,.36)).to_quaternion()
  s.region_3d.view_perspective='ORTHO'
print('Floor layout',len(scene.objects),'parts')
bpy.ops.wm.save_as_mainfile(filepath=str(root/'art'/'ClubFloor.blend'))
