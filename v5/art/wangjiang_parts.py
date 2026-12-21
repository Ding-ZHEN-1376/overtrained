"""Core geometry and original storefronts from the previous club, in metres."""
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
def shopfronts():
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
   B=box
   B(s*19.37,5.25,zi,7.9,.27,8.17,'C4BAAC')
   B(s*19.4,5.69,zi,3.15,.865,1.86,'CFD6D9')
   for n in range(5):B(19.4*s,5.54+.11*n,zi+.94,2.75,.047,.115,'607C8A')
   for k in [1,2]:disk(s*(16.8+k),5.73,zi-2.6,.44,.79,gray,1)
   batch(('West' if s<0 else 'East')+('Shop' if zi>-30 else 'Jobs'))
