"""Food & supplements, cargo and a medicine ball. Local metric Blender parts."""
from pathlib import Path
exec(Path(__file__).with_name('club.py').read_text(encoding='utf-8').split('for index,(r,c)')[0])
def tin(x,y,z,c,a=.22):
 Y(x,y+a*.5,z,a,a*.327,white)
 Y(x,y+a*.49,z,a*.65,a*.33,c)
 Y(x,y+a,z,a*.15,a*.354,grip)
 B(x,y+a*.53,z+a*.333,a*.25,a*.21,.012,chalk)
def bowl(x,y,z):
 pipe((x,y,z),(x,y+.131,z),.118,chalk,24,.202)
 Y(x,y+.12,z,.025,.206,fire)
 Y(x,y+.138,z,.03,.181,white)
 for j in range(13):
  a=j*2.4;r=.044+.007*j
  Y(x+r*cos(a),y+.158,z+r*sin(a),.077,.039,[gold,'5FA247','B63814','A5CF39'][j%4],8)
 Y(x+.024,y+.204,z,.016,.072,white)
 Y(x+.024,y+.22,z,.018,.036,gold)
for k in range(2):
 c=[fire,teal][k]; glow=[gold,cyan][k]
 B(0,1.614,0,5.31,3.228,.108,navy)
 for j in range(13):
  for i in range(6):
   B((j-6)*.398,1.16+i*.25,.071,.389,.245,.056,steel if i%2 else iron)
 for s in [-1,1]:
  B(s*2.568,1.45,.305,.167,2.9,.838,c)
  B(s*2.569,1.45,.73,.083,2.825,.032,glow)
 for y in [1.16,1.694,2.21]:
  B(0,y,.231,4.86,.05,.365,navy)
  B(0,y,.416,4.86,.023,.029,glow)
  if y<2.2:
   for j in range(16):tin((j-7.5)*.3,y+.026,.246,[c,steel,gold,orange,teal][j//3%5],.361 if j%6<3 else .26)
 B(0,2.871,.391,5.35,.746,.857,c)
 B(0,2.886,.826,5.19,.581,.022,navy)
 B(0,2.485,.766,5.35,.036,.101,white)
 for j in range(15):
  B((j-7)*.348,2.393,.722,.345,.164,.21,white if j%2==0 else c)
 B(0,.525,.688,5.28,1.033,.825,steel)
 for j in range(32):
  B((j-15.5)*.161,.513,1.108,.14,.918,.062,oak if not k else teal)
 B(0,.13,1.18,5.3,.146,.1,navy)
 B(0,1.06,.693,5.451,.121,1.024,chalk)
 B(0,.965,1.161,5.415,.06,.087,glow)
 for x in [-2.15,-1.61,-1.07,-.53,.01,.55,1.09]:
  if not k:bowl(x,1.126,.918)
  else:tin(x,1.126,.918,[teal,navy,fire][round((x+2.15)/.54)%3],.429)
 B(1.98,1.18,.87,.574,.108,.38,navy)
 B(1.98,1.382,.87,.12,.42,.12,steel)
 B(1.98,1.507,.872,.63,.446,.072,navy)
 B(1.98,1.51,.916,.51,.34,.024,glow)
 for s in [-1,1]:
  if k:
   for w,h in [(.412,.14),(.14,.412)]:B(1.97*s,2.89,.866,w,h,.038,cyan)
  else:
   Z(s*1.952,2.893,.862,.049,.219,white)
   Z(s*1.952,2.893,.889,.029,.145,gold)
  for j in range(3):Y((.29+j*.43)*s,2.292,.439,.081,.111,white)
 batch('Pharmacy' if k else 'Diner',((k*2-1)*3,.14,0),.005)
for k in range(3):
 c=[oak,steel,orange][k]
 B(0,0,0,.714,.501,.496,c)
 for x in [-.267,.267]:
  B(x,0,0,.058,.524,.52,grip if k else 'F3BF67')
  for y in [-.185,.185]:Z(x,y,.263,.018,.017,silver,8)
 for j in [-1,1]:
  B(.361*j,0,0,.039,.087,.208,navy)
 B(0,.041,.259,.273,.16,.017,chalk)
 for j in range(6):B(-.09+j*.034,.051,.27,.013 if j%2 else .021,.094,.011,navy)
 if k==1:
  for h in range(3):B(0,.027+h*.063,-.25,.46,.028,.025,iron)
  B(0,-.15,.26,.48,.046,.047,gold)
 if k==2:
  for x in [-.28,.28]:Y(x,.259,0,.078,.094,silver)
  Z(0,-.013,-.265,.091,.17,steel)
  Z(0,-.013,-.326,.047,.125,cyan)
  B(0,-.124,.264,.472,.062,.029,cyan)
 batch('Cargo'+str(k),(-3+k,1,3),.013)
for typ in range(2):
 for x in [-1.46,1.46]:
  B(x,1.305,0,.118,2.61,.139,iron)
  for y in [.24,.49,.74,.99]:B(x,y,0,.124,.12,.16,gold)
 for j in range(15):
  B((j-7)*.214,2.643,0,.21,.25,1.805,orange if j%2 else chalk)
  B((j-7)*.214,2.455,.82,.21,.196,.178,orange if j%2 else chalk)
 B(0,2.191,.722,2.816,.441,.149,navy)
 B(0,.216,0,2.554,.315,1.24,oak)
 for j in range(9):B((j-4)*.295,.398,0,.275,.074,1.37,'A86038')
 for s in [-1,1]:
  for j in range(2 if s<0 else 3):
   B(s*.641,.694+.505*j,0,1.075,.489,.891,'C28749' if not typ else steel)
   for x in [-.39,.39]: B(s*.641+x,.694+.505*j,0,.086,.497,.906,gold)
   B(s*.641,.74+.505*j,.46,.297,.149,.024,chalk)
 batch(['Depot','Unload'][typ],(typ*4,0,6),.008)
# medicine ball
for j in range(10):
 a=-pi/2+pi*j/10;b=-pi/2+pi*(j+1)/10
 pipe((0,.19*sin(a),0),(0,.19*sin(b),0),max(.001,.19*cos(a)),[navy,navy,fire,fire,navy,navy,fire,fire,navy,navy][j],24,max(.001,.19*cos(b)))
batch('TwistBall',(1,1,3),0)
Y(0,.033,0,.062,1.003,navy,48)
Y(0,.069,0,.015,.97,teal,48)
Y(0,.087,0,.029,.912,grip,48)
Y(0,.126,-.561,.12,.165,iron)
batch('TwistBase',(1,0,3),.002)
# Adjustable utility bench. Pad and support are hinged at the rear of the seat.
for z in [-.55,.84]:
 B(0,.093,z,.678,.1,.127,steel)
 for s in [-1,1]:
  B(s*.341,.087,z,.095,.153,.146,rubber)
  X(s*.301,.094,z,.111,.04,silver)
beam((0,.119,-.55),(0,.336,-.329),.112,.092,iron)
beam((0,.119,.84),(0,.261,.76),.113,.096,iron)
B(0,.24,.237,.102,.109,1.245,navy)
for s in [-1,1]:
 B(.078*s,.292,.371,.029,.072,.932,iron)
 for n in range(9):
  B(.078*s,.349,n*.1,.031,.05,.034,orange)
 X(.145*s,.412,0,.095,.051,silver)
 X(.193*s,.412,0,.023,.036,gold)
B(0,.393,-.229,.297,.061,.399,iron)
B(0,.447,-.228,.398,.102,.41,navy)
B(0,.483,-.229,.402,.011,.411,fire)
B(0,.502,-.229,.393,.035,.403,grip)
Z(0,.245,-.579,.223,.03,silver)
X(0,.245,-.673,.277,.034,rubber)
batch('Bench',(5,0,3),.009)
B(0,-.017,.544,.102,.07,1.135,steel)
B(0,.045,.561,.411,.108,1.086,navy)
B(0,.075,.561,.418,.021,1.092,orange)
B(0,.096,.561,.401,.036,1.084,grip)
for s in [-1,1]:
 B(.174*s,.114,.563,.014,.002,1.03,teal)
 X(s*.068,-.029,.53,.029,.047,silver)
B(0,.116,.935,.223,.002,.041,fire)
B(0,.116,.986,.151,.002,.026,white)
batch('BenchPad',(5,.411,3),.009)
# Three piping-hot pizza cartons
for j in [-1,0,1]:
 y=j*.094
 B(0,y,0,.653,.09,.564,ivory if 'ivory' in globals() else chalk)
 B(0,y+.027,0,.665,.043,.57,fire)
 for x in [-.281,.281]:B(x,y,.284,.058,.048,.009,teal)
Y(0,.147,0,.012,.211,gold,18)
for j in range(8):Y(.136*cos(j*2.4),.158,.136*sin(j*2.4),.014,.036,fire)
batch('Boxes',(2,1,5),.004)
# A battered delivery pickup. Forward is -Z.
B(0,.46,0,1.86,.314,4.01,steel)
B(0,.684,0,1.954,.384,4.097,fire)
B(0,.938,-1.5,1.931,.371,1.029,orange)
B(0,1.38,-.286,1.861,.851,1.512,'2B495C')
B(0,1.829,-.286,1.971,.132,1.587,'FFF1C9')
B(0,.761,-2.035,1.137,.493,.076,grip)
B(0,.439,-2.118,2.001,.154,.169,silver)
B(0,.443,2.094,2.011,.142,.167,silver)
for j in range(5):B(0,.585+.081*j,-2.084,1.097,.022,.037,silver)
B(0,1.003,1.989,1.91,.361,.091,orange)
B(0,.921,1.181,1.832,.092,1.441,oak)
for s in [-1,1]:
 B(.91*s,1.048,1.256,.13,.392,1.62,orange)
 B(.932*s,1.382,-.291,.064,.903,.103,fire)
 B(.938*s,.964,-.273,.068,.29,1.535,orange)
 B(.892*s,1.385,-1.015,.092,.858,.095,orange)
 B(.892*s,1.396,.436,.103,.872,.112,orange)
 B(1.036*s,1.335,-.858,.245,.167,.125,steel)
 Z(.723*s,.877,-2.087,.148,.199,silver)
 Z(.723*s,.877,-2.166,.029,.159,white)
 Z(.746*s,.742,2.048,.071,.123,'E43632')
 for z in [-1.304,1.411]:
  X(.921*s,.439,z,.291,.439,rubber)
  X(1.08*s,.439,z,.081,.264,silver)
  X(1.128*s,.439,z,.05,.144,navy)
  X(1.156*s,.439,z,.041,.071,gold)
batch('OldTruck',(6,0,7),.022)
bpy.ops.object.select_all(action='DESELECT')
bpy.ops.wm.save_as_mainfile(filepath=str(base/'art'/'BayMarket.blend'))
bpy.ops.export_scene.gltf(filepath=str(base/'game'/'market.glb'),export_format='GLB',export_yup=True)
