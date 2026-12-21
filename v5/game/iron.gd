extends RefCounted
# A station has three separate values: the latched weight, this change's
# destination and the latest wheel request. Never unload a moving bar.
var club
var machines=[]
var restored=false
const TOP=.911
const STEP=.048
const STROKE=.386
func setup(owner):
	club=owner
	var pieces=preload("res://iron.glb").instantiate()
	for o in pieces.get_children():club.hardware[o.name]=o.mesh
	pieces.free()

func build(st,initial):
	st.kg=initial
	st.goal=initial
	st.next_kg=initial
	st.swap=-1.
	st.bar=st.k in [1,10]
	st.increment=20 if st.bar else 5
	st.max_kg=140 if st.bar else 80
	st.plates=[]
	machines.append(st)
	if st.bar:
		st.move=club.unit(st.root,"LoadBar",Vector3(0,1.433,-.177) if st.k==1 else Vector3(0,.304,0))
		if st.k==10:
			st.main=st.move
			for s in [-1,1]:club.unit(st.root,"BarCradle",Vector3(.591*s,.093,0))
		st.clips=[]
		for s in [-1,1]:
			st.clips.append(club.unit(st.move,"BarLock"))
			for j in 6:
				var plate=club.unit(st.move,"Bumper"+str(j%3))
				club.text3(plate,Vector3(.028*s,.11,0),"10",.054,club.CHALK,PI*.5*s)
				st.plates.append(plate)
		st.display=club.text3(st.root,Vector3(0,.094,.838),"",.151,club.INK)
		st.display.rotation.x=-PI*.5
	else:
		var column=Vector3(.82,0,.10)
		st.tower=club.unit(st.root,"SelectorFrame",column)
		st.sheave=club.unit(st.tower,"Sheave",Vector3(0,1.798,0))
		st.pin=club.unit(st.tower,"SelectorPin")
		st.load=club.unit(st.root,"SelectorHead",column)
		st.display=club.text3(st.tower,Vector3(0,1.632,.15),"",.085,club.AQUA)
		for j in 16:
			var plate=club.unit(st.tower,"PlateOff")
			club.text3(plate,Vector3(.111,.003,.085),str((j+1)*5),.027,club.CHALK)
			st.plates.append(plate)
	settle(st)

func restore():
	restored=true
	for st in machines:
		var requested=club.book.loads.get(st.id,st.kg)
		if requested is int and requested>=st.increment and requested<=st.max_kg and requested%st.increment==0:
			st.kg=requested
			st.goal=st.kg
			st.next_kg=st.kg
			settle(st)

func settle(st):
	st.display.text="%d KG"%st.kg
	st.swap=-1.
	if st.bar:
		bar_pose(st,1.)
	else:
		for i in 16:
			st.plates[i].mesh=club.hardware["PlateOn" if i<st.kg/5 else "PlateOff"]
		stack_pose(st,0.)

func request(st,step):
	var choose=clampi(st.goal+step*st.increment,st.increment,st.max_kg)
	if choose==st.goal:
		club.sound("plate",-17.,.77)
		return false
	st.goal=choose
	club.book.loads[st.id]=choose
	club.sound("iron",-14.,1.44 if step>0 else 1.06)
	return true

func busy(st):
	return st.swap>=0. or st.goal!=st.kg

func tick(dt,active,in_motion):
	if not restored:restore()
	for st in machines:
		if st.swap<0.:
			if st.goal==st.kg or (st.id==active and in_motion):continue
			st.next_kg=st.goal
			st.swap=0.
			club.sound("iron",-11.,.87 if st.bar else 1.19)
		st.swap=minf(1.,st.swap+dt/(.53 if st.bar else .445))
		if st.bar:bar_pose(st,st.swap)
		else:stack_pose(st,0.)
		if st.swap>=1.:
			st.kg=st.next_kg
			settle(st)
			club.sound("plate",-7. if st.bar else -10.,.91 if st.bar else 1.49)

func stack_pose(st,flex):
	var travel=STROKE*flex
	st.load.position.y=TOP+.041+travel
	st.sheave.rotation.x=-travel/.081
	var layers=st.kg/5
	for j in 16:
		st.plates[j].position.y=TOP-STEP*j+(travel if j<layers else 0.)
	var row=float(layers-1)
	var pull=0.
	if st.swap>=0.:
		pull=smoothstep(0.,.27,st.swap)*(1.-smoothstep(.74,1.,st.swap))
		row=lerpf(row,float(st.next_kg/5-1),smoothstep(.26,.73,st.swap))
	st.pin.position=Vector3(0,TOP-STEP*row+travel,pull*.214)
	st.pin.rotation.z=.48*pull

func bar_pose(st,u):
	var old=st.kg/20-1
	var new_count=st.next_kg/20-1
	var out=smoothstep(0.,.245,u)*(1.-smoothstep(.765,1.,u))
	var count=lerpf(float(old),float(new_count),smoothstep(.25,.75,u))
	for side in 2:
		var sign_x=-1. if side==0 else 1.
		var lock=st.clips[side]
		lock.position.x=sign_x*lerpf(.744+.057*count,1.393,out)
		lock.rotation.x=-.72*out
		for j in 6:
			var o=st.plates[side*6+j]
			var added=j>=old and j<new_count
			var removed=j>=new_count and j<old
			var slide=0.
			if added or removed:
				var order=j-mini(old,new_count)
				var time=u if added else 1.-u
				slide=1.-smoothstep(.196+order*.04,.594+order*.035,time)
			o.visible=(j<mini(old,new_count) or ((added or removed) and slide<.999))
			o.position.x=sign_x*lerpf(.742+.057*j,1.179+.03*j,slide)
			o.rotation.x=slide*1.18
			o.scale=Vector3.ONE*(1.-.987*smoothstep(.73,1.,slide))
