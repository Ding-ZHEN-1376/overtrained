"""望江镇陪练团. Eight original skinned looks split at mechanical pivots.
No rig files required. Godot articulates them with a shared compact walk cycle.
"""
import pathlib,sys
sys.path.insert(0,str(pathlib.Path(__file__).parent))
from wangjiang_parts import *
B=box;D=disk
sky='1AB9D3';chalk='FFFCF2';flame='EA4F2B';black='142238'
def ring(y,h,w,d,colour,scale=1.,x=0,z=0,n=12):
 pts=[(x+cos((i+.5)*2*pi/n)*w*k/2,y+h*j,z+sin((i+.5)*2*pi/n)*d*k/2) for j,k in [(0,1),(1,scale)] for i in range(n)]
 shape(pts,[tuple(range(n)),tuple(reversed(range(n,n*2)))]+[(i,i+n,(i+1)%n+n,(i+1)%n) for i in range(n)],colour)
def build(i,shirt,trim,pants,skin,hair):
 mode=i%4
 # Shirt / track jacket.
 ring(.759,.184,.445,.322,pants,.935)
 ring(.87,.106,.457,.317,trim,.913)
 ring(.942,.322,.427,.317,shirt,1.226)
 ring(1.259,.105,.53,.362,shirt,.793)
 ring(1.353,.047,.288,.252,trim,.76)
 ring(1.384,.11,.177,.182,skin)
 # Head, chin, ears, hair.
 ring(1.425,.088,.288,.281,skin,1.206,z=-.024)
 ring(1.512,.218,.347,.342,skin,1.02,z=-.021)
 ring(1.674,.105,.373,.37,hair,1.013)
 ring(1.774,.068,.38,.375,hair,.652)
 ring(1.524,.206,.331,.211,hair,1.04,z=.085)
 for s in [-1,1]:
  D(.171*s,1.577,-.011,.042,.081,skin,1.,8,True)
  B(.15*s,1.646,-.08,.038,.136,.119,hair)
  B(.072*s,1.587,-.192,.034,.049,.024,black)
  B(.072*s,1.604,-.206,.013,.013,.006,chalk)
  B(.069*s,1.634,-.194,.068,.017,.023,hair,-.11*s)
 B(0,1.496,-.187,.086,.021,.012,'743922')
 if i in (1,3,6):
  ring(1.725,.088,.33,.332,hair,.8,z=.04)
  ring(1.744,.17,.168,.188,hair,.87,z=.191)
  ring(1.841,.057,.182,.198,trim,.92,z=.18)
  for j in range(4):
   B((j-1.5)*.066,1.689+(j%3)*.019,-.163,.076,.087,.083,hair)
 if i in (0,2,5,7):
  ring(1.737,.043,.421,.413,trim)
  ring(1.779,.104,.42,.409,shirt,.742)
  ring(1.881,.041,.314,.309,shirt,.45)
  ring(1.744,.043,.372,.288,shirt,.97,z=-.179)
  B(0,1.83,-.184,.105,.052,.022,trim)
 if mode==0:
  for s in [-1,1]:
   B(s*.084,1.59,-.199,.149,.079,.03,black)
   B(s*.084,1.609,-.215,.106,.014,.017,sky)
  B(.0,1.595,-.204,.062,.021,.024,black)
  B(.0,1.156,-.181,.253,.12,.026,trim)
  for n in [-1,1]:B(.079*n,1.156,-.201,.036,.075,.026,shirt)
  B(0,1.157,-.205,.174,.029,.024,shirt)
 if mode==1:
  B(0,1.132,-.181,.031,.463,.028,trim)
  B(.114,1.195,-.171,.091,.069,.053,trim)
  B(.114,1.195,-.196,.047,.031,.018,shirt)
 if mode==2:
  B(0,1.176,.207,.393,.435,.221,pants)
  B(0,1.04,.332,.327,.142,.083,trim)
  B(0,1.16,-.181,.393,.057,.046,trim)
  for s in [-1,1]:B(.172*s,1.192,-.145,.046,.335,.059,pants,.13*s)
 if mode==3:
  B(0,1.159,-.171,.263,.381,.041,trim)
  B(0,1.136,-.191,.247,.202,.036,shirt)
  for j in range(3):
   B((j-1)*.063,1.141,-.212,.027,.116,.024,trim)
 batch('Body%d'%i,(i*1.02-3.5,0,0))
 # Limbs. Left and right share a mesh, and share a wrist band and a sneaker.
 ring(-.537,.485,.117,.129,skin,1.13)
 ring(-.21,.235,.162,.194,shirt,1.116)
 ring(-.233,.057,.177,.194,trim,1.)
 ring(-.464,.069,.13,.144,trim)
 ring(-.593,.116,.146,.167,skin,.94,z=-.033)
 ring(.0,.084,.183,.213,shirt,.64)
 batch('Arm%d'%i,(i*1.02-3.5+.285,1.271,0))
 ring(-.744,.437,.147,.171,skin if mode==0 else pants,1.17)
 ring(-.411,.415,.207,.258,pants,1.08)
 ring(-.417,.072,.213,.266,trim)
 ring(-.733,.186,.172,.188,chalk)
 ring(-.603,.027,.176,.194,shirt)
 ring(-.801,.107,.226,.363,shirt,.849,z=-.055)
 ring(-.825,.046,.225,.367,chalk,1.,z=-.06)
 B(0,-.734,-.165,.125,.035,.074,chalk)
 batch('Leg%d'%i,(i*1.02-3.5+.121,.833,0))
 for name,x,y in [('Leg',-.121,.833),('Arm',-.285,1.271)]:
  obj=bpy.data.objects[name+str(i)].copy()
  obj.name='DisplayLeft'+name+str(i)
  obj.location=(i*1.02-3.5+x,0,y)
  bpy.context.collection.objects.link(obj)
for i,(shirt,trim,pants) in enumerate([('FFB027',black,'263552'),('ED5A68',chalk,'22374F'),('176DBF',chalk,'274766'),('9B6AEC','E3DAFC','474281'),('1CA991',chalk,black),('F4F6E7',sky,'397ED1'),('EC7C29','E5EA39','694645'),('D94C41',chalk,blue)]):
 build(i,shirt,trim,pants,['FFBC83','E9A368','AB633E','F2AA7E'][i%4],['241E29','542D25','32273B','241916'][i%4])
bpy.context.preferences.filepaths.save_version=0
for screen in bpy.data.screens:
 for area in screen.areas:
  if area.type=='VIEW_3D':
   area.spaces.active.region_3d.view_distance=7.9
   area.spaces.active.region_3d.view_location=(0,0,1.)
   area.spaces.active.shading.color_type='VERTEX'
bpy.ops.wm.save_as_mainfile(filepath=str(root/'art'/'Neighbours.blend'))
for ob in bpy.context.scene.objects:ob.select_set(not ob.name.startswith('Display'))
bpy.ops.export_scene.gltf(filepath=str(root/'game'/'neighbours.glb'),export_format='GLB',export_yup=True,use_selection=True)
