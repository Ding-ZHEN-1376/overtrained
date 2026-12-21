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
 for z in [-16,-28,-37,-69,-89,-142,22]:
  x=19.06 if z==22 and i==1 else 12.56 if z>-49 else (8.4 if z>-108 else 6)
  if z in [-69,-89,-142]:continue
  if z in [-37,-28]:continue
  place('bench',i*x,z,math.pi*.5*i)
  place('trash_A',i*x,z+1.6)
  place('bush',i*(x+.8),z-1.88)
  place('bush',i*(x+.89),z-2.91)
 for z in [-66,-95,-139,-167]:
  x=23.96
  place('firehydrant',x*i,z)
 for z in [-46,-65]:
  place('trafficlight_B',i*6.58,z,math.pi*i*.5)
 for x in [36,74,93,111,57,24]:
  place('bench',i*x,-45.,math.pi)
  place('trash_A',i*(x+1.715),-45.)
  place('bush',i*(x-1.65),-45.)
  place('firehydrant',i*(x+3),-47.5)
 for z in [-16,-20,21,32,-99,-122,-76,-159]:
  if i>0:continue
  place('bench',-140.28,z,math.pi*.5)
  place('trash_A',-140.45,z+1.6)
  place('streetlight',-138.7,z,math.pi*.5)
 for x,z in [(32,-122),(65,-135),(91,-117),(119,-117),(45,-17),(71,-33),(101,-16),(97,19),(106,16),(117,16)]:
  if i<0 and z<-113:continue
  if x==71 and i==1:z=-27.8
  if x==97 and i<0:z=15.98
  place('bench',i*x,z)
  place('bush',i*(x-1.91),z)
  place('trash_A',i*(x+1.73),z-.18)
 place('dumpster',i*15,10)
 place('bench',i*12.07,-35,math.pi*.5*i)
 place('firehydrant',i*11.45,-24.64)
 place('trash_A',i*12.45,-18.88)
 place('bush',i*13.2,-26.2)
 place('car_police',i*45,28)
for x,z in [(-130,-32),(-130,15),(-62,17),(-126,-68),(85,-4),(69,24),(-89,-37),(-34,-35.7)]:
 place('dumpster',x,z)
for x,z in [(-115,-101),(-79,-102),(89,-97),(112,-104),(-24,-91),(23,-90),(77,-24)]:
 place('streetlight',x,z,0)
for o in ref.values():bpy.data.objects.remove(o,do_unlink=True)
bpy.ops.file.pack_all()
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(base/'art'/'HarbourStreet.blend'))
bpy.ops.export_scene.gltf(filepath=str(base/'game'/'street.glb'),export_format='GLB',export_yup=True)
