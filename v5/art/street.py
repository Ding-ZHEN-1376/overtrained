"""Import the CC0 KayKit set from our pinned source. All dimensions in metres."""
import bpy,math,pathlib
from mathutils import Vector
base=pathlib.Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
def import_one(asset,width):
 bpy.ops.object.select_all(action='DESELECT')
 bpy.ops.import_scene.gltf(filepath=str(base/'art'/'KayKit'/(asset+'.gltf')))
 obs=list(bpy.context.selected_objects)
 parts=[o for o in obs if o.type=='MESH']
 bpy.context.view_layer.objects.active=parts[0]
 bpy.ops.object.join()
 obj=bpy.context.object
 m=obj.matrix_world.copy();obj.parent=None;obj.matrix_world=m
 for o in list(bpy.context.scene.objects):
  if o.type=='EMPTY':bpy.data.objects.remove(o,do_unlink=True)
 bpy.ops.object.transform_apply(location=False,rotation=True,scale=True)
 bpy.ops.object.origin_set(type='ORIGIN_GEOMETRY',center='BOUNDS')
 obj.scale*=width/max(obj.dimensions)
 obj.location=(0,0,0)
 bpy.ops.object.transform_apply(location=False,rotation=True,scale=True)
 print('METRES',asset,tuple(round(n,2) for n in obj.dimensions))
 obj.name=asset
 return obj
ref={}
for k,n in [('building_D_withoutBase',25),('building_G_withoutBase',28),('bench',1.92),('bush',1.25),('streetlight',4.3),('trafficlight_B',5.4),('firehydrant',.88),('trash_A',1.1),('car_taxi',4.25),('car_police',4.65),('car_hatchback',4.06),('dumpster',2.1)]:
 ref[k]=import_one(k,n)
def place(k,x,z,a=0):
 if -48<z<-18 and k in ['bush','bench','trash_A','streetlight','firehydrant','car_hatchback']:return
 src=ref[k]
 o=src.copy();o.data=src.data;bpy.context.collection.objects.link(o)
 o.location=(x,-z,o.dimensions.z/2+.05)
 o.rotation_euler.z=a
for i in [-1,1]:
 for z in [-16,-27,-37,-60,-90,-143,22]:
  place('bench',i*12.6,z,math.pi*.5*i)
  place('trash_A',i*12.6,z+1.6)
  place('bush',i*13.4,z-1.75)
  place('bush',i*13.45,z-2.85)
 for z in [-20,-39,-65,15]:
  place('streetlight',i*11.4,z,math.pi*.5*i)
  place('firehydrant',i*11.45,z+1.94)
 for z in [-29,-52,-94]:
  place('trafficlight_B',i*11.46,z,math.pi*i*.5)
 for j,z in enumerate([-46,-62,-77,-107,-122,20]):
  place(['car_hatchback','car_police','car_taxi'][j%3],i*8.75,z,0 if i<0 else math.pi)
 place('dumpster',i*15,10)
 for j,z in enumerate([-70,-118,-17,18,-170]):
  place('building_'+('G' if j%2 else 'D')+'_withoutBase',i*92,z,math.pi*.5*i)
for o in ref.values():bpy.data.objects.remove(o,do_unlink=True)
bpy.ops.file.pack_all()
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(base/'art'/'HarbourStreet.blend'))
bpy.ops.export_scene.gltf(filepath=str(base/'game'/'street.glb'),export_format='GLB',export_yup=True)
