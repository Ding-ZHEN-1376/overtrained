"""Metric parts for the adjustable lifts. Run blender -b --python iron.py.

Coordinates in the builder follow Godot (Y up). Every moving part has its
own origin. The Blender layout is an exploded parts sheet, not a game scene.
"""
from math import sin, cos, tau
from pathlib import Path
import bpy
from mathutils import Vector


ROOT = Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0
navy, rubber, graphite = "14243A", "121B27", "304054"
steel, alloy, silver = "536779", "91A7B8", "D7E3E7"
teal, mint, red, yellow = "118A87", "6DF9E1", "F25627", "FFAC18"
materials = {}
verts, faces, colors = [], [], []


def coord(pt):
    x, y, z = pt
    return x, -z, y


def material(c):
    if c in materials:
        return materials[c]
    m = bpy.data.materials.new(c)
    m.use_nodes = True
    rgb = [(int(c[j:j+2], 16)/255)**2.2 for j in (0, 2, 4)] + [1.]
    m.diffuse_color = rgb
    shader = m.node_tree.nodes.get('Principled BSDF')
    shader.inputs["Base Color"].default_value = rgb
    metallic = c in (steel, alloy, silver)
    shader.inputs["Metallic"].default_value = .55 if metallic else .09
    shader.inputs["Roughness"].default_value = .28 if metallic else .61
    if c in (mint, yellow):
        shader.inputs["Emission Color"].default_value = rgb
        shader.inputs["Emission Strength"].default_value = .56
    materials[c] = m
    return m


def finish(name, placement, bevel=.0015):
    data = bpy.data.meshes.new(name)
    data.from_pydata([coord(p) for p in verts], [], faces)
    data.update()
    palette = list(dict.fromkeys(colors))
    for c in palette:
        data.materials.append(material(c))
    data.polygons.foreach_set("material_index", [palette.index(c) for c in colors])
    obj = bpy.data.objects.new(name, data)
    bpy.context.collection.objects.link(obj)
    obj.location = coord(placement)
    if bevel:
        trim = obj.modifiers.new("Rolled edges", "BEVEL")
        trim.width = bevel
        trim.segments = 2
        trim.harden_normals = True
        obj.modifiers.new("Hard-surface normals", "WEIGHTED_NORMAL")
    verts.clear()
    faces.clear()
    colors.clear()


def geom(points, polygons, color):
    base = len(verts)
    verts.extend(points)
    for f in polygons:
        faces.append(tuple(base + j for j in f))
        colors.append(color)


def box(center, extent, color):
    points = []
    for z in (-.5, .5):
        for x, y in ((-.5,-.5),(.5,-.5),(.5,.5),(-.5,.5)):
            points.append(tuple(a+b*k for a,b,k in zip(center,extent,(x,y,z))))
    geom(points, [(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)], color)


def pipe(center, axis, length, radius, color, n=20, bore=0.):
    # Annular faces preserve real centre holes for the rotating sleeves.
    c = Vector(center)
    a = Vector(((1,0,0),(0,1,0),(0,0,1))[axis])
    u = a.orthogonal().normalized()
    v = a.cross(u)
    pts = []
    for r in ([radius,bore] if bore else [radius]):
        for sign in (-.5,.5):
            pts.extend(c + sign*length*a + r*(u*cos(i*tau/n)+v*sin(i*tau/n)) for i in range(n))
    fs = []
    for j in range(n):
        k = (j+1)%n
        fs.append((j,k,k+n,j+n))
        if bore:
            fs.extend([(j+3*n,k+3*n,k+2*n,j+2*n),
                       (j,j+2*n,k+2*n,k),(j+n,k+n,k+3*n,j+3*n)])
    if not bore:
        fs.extend([tuple(reversed(range(n))),tuple(range(n,2*n))])
    geom(pts,fs,color)


for s in (-1,1):
    box((.235*s,.948,0),(.078,1.862,.162),graphite)
    box((.235*s,.063,0),(.137,.118,.413),rubber)
    box((.235*s,.109,0),(.126,.035,.403),steel)
    box((.234*s,.948,.083),(.014,1.622,.009),alloy)
    box((.234*s,1.639,.091),(.029,.24,.01),red)
    pipe((.128*s,.939,0),1,1.652,.014,silver)
    pipe((.128*s,.142,0),1,.061,.032,rubber)
    pipe((.128*s,1.744,0),1,.072,.031,steel)
    for h in (.137,1.809):
        pipe((.232*s,h,.088),2,.016,.015,silver,6)
    for j in range(16):
        box((.211*s,.911-j*.048,.091),(.028 if j%4==3 else .016,.005,.009),mint if j%4==3 else alloy)
box((0,.108,0),(.435,.091,.199),graphite)
box((0,1.793,-.034),(.488,.128,.073),steel)
box((0,1.901,0),(.552,.077,.221),red)
box((0,1.63,-.11),(.432,.31,.055),navy)
box((0,1.624,.096),(.439,.202,.078),graphite)
box((0,1.624,.138),(.388,.143,.017),rubber)
box((0,1.553,.148),(.32,.008,.009),mint)
for x in (-.197,.197):
    pipe((x,1.626,.141),2,.014,.007,silver,6)
finish("SelectorFrame",(0,0,0),.0026)

for selected in (False,True):
    box((0,0,0),(.36,.044,.157),steel if selected else graphite)
    box((0,0,.078),(.33,.033,.006),graphite if selected else navy)
    pipe((0,0,.081),2,.01,.018,alloy,16,.011)
    pipe((0,0,.082),2,.006,.011,rubber,16)
    box((-.116,0,.084),(.088,.011,.009),mint if selected else steel)
    for side in (-1,1):
        box((.176*side,0,.006),(.012,.023,.139),teal if selected else rubber)
    finish("PlateOn" if selected else "PlateOff",(.704,.18+.104*int(selected),0),.0014)
box((0,0,0),(.353,.033,.148),alloy)
for s in (-1,1):
    pipe((.128*s,0,0),1,.059,.03,graphite,16,.015)
    pipe((.128*s,.027,0),1,.016,.028,yellow,16,.015)
pipe((0,.039,0),1,.075,.019,alloy)
pipe((0,.074,0),1,.04,.014,rubber)
finish("SelectorHead",(.704,.423,0))
pipe((0,0,.058),2,.138,.0095,silver)
pipe((0,0,.116),2,.045,.023,red)
pipe((0,0,.151),2,.047,.044,yellow)
pipe((0,0,.147),2,.008,.0447,rubber)
pipe((0,0,.174),2,.013,.032,red)
pipe((0,0,.183),2,.009,.022,yellow,6)
box((0,0,.19),(.026,.008,.006),rubber)
finish("SelectorPin",(.704,.637,0))
pipe((0,0,0),0,.074,.081,rubber,32)
pipe((0,0,0),0,.081,.063,alloy,32)
pipe((0,0,0),0,.087,.047,teal,32)
pipe((0,0,0),0,.101,.019,silver,6)
for i in range(5):
    pipe((0,.038*cos(i*tau/5),.038*sin(i*tau/5)),0,.091,.009,graphite,10)
finish("Sheave",(.704,.861,0))

# Two 0.4 m sleeves, grippy centre bands and high-visibility load stops.
pipe((0,0,0),0,2.226,.022,alloy,28)
for s in (-1,1):
    pipe((s*.421,0,0),0,.247,.0235,steel)
    for j in range(14):
        pipe((s*(.314+j*.016),0,0),0,.003,.0242,alloy,14)
    pipe((s*.27,0,0),0,.012,.0235,navy)
    pipe((s*.694,0,0),0,.039,.053,steel)
    pipe((s*.703,0,0),0,.014,.054,red)
    pipe((s*.912,0,0),0,.402,.034,alloy,24)
    for j in range(6):
        pipe((s*(.742+j*.057),0,0),0,.006,.0348,steel)
    pipe((s*1.113,0,0),0,.015,.033,navy)
    pipe((s*1.123,0,0),0,.006,.019,yellow,12)
finish("LoadBar",(2.46,1.34,0),.0009)
for j,color in enumerate((teal,red,yellow)):
    pipe((0,0,0),0,.051,.22,rubber,48,.189)
    pipe((0,0,0),0,.053,.21,color,48,.192)
    pipe((0,0,0),0,.047,.193,graphite,48,.0355)
    pipe((0,0,0),0,.051,.155,rubber,48,.148)
    pipe((0,0,0),0,.05,.129,color,40,.093)
    pipe((0,0,0),0,.051,.083,steel,36,.036)
    pipe((0,0,0),0,.052,.054,silver,32,.036)
    for i in range(8):
        y,z=.172*cos(i*tau/8),.172*sin(i*tau/8)
        pipe((0,y,z),0,.05,.009,alloy,6)
        pipe((0,y*.403,z*.403),0,.052,.009,navy,6)
    finish("Bumper"+str(j),(1.62+j*.56,.617,0),.0008)
pipe((0,0,0),0,.048,.062,red,24,.035)
pipe((0,0,0),0,.051,.051,navy,24,.035)
box((0,.057,0),(.036,.037,.063),graphite)
box((0,.077,.031),(.041,.019,.097),yellow)
finish("BarLock",(3.36,.605,0))
box((0,.026,0),(.15,.052,.33),rubber)
box((0,.109,0),(.099,.16,.123),graphite)
box((0,.164,0),(.116,.041,.187),steel)
for s in (-1,1):
    box((0,.191,.078*s),(.117,.052,.043),red)
finish("BarCradle",(3.36,.16,0),.003)

bpy.ops.object.select_all(action="DESELECT")
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"art"/"AdjustableIron.blend"))
bpy.ops.export_scene.gltf(filepath=str(ROOT/"game"/"iron.glb"), export_format="GLB",
                          export_yup=True, export_apply=True)
