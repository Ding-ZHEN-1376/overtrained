"""Assemble the editable town from local, self-contained Blender libraries."""
import bpy, pathlib, math, json
from mathutils import Euler
ROOT=pathlib.Path(__file__).resolve().parent
bpy.ops.wm.open_mainfile(filepath=str(ROOT/'Wangjiang.blend'))
bpy.context.preferences.filepaths.save_version=0
scene=bpy.context.scene
scene.unit_settings.system='METRIC'
def collection(label):
    c=bpy.data.collections.new(label)
    scene.collection.children.link(c)
    return c
blocks=collection('01  街区楼栋')
trees=collection('02  公园与行道树')
roads=collection('03  道路、水系与地面')
cars=collection('04  车流与停车')
town=collection('05  市政细节')
extras=collection('06  街具与路口信号')
club=collection('07  海湾力量俱乐部')
hall=collection('08  场馆外墙与屋顶 · 隐藏后可看室内')
store=collection('09  商店柜台')
routes=json.loads((ROOT.parent/'game'/'district.json').read_text(encoding='utf8'))
fleet=[v['name'] for v in routes['streams']]
def tile(name):
    if name=='GymCrown':return hall
    if name.startswith(('Block','Floor','West','East','Hotel')):return blocks
    if name.startswith(('Tree','Lake','TownParks','GreenBelt')):return trees
    if name.startswith(('Taxi','Parked','Scooter','Ferry')) or name in fleet:return cars
    if name in ('Riverside','Avenues','Pavement','Estate','Playgrounds','CivicSquare','Track','RetailPlaza','HealthPlaza'):return roads
    return town
for obj in list(scene.objects):
    for c in list(obj.users_collection):c.objects.unlink(obj)
    tile(obj.name).objects.link(obj)
def load(file,names=None):
    with bpy.data.libraries.load(str(ROOT/file),link=False) as (src,local):
        local.objects=list(src.objects) if names is None else names
    return [x for x in local.objects if x]
for o in load('ClubFloor.blend'):
    c=hall if o.name.startswith('Pavilion') else store if o.name.startswith(('Pharmacy','Diner','Depot','Unload')) else club
    c.objects.link(o)
    o.hide_viewport=False
    o.hide_set(False)
for o in load('HarbourStreet.blend'):
    extras.objects.link(o)
oak=load('Breaker.blend',['Oak'])[0]
for i,(x,z) in enumerate([(0,-42),(-12.6,-47),(12.6,-47)]):
    obj=oak if i==0 else oak.copy()
    trees.objects.link(obj)
    obj.location=(x,-z,1.6)
# Preserve the source materials. Supply solid-view attributes for non-painted
# meshes as the district is painted by vertex. Packed textures stay embedded.
done=set()
for obj in scene.objects:
    if obj.type!='MESH' or obj.data in done:continue
    mesh=obj.data
    done.add(mesh)
    if mesh.color_attributes:continue
    palette=[tuple(m.diffuse_color) if m else (.3,.34,.39,1) for m in mesh.materials]
    if not palette:palette=[(.47,.53,.62,1.)]
    paint=mesh.color_attributes.new(name='Overview',type='BYTE_COLOR',domain='CORNER')
    if mesh.loops:paint.data.foreach_set('color',[value for f in mesh.polygons for v in f.vertices for value in palette[min(len(palette)-1,f.material_index)]])
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type!='VIEW_3D':continue
        space=area.spaces.active
        space.overlay.show_overlays=False
        space.shading.type='SOLID'
        space.shading.color_type='VERTEX'
        space.shading.show_cavity=True
        space.clip_end=1800.
        region=space.region_3d
        region.view_rotation=Euler((.515,0.,.155)).to_quaternion()
        region.view_location=(0.,66.,3.8)
        region.view_distance=249.
        region.view_perspective='ORTHO'
bpy.ops.object.select_all(action='DESELECT')
bpy.ops.file.pack_all()
print('OVERVIEW',len(scene.objects),'objects /',len(done),'meshes',len(club.objects),'in gym')
assert len(hall.objects)==2 and len(club.objects)>200
assert all(obj.library is None for obj in scene.objects)
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/'WangjiangFull.blend'))
