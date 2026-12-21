"""Breaker Bay / five local deliveries. Metric cab-over flatbed, rigged wheels, cargo.
Blender 5.x: blender --background --factory-startup --python dispatch.py
All parts are designed here. The six primitive builders are shared with the club.
The truck faces -Z in Godot, with the cargo pivots on the loading surface.
"""
from pathlib import Path
exec(Path(__file__).with_name('club.py').read_text(encoding='utf-8').split('for index,(r,c)')[0])

# Enamel, tinted safety glass, tyre sidewalls and reflective tape.
amber='FFA814'; coral='E44924'; deep='122B42'; shell='FFF2D3'; aqua='20BDC4'
glass='18364B'; reflection='306382'; tyre='182233'; red='C81E31'; lime='74D341'
alloy='ACC3CC'; aqua_dark='037584'; food='FF5021'
def sweep(x,y,z,w,h,d,w2,d2,offset,c):
    rings=[(x+s*width/2,y+v,z+t*depth/2+slide)
           for v,width,depth,slide in [(0,w,d,0),(h,w2,d2,offset)]
           for s,t in [(-1,-1),(1,-1),(1,1),(-1,1)]]
    shape(rings,[(0,1,2,3),(7,6,5,4),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)],c)
def wheel_set(x,y,z,r,s,spin=False):
    k=r/.435
    for width,radius,color in [(.316,.435,tyre),(.339,.373,grip),(.346,.318,rubber),(.355,.271,alloy),(.37,.232,navy),(.392,.16,steel),(.405,.091,silver),(.415,.058,amber)]:
        X(x,y,z,k*width,k*radius,color,28)
    for i in range(8):
        a=i*pi/4
        X(x+s*.185*k,y+.2*k*sin(a),z+.2*k*cos(a),.026*k,.026*k,silver,8)
        X(x+s*.205*k,y+.126*k*sin(a),z+.126*k*cos(a),.028*k,.017*k,grip,6)
    for i in range(20):
        a=i*pi*.1
        beam((x-.115*k,y+.432*k*cos(a),z+.432*k*sin(a)),
             (x+.115*k,y+.431*k*cos(a+.096),z+.431*k*sin(a+.096)),.054*k,.011*k,rubber)
    if spin:
        X(x+s*.174*k,y+.348*k,z,.013,.015,shell,8)
def curve_bar(x,y,z,r,w,c):
    for j in range(8):
        a=pi*j/8
        b=pi*(j+1)/8
        beam((x,y+sin(a)*r,z+cos(a)*r),(x,y+sin(b)*r,z+cos(b)*r),w,.097,c)
def stamp(x,y,z,w,h,side=0):
    if side:
        B(x,y,z,.011,h,w,shell)
        for i in range(11):
            B(x+.008*side,y,z+(i-5)*w*.061,.007,h*.61,w*(.045 if i%3 else .021),navy)
    else:
        B(x,y,z,w,h,.011,shell)
        for i in range(11):
            B(x+(i-5)*w*.061,y,z+.009,w*(.045 if i%3 else .021),h*.61,.007,navy)

# Chassis, floating fuel tank, sprung suspension, red and amber reflectors.
B(0,.541,-.034,1.58,.305,5.81,deep)
for z in [-2.001,1.976]:X(0,.434,z,1.875,.086,steel)
for s in [-1,1]:
    B(s*.679,.707,.024,.189,.232,5.85,steel)
    B(s*.856,.473,-.354,.258,.452,.992,iron)
    for z in [-.722,-.053]:B(s*.874,.466,z,.268,.475,.074,steel)
    X(s*.987,.513,-.439,.06,.074,alloy)
    B(s*.979,.405,.721,.072,.089,1.162,alloy)
    B(s*.98,.611,.721,.072,.066,1.162,alloy)
    for z in [.195,1.247]:B(s*.972,.529,z,.088,.302,.083,steel)
    B(s*.878,.457,2.561,.342,.49,.06,tyre)
    curve_bar(.89*s,.44,1.976,.49,.371,steel)
    curve_bar(.874*s,.44,-2.001,.501,.427,deep)
    for z in [1.666,2.28,-2.306,-1.696]:
        Y(s*.671,.531,z,.398,.058,grip)
        for j in range(5):Y(s*.671,.421+j*.058,z,.032,.073,coral)
B(0,.817,1.026,2.092,.221,3.948,navy)
for j in range(16):
    B((j-7.5)*.119,.95,1.036,.116,.067,3.825,['B3703A','CE8843','A96535'][j%3])
for s in [-1,1]:
    B(1.012*s,.959,1.017,.097,.114,3.977,alloy)
    B(1.054*s,.823,1.011,.043,.161,3.938,deep)
    for j in range(14):
        B(1.08*s,.814,-.812+j*.278,.015,.056,.272,[shell,coral][j%2])
    for z in [-.875,.217,1.459,2.827]:
        B(s*1.076,.965,z,.057,.119,.117,steel)
        X(s*1.103,.957,z,.035,.025,silver,8)
    B(s*1.027,1.564,-.984,.092,1.181,.101,amber)
    B(s*1.032,2.143,-.986,.099,.104,.109,navy)
    B(s*.764,.574,2.919,.55,.244,.172,grip)
    for i,c in enumerate([shell,red,amber]):
        B(s*(.599+i*.167),.585,3.013,.146,.158,.049,c)
    B(s*.391,.382,2.77,.093,.359,.141,iron)
B(0,.367,2.966,2.123,.134,.127,silver)
B(0,.849,2.993,2.137,.242,.094,amber)
for i in range(-4,5):
    z=3.049
    beam((i*.224-.071,.749,z),(i*.224+.053,.943,z),.099,.016,navy)
B(0,.593,3.029,.545,.19,.048,gold)
for j in range(4):
    B(0,1.195+j*.198,-.976,1.999,.061,.086,iron)
B(0,2.077,-.976,2.117,.122,.117,amber)
batch('RollerChassis',edge=.012)

# Strong two-tone silhouette with a slightly raked A-pillar, wraparound glazing,
# chrome-framed LED clusters and folded steps.
sweep(0,.835,-2.009,1.996,.685,1.922,2.033,1.849,.017,amber)
sweep(0,1.487,-1.998,1.934,.898,1.859,1.89,1.543,.126,glass)
sweep(0,1.714,-2.038,1.956,.598,1.754,1.911,1.561,.094,reflection)
sweep(0,2.306,-1.892,2.047,.141,1.671,1.981,1.572,.035,shell)
sweep(0,2.409,-1.874,1.726,.114,1.331,1.49,1.19,.062,amber)
B(0,2.319,-2.745,2.059,.127,.224,deep)
for j in range(5):B((j-2)*.417,2.402,-2.723,.16,.054,.072,gold)
B(0,2.536,-1.664,1.192,.071,.237,navy)
for s in [-1,1]:
    B(s*.376,2.61,-1.662,.448,.122,.213,amber)
    B(s*.372,2.615,-1.663,.475,.035,.221,white)
B(0,1.423,-2.942,1.989,.097,.107,shell)
B(0,1.203,-2.976,1.26,.363,.102,deep)
for j in range(4):B(0,1.066+.087*j,-3.036,1.165,.029,.027,iron)
Z(0,1.199,-3.06,.067,.106,alloy,8)
Z(0,1.199,-3.103,.031,.076,aqua_dark,8)
B(0,.682,-2.874,2.112,.446,.283,deep)
B(0,.429,-2.859,2.125,.166,.353,alloy)
B(0,.638,-3.026,1.144,.257,.053,rubber)
for i in range(-6,7):B(i*.084,.636,-3.062,.019,.215,.022,steel)
B(0,.453,-3.059,.552,.184,.038,gold)
B(0,1.5,-2.994,1.837,.07,.066,navy)
for s in [-1,1]:
    beam((s*.958,1.461,-2.917),(s*.941,2.368,-2.637),.103,.106,amber)
    beam((s*.167,1.528,-3.022),(s*.474,1.71,-2.933),.029,.037,grip)
    beam((s*.239,1.633,-2.98),(s*.803,1.773,-2.923),.035,.037,grip)
    B(s*.969,1.904,-1.191,.13,.889,.194,amber)
    B(s*.963,1.883,-1.584,.061,.778,.054,deep)
    B(s*.973,2.231,-1.859,.076,.047,1.226,shell)
    B(s*1.009,1.48,-2.031,.063,.074,1.521,shell)
    B(s*1.015,1.163,-2.075,.059,.557,1.38,amber)
    B(s*1.053,1.153,-2.077,.017,.288,1.345,shell)
    B(s*1.064,1.018,-2.083,.016,.092,1.339,aqua_dark)
    B(s*1.052,1.391,-1.544,.061,.061,.225,deep)
    for z in [-2.777,-1.355]:B(s*1.019,1.174,z,.055,.586,.024,deep)
    B(s*1.016,.624,-1.253,.091,.486,.305,amber)
    for y in [.364,.598]:
        B(s*.945,y,-1.292,.313,.065,.368,navy)
        B(s*1.105,y,-1.292,.031,.059,.361,alloy)
    B(s*.814,1.153,-2.969,.31,.334,.075,grip)
    B(s*.806,1.167,-3.021,.248,.231,.066,silver)
    B(s*.806,1.19,-3.061,.201,.142,.045,white)
    B(s*.813,1.012,-3.042,.265,.058,.067,orange)
    B(s*.868,.636,-3.032,.218,.08,.047,white)
    B(s*.958,1.224,-2.912,.088,.17,.15,coral)
    for z in [-2.219,-2.121,-2.023,-1.925]:B(s*.98,2.37,z,.072,.033,.056,navy)
    for y in [1.674,2.117]:X(s*1.089,y,-2.692,.253,.022,navy,12)
    B(s*1.202,1.897,-2.703,.174,.416,.105,deep)
    B(s*1.202,1.897,-2.649,.126,.37,.033,alloy)
    B(s*1.205,1.769,-2.758,.161,.067,.028,coral)
batch('MangoCab',edge=.023)
for s in [-1,1]:
    for z in [-2.001,1.976]:
        wheel_set(0,0,0,.435,s,True)
        batch(('Front' if z<0 else 'Rear')+('L' if s<0 else 'R'),(.891*s,.441,z),.003)

# Removable open rack. Lower than the cargo so the order reads at eye level.
for s in [-1,1]:
    B(s*1.012,1.143,1.027,.068,.233,3.935,amber)
    B(s*1.014,1.26,1.027,.079,.054,3.933,shell)
    for z in [-.807,.34,1.541,2.845]:
        B(s*1.05,1.127,z,.064,.289,.064,steel)
        X(s*1.083,1.187,z,.032,.024,silver,8)
    for y in [1.064,1.209]:
        B(0,y,2.975,1.998,.038,.039,iron)
batch('SideRails',edge=.007)

# Pizza order. A strapped stack with a proper lid illustration and bakery seals.
for j in range(3):
    y=.067+j*.114
    B(0,y,0,.689,.108,.603,shell)
    B(0,y+.027,0,.706,.059,.612,food)
    for s in [-1,1]:
        B(s*.302,y-.009,.302,.067,.062,.017,aqua_dark)
        B(s*.351,y+.007,0,.016,.04,.385,shell)
        for k in range(3):B(s*.354,y-.024,(k-1)*.13,.008,.027,.041,food)
    B(0,y-.007,.307,.241,.059,.018,deep)
    for k in range(6):B(-.07+k*.028,y-.007,.319,.015,.03,.006,shell)
Y(0,.357,0,.014,.232,shell,32)
Y(0,.367,0,.014,.206,'E38A27',32)
Y(0,.376,0,.01,.175,'FFD665',32)
for i in range(9):
    a=i*2.4;r=.055+.013*i
    Y(r*cos(a),.386,r*sin(a),.014,.033,'C22F22',12)
    Y(r*.82*cos(a+.39),.386,r*.82*sin(a+.39),.015,.012,'268251',7)
for s in [-1,1]:B(s*.263,.19,0,.032,.367,.632,aqua_dark)
batch('PizzaStack',(2.9,0,-1.141),.005)

# Six vented, signed produce crates. The open top displays fresh tomatoes and citrus.
for kind in [0,1]:
    c=[aqua_dark,'D86E23'][kind]
    B(0,.041,0,.715,.072,.548,c)
    for s in [-1,1]:
        for x in [-.327,.327]:B(x,.218,s*.244,.058,.42,.058,c)
        for j in range(3):
            B(0,.126+.109*j,s*.265,.696,.087,.026,c)
            B(s*.352,.126+.109*j,0,.026,.087,.547,c)
        B(s*.354,.391,0,.034,.053,.573,c)
        B(0,.396,s*.268,.723,.046,.037,c)
        for j in [-1,1]:
            B(s*.375,.338,.132*j,.025,.131,.067,c)
            B(.188*j,.347,s*.284,.072,.116,.022,c)
        B(s*.37,.146,0,.028,.097,.255,shell)
        B(s*.389,.145,0,.014,.054,.165,'2D9362')
        B(0,.183,s*.278,.273,.141,.015,shell)
        for x in [-.068,0,.068]:Z(x,.182,s*.297,.03,.029,[food,gold][kind],10)
    for i in range(4):
        for j in range(3):
            x=(i-1.5)*.151;z=(j-1)*.15;y=.33+.034*random.random()
            Y(x,y,z,.083,.079,[food,'FF9B22'][kind],10)
            pipe((x,y+.041,z),(x,y+.079,z),.079,['E84D25',gold][kind],10,.043)
            Y(x,y+.08,z,.013,.021,lime,7)
    batch('Crate'+str(kind),(2.8+kind*.771,0,.536),.005)
# The box of a motor would read poorly; expose cooling fins, terminal box and shaft.
B(0,.041,0,.843,.079,.707,steel)
for s in [-1,1]:
    B(s*.325,.128,0,.126,.19,.571,aqua_dark)
    for z in [-.265,.265]:
        Y(s*.343,.112,z,.061,.036,alloy,6)
Z(0,.344,0,.527,.292,aqua_dark,32)
for j in range(22):
    a=2*pi*j/22
    x=.284*cos(a);y=.284*sin(a)
    if y>.161 and abs(x)<.148:continue
    beam((x,.344+y,-.233),(x,.344+y,.231),.083,.033,aqua,(cos(a),sin(a),0))
for s in [-1,1]:
    Z(0,.344,s*.251,.055,.312,aqua_dark,32)
    Z(0,.344,s*.295,.049,.24,alloy,32)
    Z(0,.344,s*.336,.056,.19,iron,32)
    for j in range(8):
        a=pi*j/4
        Z(.259*cos(a),.344+.259*sin(a),s*.286,.036,.023,alloy,6)
    B(s*.406,.36,.013,.066,.14,.279,aqua_dark)
    B(s*.454,.361,.01,.042,.064,.169,amber)
Z(0,.344,.37,.109,.098,navy,24)
Z(0,.344,.426,.143,.063,silver,20)
Z(0,.344,.5,.034,.059,gold,20)
B(0,.673,0,.289,.164,.281,aqua_dark)
B(0,.745,0,.319,.04,.311,aqua)
B(0,.667,.139,.116,.109,.013,gold)
stamp(0,.668,.148,.083,.081)
batch('Motor',(2.739,0,1.844),.007)

# Broken-down, distinctive little hatchback for the rescue commission.
mint='09BEB4'
sweep(0,.28,.006,1.51,.471,3.325,1.571,3.247,0,mint)
sweep(0,.7,.012,1.619,.187,3.263,1.574,2.962,.108,mint)
sweep(0,.846,.23,1.497,.65,2.396,1.354,1.723,.177,deep)
sweep(0,.91,.238,1.517,.5,2.346,1.404,1.801,.151,reflection)
sweep(0,1.422,.393,1.469,.13,1.86,1.337,1.692,.02,shell)
for s in [-1,1]:
    beam((s*.731,.826,-.991),(s*.668,1.455,-.489),.083,.091,shell)
    beam((s*.738,.801,1.429),(s*.677,1.462,1.275),.118,.096,shell)
    beam((s*.76,.814,.372),(s*.697,1.424,.406),.087,.099,deep)
    B(s*.788,.877,-.842,.217,.139,.192,shell)
    B(s*.805,.614,.161,.052,.036,.137,shell)
    B(s*.781,.361,-.03,.041,.061,1.284,deep)
    for z in [-1.027,1.049]:
        wheel_set(s*.713,.305,z,.31,s)
        curve_bar(s*.755,.316,z,.347,.125,deep)
    B(s*.529,.637,1.633,.306,.167,.101,red)
    B(s*.583,.669,1.688,.117,.074,.037,gold)
    Z(s*.513,.621,-1.618,.118,.151,alloy)
    Z(s*.513,.621,-1.684,.055,.119,white)
for z in [-1.64,1.672]:
    B(0,.327,z,1.516,.149,.095,navy)
    B(0,.421,z*1.027,.411,.116,.031,gold)
B(0,.632,-1.667,.518,.127,.082,navy)
B(0,1.482,1.264,1.43,.072,.29,shell)
B(0,1.447,1.408,.69,.026,.027,red)
batch('Runabout',(5.441,0,.33),.012)
# Wheel stops and safety ties remain with the flatbed.
for s in [-1,1]:
    for z in [.031,2.119]:
        for k in [-1,1]:
            B(.705*s,1.057,z+k*.289,.298,.133,.143,amber)
        beam((1.03*s,1.002,z-.38),(.886*s,1.377,z),.056,.039,coral)
        beam((.886*s,1.377,z),(1.03*s,1.002,z+.38),.056,.039,coral)
batch('TieDowns',(5.441,0,-.716),.006)

# Driver's view. A separate close-range pivot keeps the wheel and hand positions
# stable as the truck steers, while the driver's eye follows the full-size cab.
for s in [-1,1]:
    beam((s*.899,-.382,-.901),(s*.789,.493,-.629),.089,.083,navy)
    beam((s*.938,-.399,-.892),(s*.816,.499,-.622),.042,.077,amber)
    beam((s*.797,-.372,-.871),(s*.126,-.315,-.901),.024,.017,grip)
    beam((s*.35,-.341,-.89),(s*.286,-.419,-.82),.022,.018,deep)
    X(s*.936,-.081,-.771,.212,.014,grip,12)
    B(s*1.005,.024,-.729,.126,.242,.04,navy)
    B(s*1.005,.024,-.701,.109,.207,.018,reflection)
B(0,.465,-.751,2.167,.124,.192,navy)
B(0,.416,-.706,2.153,.02,.118,amber)
B(0,-.456,-.818,2.154,.207,.235,grip)
B(0,-.439,-.711,2.13,.113,.124,steel)
B(0,-.474,-.645,2.122,.049,.042,amber)
B(0,-.565,-.676,2.142,.18,.197,navy)
for s in [-1,1]:
    B(s*.657,-.47,-.644,.248,.149,.072,grip)
    for j in range(4):B(s*.657,-.516+j*.029,-.603,.205,.009,.022,iron)
B(-.032,-.382,-.756,.626,.19,.176,navy)
B(-.032,-.413,-.692,.615,.154,.122,grip)
for x in [-.206,.137]:
    Z(x,-.402,-.625,.047,.088,alloy,32)
    Z(x,-.402,-.594,.028,.078,deep,32)
    for j in range(12):
        t=pi*(j/9.-.111)
        beam((x+.055*cos(t),-.402+.055*sin(t),-.578),
             (x+.071*cos(t),-.402+.071*sin(t),-.578),.006,.006,white if j<10 else coral)
    Z(x,-.402,-.573,.032,.011,gold,12)
B(.404,-.414,-.676,.269,.153,.12,grip)
B(.404,-.414,-.604,.241,.118,.026,navy)
for j in range(5):
    B(.315+.046*j,-.46,-.586,.023,.009,.007,cyan if j<4 else gold)
batch('CrewCab',(3.35,1.864,3.34),.005)
for j in range(48):
    t=pi*j/24
    t2=t+pi/24
    pipe((.184*cos(t),.184*sin(t),0),(.184*cos(t2),.184*sin(t2),0),.018,amber if j in [11,12] else grip,10)
for s in [-1,1]:
    beam((0,-.023,0),(s*.175,.024,0),.043,.036,iron)
    beam((0,-.037,0),(s*.057,-.17,0),.033,.017,steel)
    B(s*.101,.01,.023,.061,.033,.021,navy)
    for j in [-1,1]:B(s*.101+.013*j,.01,.036,.008,.015,.007,shell)
Z(0,0,0,.063,.071,grip,20)
Z(0,0,.026,.031,.049,navy,20)
Z(0,0,.043,.014,.028,alloy,8)
Z(0,0,.054,.013,.019,aqua_dark,8)
batch('Steering',(3.328,1.513,2.803),.002)
bpy.ops.object.select_all(action='DESELECT')
bpy.ops.wm.save_as_mainfile(filepath=str(base/'art'/'HarborFreight.blend'))
bpy.ops.export_scene.gltf(filepath=str(base/'game'/'freight.glb'),export_format='GLB',export_yup=True,export_apply=True)
