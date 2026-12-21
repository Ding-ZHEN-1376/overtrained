extends Control
# Shared, resolution-independent pictograms. Reference box is 32 px square.
const DARK_INK="09182c"
const SUN_INK="ffed23"
const ICE_INK="4cf1df"
const WHITE_INK="fffdf5"
func stroke(pts,col,width=2.2):
	var path=PackedVector2Array()
	for i in range(0,pts.size(),2):path.append(Vector2(pts[i],pts[i+1]))
	draw_polyline(path,Color(col),width,true)
func fill_shape(pts,col):
	var path=PackedVector2Array()
	for i in range(0,pts.size(),2):path.append(Vector2(pts[i],pts[i+1]))
	draw_colored_polygon(path,Color(col))
func circ(x,y,r,col):
	draw_circle(Vector2(x,y),r,Color(col),true,-1,true)
func block(x,y,w,h,col):
	draw_rect(Rect2(x,y,w,h),Color(col))
func roundline(a,b,th,col):
	draw_line(a,b,Color(col),th,true)
	draw_circle(a,th*.5,Color(col),true,-1,true)
	draw_circle(b,th*.5,Color(col),true,-1,true)
func symbol(kind,x,y,px,paint=WHITE_INK,accent=SUN_INK):
	draw_set_transform(Vector2(round(x),round(y)),0,Vector2.ONE*(px/32.))
	match kind:
		"book":
			fill_shape([-14,-11,-6,-11,-1,-9,-1,13,-6,10,-14,10],paint)
			fill_shape([14,-11,6,-11,1,-9,1,13,6,10,14,10],paint)
			for i in 3:
				for j in [-1,1]:stroke([4*j,-5+5*i,10*j,-6+5*i],accent,1.7)
		"tune":
			for i in 3:
				var u=[-5,6,-2][i]
				var v=-9+i*9
				roundline(Vector2(-13,v),Vector2(13,v),2.7,paint)
				circ(u,v,4.5,accent)
				circ(u,v,1.9,DARK_INK)
		"restart":
			draw_arc(Vector2.ZERO,11,-2.55,2.93,32,Color(paint),3.5,true)
			fill_shape([-13,-14,-13,-2,-1,-4],accent)
		"exit":
			stroke([1,-7,1,-13,-12,-13,-12,13,1,13,1,7],paint,3.)
			stroke([-5,0,13,0],accent,3.5)
			stroke([6,-7,13,0,6,7],accent,3.5)
		"sound","silent":
			fill_shape([-14,-5,-9,-5,-2,-12,0,-12,0,12,-2,12,-9,5,-14,5],paint)
			if kind=="silent":
				stroke([5,-5,14,5],accent,2.7)
				stroke([14,-5,5,5],accent,2.7)
			else:
				for r in [8,13]:draw_arc(Vector2(-1,0),r,-.94,.94,18,Color(accent),2.6,true)
		"map":
			fill_shape([-14,-10,-6,-14,-6,9,-14,13],paint)
			fill_shape([-4,-14,4,-9,4,14,-4,9],accent)
			fill_shape([6,-9,14,-14,14,9,6,14],paint)
		"hospital":
			block(-13,-4,26,8,paint)
			block(-4,-13,8,26,paint)
		"school":
			fill_shape([-16,-5,0,-13,16,-5,0,3],paint)
			fill_shape([-10,0,0,5,10,0,10,7,0,12,-10,7],paint)
			stroke([14,-5,14,6],accent,2.)
			circ(14,7,2.2,accent)
		"hall":
			fill_shape([-15,-6,0,-14,15,-6],paint)
			block(-14,-5,28,2.2,paint)
			for i in 4:block(i*6-11,-1,4,10,paint)
			block(-14,10,28,3,paint)
		"mall":
			fill_shape([-11,-6,11,-6,14,13,-14,13],paint)
			draw_arc(Vector2(0,-5),6,PI,TAU,18,Color(paint),3,true)
			stroke([-6,0,0,5,7,-2],accent,2.7)
		"home":
			fill_shape([-15,0,0,-14,15,0,11,0,11,12,3,12,3,3,-3,3,-3,12,-11,12,-11,0],paint)
		"arena":
			fill_shape([-15,13,-15,-6,-9,-6,-9,-10,-4,-10,-4,-13,4,-13,4,-10,9,-10,9,-6,15,-6,15,13,4,13,4,7,-4,7,-4,13],paint)
			if accent!=paint:
				block(-11,-1,22,2.4,accent)
				for s in [-1,1]:block(s*8-2,-5,4,10,accent)
		"water":
			for i in 3:
				var h=-7+i*8
				stroke([-14,h,-9,h-3,-4,h,0,h+1,5,h-2,9,h-2,14,h],paint,3.1)
		"car":
			fill_shape([-14,1,-11,-1,-8,-9,8,-9,11,-1,14,1,14,9,-14,9],paint)
			fill_shape([-6,-6,6,-6,8,-1,-8,-1],DARK_INK)
			for i in [-1,1]:
				block(i*10-2.5,8,5,4,paint)
				circ(i*9,4,2.2,accent)
		"seat":
			block(-12,-9,24,10,paint)
			block(-14,3,28,4,accent)
			for i in [-1,1]:block(i*10-1.7,7,3.4,6,paint)
		"strength":
			fill_shape([-15,8,-12,0,-9,-10,-4,-14,2,-12,2,-5,-4,-5,-6,-1,-6,3,-2,0,2,0,5,2,7,-1,12,-2,15,1,15,8,9,13,-3,13,-11,11],paint)
			stroke([-6,3,-3,6,0,5],DARK_INK,1.5)
			stroke([6,5,8,2,11,2],DARK_INK,1.5)
			stroke([-12,-2,-7,0],accent,2.5)
		"pair":
			block(-15,-2,30,4,paint)
			for s in [-1,1]:
				block(8*s-2.6,-9,5.2,18,paint)
				block(13*s-1.3,-6,2.6,12,accent)
		"bench":
			stroke([-12,11,-9,1,9,1,12,11],paint,3.5)
			stroke([-15,-2,-5,-2,11,-13],accent,5)
		"energy":
			fill_shape([-4,-14,12,-14,1,-2,10,-2,-10,15,-4,3,-12,3],paint)
		"coin":
			circ(0,0,14,"f68e22")
			circ(0,-1,11.7,"ffdc3d")
			stroke([-5,-7,0,-1,5,-7],"a05a1e",2.45)
			stroke([0,-1,0,7],"a05a1e",2.4)
			for h in [0,3]:block(-5,h,10,1.8,"a05a1e")
		"food":
			fill_shape([-15,-2,15,-2,12,5,6,10,-6,10,-12,5],paint)
			block(-7,11,14,2.5,paint)
			for i in 3:
				var a=i*7-7
				stroke([a,-5,a-1.8,-8,a,-12],accent,2.3)
		"lab":
			block(-5,-14,10,3,paint)
			stroke([-3,-13,-3,-5,-11,8,-11,11,11,11,11,8,3,-5,3,-13],paint,2.5)
			fill_shape([-4,0,4,0,9,9,-9,9],accent)
			circ(-3,6,1.7,DARK_INK)
			circ(2,3,1.3,DARK_INK)
		"box":
			fill_shape([0,-14,14,-7,0,0,-14,-7],accent)
			fill_shape([-14,-5,-1,2,-1,15,-14,8],paint)
			fill_shape([14,-5,1,2,1,15,14,8],paint)
			stroke([6,4,10,2],DARK_INK,2.4)
			stroke([-7,-10,6,-3],DARK_INK,2.)
		"truck":
			block(-15,-10,17,14,paint)
			fill_shape([4,-6,10,-6,15,0,15,6,4,6],accent)
			fill_shape([6,-4,9,-4,12,0,6,0],DARK_INK)
			block(-15,3,29,4,paint)
			for i in [-9,9]:
				circ(i,7,5,DARK_INK)
				circ(i,7,3.3,paint)
		"height":
			stroke([-6,-13,-11,-13,-11,13,-6,13],paint,2.6)
			stroke([4,-11,4,11],accent,2.9)
			stroke([-2,-6,4,-12,10,-6],accent,2.9)
			stroke([-2,6,4,12,10,6],accent,2.9)
		"scale":
			fill_shape([-11,-13,11,-13,14,-10,12,12,-12,12,-14,-10],paint)
			fill_shape([-10,-6,-5,-9,5,-9,10,-6,5,0,-5,0],DARK_INK)
			stroke([0,1,3,-7],accent,2.)
		"drop":
			fill_shape([0,-15,8,-3,11,3,10,8,5,13,-5,13,-10,8,-11,3,-8,-3],paint)
			stroke([-7,3,-6,6,-3,9],DARK_INK,2.2)
		"clock":
			draw_arc(Vector2.ZERO,11.4,0,TAU,30,Color(paint),2.6,true)
			stroke([0,-7,0,0,6,3],accent,2.6)
		"focus":
			draw_arc(Vector2.ZERO,11.4,0,TAU,30,Color(paint),2.45,true)
			circ(0,0,4,accent)
			for i in [-1,1]:
				block(i*12-1.5,-1,4,2,paint)
				block(-1,i*12-1.5,2,4,paint)
		"lock":
			draw_arc(Vector2(0,-4),6.5,PI,TAU,15,Color(paint),3,true)
			block(-8,-5,3,5,paint)
			block(5,-5,3,5,paint)
			block(-11,-2,22,15,paint)
			circ(0,4,2.5,DARK_INK)
			block(-1,5,2.3,4,DARK_INK)
		"camera":
			fill_shape([-14,-7,-6,-7,-4,-11,4,-11,6,-7,14,-7,14,11,-14,11],paint)
			circ(0,2,7,DARK_INK)
			circ(0,2,4,accent)
		"pin":
			circ(0,-4,10.7,paint)
			fill_shape([-9,2,9,2,0,15],paint)
			circ(0,-4,4.4,DARK_INK)
		"path":
			fill_shape([0,-15,13,12,0,6,-13,12],paint)
		"back":
			stroke([-5,-11,-13,-4,-5,3],paint,3)
			stroke([-11,-4,5,-4,10,-2,12,3,10,8,5,10,-4,10],paint,3)
		"play":
			fill_shape([-8,-11,11,0,-8,11],paint)
		"pause":
			block(-9,-10,6,20,paint)
			block(3,-10,6,20,paint)
		"check":
			stroke([-11,-1,-3,7,12,-9],paint,4.3)
		"arrow":
			stroke([-12,0,11,0],paint,3.2)
			stroke([3,-8,12,0,3,8],paint,3.2)
		"star":
			fill_shape([0,-15,4,-5,15,-4,7,3,9,14,0,8,-9,14,-7,3,-15,-4,-4,-5],paint)
		"hydrant":
			circ(0,-6,7,paint)
			block(-7,-6,14,17,paint)
			block(-12,-2,24,7,paint)
			block(-10,10,20,3,accent)
			circ(0,2,5,DARK_INK)
			circ(0,2,3,accent)
		"tree":
			block(-2,5,4,9,paint)
			circ(-6,0,7,accent)
			circ(6,0,7,accent)
			circ(0,-7,8,paint)
		"tower","gym":
			block(-11,-13,16,26,paint)
			block(4,-5,9,18,accent)
			for i in 3:
				for j in 2:block(-8+6*j,-9+7*i,3.5,4,DARK_INK)
			if kind=="gym":
				block(-15,-4,30,12,DARK_INK)
				block(-13,1,26,2,accent)
				for s in [-1,1]:block(s*9-2,-2,4,8,accent)
		"lamp":
			stroke([-6,14,-6,-10,7,-10],paint,3)
			fill_shape([2,-8,12,-8,15,-3,-1,-3],accent)
			for i in 3:block(1+5*i,0,2,4,accent)
		"person":
			circ(0,-10,4.9,paint)
			stroke([-11,4,-7,-3,7,-3,11,4],paint,3.3)
			block(-5,-4,10,10,accent)
			stroke([-6,14,-3,5,3,5,6,14],paint,4)
		"pizza":
			fill_shape([-12,-9,-4,-12,4,-12,12,-9,0,14],accent)
			stroke([-12,-9,-4,-12,4,-12,12,-9],"ff8f38",4.)
			for p in [Vector2(-4,-5),Vector2(4,-3),Vector2(0,3)]:circ(p.x,p.y,2.4,"fb5633")
		"motor":
			block(-12,-10,20,20,paint)
			block(8,-5,6,10,accent)
			for j in 3:block(-9+j*5,-7,2,14,DARK_INK)
		"wheel","left","right","middle":
			var pts=[-10,-5,-9,-10,-5,-14,5,-14,9,-10,10,-5,10,6,8,11,4,14,-4,14,-8,11,-10,6,-10,-5]
			fill_shape(pts,DARK_INK)
			stroke(pts,paint,2.)
			if kind in ["left","right"]:
				var s=-1 if kind=="left" else 1
				fill_shape([1.2*s,-12,5*s,-12,8*s,-9,8*s,-2,1.2*s,-2],accent)
				block(-9,-1,18,1.6,paint)
			else:
				block(-2.1,-11,4.2,10,accent)
				if kind=="wheel":
					stroke([13,-4,17,-8,21,-4],accent,2.)
					stroke([13,4,17,8,21,4],accent,2.)
	draw_set_transform(Vector2.ZERO)

# A tiny two-frame silhouette becomes animated on the currently selected tile.
func exercise(which,x,y,px,on,phase):
	draw_set_transform(Vector2(x,y),0,Vector2.ONE*(px/54.))
	var ink=DARK_INK if on else "c0d7ec"
	var grip="f44827" if on else ICE_INK
	var rail="2e7597" if on else "6684a0"
	var a=phase if on else .77
	if which>=18:
		var hip=Vector2(-5,9)
		var tilt=[0.,-.52,0.,-1.30][which-18]
		var head=hip+Vector2(24,0).rotated(tilt)
		var pivot=hip.lerp(head,.69)
		var hang=[Vector2(-3,-11),Vector2(0,-10),Vector2(-20,-3),Vector2(-9,-4)][which-18]
		var lift=[Vector2(0,-22),Vector2(7,-19),Vector2(-4,-15),Vector2(-4,-13)][which-18]
		var fist=pivot+hang.lerp(lift,a)
		stroke([-18,21,-10,13,9,13,18,21],rail,2.8)
		roundline(hip+Vector2(-11,4.5),hip+Vector2(0,4.5),3.1,rail)
		roundline(hip+Vector2(0,4.5),head+Vector2(4,4.5),3.1,rail)
		roundline(hip,hip.lerp(head,.74),7,ink)
		circ(head.x,head.y-1,4.5,ink)
		stroke([-5,9,-18,7,-23,19],ink,4.4)
		var elbow=pivot.lerp(fist,.56)+Vector2(-5,2)*(1.-a)
		roundline(pivot,elbow,3.7,ink)
		roundline(elbow,fist,3.8,ink)
		circ(fist.x,fist.y,5.5,grip)
		circ(fist.x,fist.y,1.7,ink)
	else:
		var up=4.*a if which==16 else 0.
		var dx=8. if which==15 else 0.
		var shoulder=Vector2(-dx,-7-up)
		var hip=Vector2(0,6-up)
		circ(-dx*1.6,-16-up,4.8,ink)
		roundline(shoulder,hip,9,ink)
		for s in [-1,1]:
			roundline(hip+Vector2(s*2,0),Vector2(s*7,20-up),4,ink)
			var elbow=shoulder+Vector2(s*10,8)
			var fist=elbow+Vector2(s*5,9-19*a)
			if which==14:
				fist=shoulder+Vector2(s*(12+10*a),15-17*a)
				elbow=shoulder.lerp(fist,.63)
			elif which==15:
				elbow=shoulder+Vector2(s*7+10*a,10-11*a)
				fist=elbow+Vector2(-3,8)
			elif which==16:
				fist=elbow+Vector2(s*2,8)
				stroke([s*7,19-up,s*10,21],ink,3.6)
				stroke([s*19,1,s*19,-10],grip,2)
				fill_shape([s*19,-14,s*23,-8,s*15,-8],grip)
			roundline(shoulder+Vector2(s*4,0),elbow,4,ink)
			roundline(elbow,fist,3.7,ink)
			circ(fist.x,fist.y,4.6,grip)
			circ(fist.x,fist.y,1.45,ink)
	draw_set_transform(Vector2.ZERO)
