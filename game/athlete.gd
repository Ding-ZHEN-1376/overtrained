extends "res://world.gd"
var body={}
var hands={}
var viewmodel
var props=[]
var base=[]
var bulk=0.
var size=1.
var step=0.
var walking=false
var train=-1
var action=0.
var t=0.
var combo=0
var state="town"
var third=false
var inspect=false
var fp=true
var yaw=0.
var pitch=-.12
var pos=Vector3(0,.14,8.1)
var shake=0.
var impact=0.
var flight=0.
var jump_y=0.
var speed_y=0.
var step_count=0
var cam_distance=0.
var cam_blocked=false
func spawn():
	viewmodel=node(cam)
	viewmodel.scale=Vector3.ONE*.19
	for k in kit:
		if k in ["Squat","Curl","Bag","Oak"]:continue
		body[k]=part(hero,k)
		if k.begins_with("Fore") or k.begins_with("Glove"):
			hands[k]=part(viewmodel,k)
			hands[k].cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for item in things:
		base.append(item.transform)
		var o=node(self)
		var copy=mesh(o,item.mesh,Vector3.ZERO,Vector3.ONE)
		if item==things[0]:mesh(o,item.mesh,Vector3.ZERO,Vector3.ONE)
		o.visible=false
		props.append(o)
	hero.visible=false

func pivot(o,a,b,s):
	var axis=(a-b).normalized()
	var x=axis.cross(Vector3.BACK)
	if x.length()<.12:x=Vector3.RIGHT
	x=x.normalized()
	o.basis=Basis(x,axis,x.cross(axis).normalized()).scaled_local(Vector3(s,a.distance_to(b)/.33,s))
	o.position=a

func animate():
	var m=bulk
	var breath=.012*sin(t*3.)
	var flex=sin(action*PI)
	var thrust=pow(maxf(0,1.-absf(action-.43)*2.36),.65)
	var punch=train in [2,6,7,8,9]
	var squat=flex if train==1 else (.42*flex if train in [3,5] else (thrust if train==7 else 0.))
	var h=breath- .345*squat + (.034*abs(sin(step)) if walking else 0.)
	var shoulder= .235+.143*m
	var chest=1.+m*.81
	var arm=1.+m*1.22+flex*.12
	var hip=.12+.059*m
	var lean=thrust*.17 if punch else 0.
	var flying=state=="fly"
	var pose=inspect and train<0
	var v=Vector3(0,h,-lean)
	body.Core.position=Vector3(0,1,0)+v
	body.Core.scale=Vector3(1.+.37*m,1.,1.+.45*m)
	body.Chest.position=Vector3(0,1.39,0)+v
	body.Chest.scale=Vector3(chest,1.+.6*m+.07*flex,chest)
	body.Head.position=Vector3(0,1.57+.05*m,0)+v
	body.Head.rotation.x=.08*sin(t*1.6)-.23*squat+.3*lean
	body.Belt.position=Vector3(0,.95+h,.085*squat-lean*.6)
	body.Belt.scale=Vector3(1.+.48*m,1,1.+.47*m)
	var stride=sin(step)*.29 if walking else 0.
	var both=[]
	var handle=.39+.125*m
	var lift_y=1.23+.89*flex-.2*squat+h
	var lift_z=-.55-.06*m
	if train==4:lift_y=1.01+.57*flex
	if train==1:
		lift_y=1.53+h
		lift_z=-.236
	for i in [-1,1]:
		var k="L" if i<0 else "R"
		var top=Vector3(i*hip,.885+h*.84,.078*squat-lean*.49)
		var foot=Vector3(i*(hip+.046),.11+maxf(0,stride*i)*.49,stride*i)
		if flying:foot+=Vector3(0,.08,.4*i)
		var knee=(foot+top)*.5+Vector3(.08*squat*i,0,-.055-.31*sqrt(squat)-abs(stride)*.45)
		pivot(body["Thigh"+k],top,knee,1.+.67*m)
		body["Thigh"+k].scale.y*=.33/.418
		pivot(body["Shin"+k],knee,foot,1.+.6*m)
		body["Shin"+k].scale.y*=.33/.362
		body["Boot"+k].position=foot
		body["Boot"+k].scale=Vector3.ONE*(1.+.34*m)
		body["Boot"+k].rotation.y=-i*.14
		var a=Vector3(i*shoulder,1.448,0)+v
		var wrist=Vector3(i*(shoulder+.13+.09*m),1.+h+.05*i,-.316+stride*i*.84-.09*m)
		var elbow_dir=Vector3(i*.39,-1.,.32)
		var hitting=punch and i==(1 if combo%2==0 else -1)
		if train==0:
			wrist=Vector3(i*(shoulder+.075),.88+.56*flex,-.34-.19*sin(flex*PI))
			elbow_dir=Vector3(i*.23,-.58,.87)
		if train in [1,3,4,5]:
			wrist=Vector3(i*handle,lift_y,lift_z)
		if punch:
			wrist=Vector3(i*shoulder,1.36+h,-.44)
			if hitting:wrist+=Vector3(-i*.22,.089,-.53)*thrust
		if train==2 and hitting:wrist.y-=.48*thrust
		if train==7 and hitting:wrist=Vector3(.14,1.75-1.58*thrust,-.66)
		if pose or flying:
			wrist=Vector3(i*shoulder,1.89+.045*sin(t*4),-.14)
			elbow_dir=Vector3(i,0,0)
			if flying and i>0:wrist=Vector3(.11,1.78,-.69)
		var normal=(wrist-a).normalized()
		var extension=sqrt(maxf(.004,.1225-a.distance_squared_to(wrist)*.25))
		var elbow=(a+wrist)*.5+elbow_dir.slide(normal).normalized()*extension
		pivot(body["Bicep"+k],a,elbow,arm)
		pivot(body["Fore"+k],elbow,wrist,1.+m*.92)
		var g=body["Glove"+k]
		g.position=wrist
		g.rotation=Vector3(1.44 if punch or flying else (2.45 if pose or train in [3,4,5] else .87),-i*.18,0)
		g.scale=Vector3.ONE*(1.+m*.52)
		# A separate near-camera rig keeps the punching arm readable at every world scale.
		var w=Vector3(i*(.303+.048*m),-.226+.026*i+breath,-.533)
		w+=Vector3(stride*.047,abs(stride)*.088,0)
		if hitting:w+=Vector3(-i*.295,.23,-.51)*thrust
		if train==0:w=Vector3(i*.37,-.31+.23*flex,-.7+.072*flex)
		if train in [1,3,4,5]:
			w=Vector3(i*.37,-.298+.35*flex,-.84)
			if train in [3,5]:w=Vector3(i*.4,-.36+.38*flex,-1.04)
			if train==4:w.y=-.33+.3*flex
			if train==1:w.y=-.26+.11*flex
		if flying and i>0:w=Vector3(.273,.026,-.84)
		var l=Vector3(i*(.393+.08*m),-.485,-.076)
		pivot(hands["Fore"+k],l,w,1.04+m*.89)
		hands["Glove"+k].position=w
		hands["Glove"+k].rotation=Vector3(1.94,-i*.32,-i*.09)
		hands["Glove"+k].scale=Vector3.ONE*(1.03+.58*m)
		both.append(w if fp else wrist)
	for j in props.size():
		var o=props[j]
		var active=train==j and j in [0,1,3,4,5] and state=="town"
		o.visible=active
		if j in [0,1,3,4,5]:things[j].visible=not active or (active and o.has_meta("side"))
		if not active:continue
		o.global_transform=viewmodel.global_transform if fp else hero.global_transform
		var item=o.get_child(0)
		var mid=(both[0]+both[1])*.5
		var f=1./size
		if fp and j in [3,5]:f*=.82
		if j==0:
			for r in 2:
				o.get_child(r).position=both[r]+Vector3(0,0,-.058)
				o.get_child(r).scale=Vector3.ONE*(.78 if fp else 1.)
		elif j==1:
			item.position=mid+Vector3(0,0,-.04)
		elif j==4:
			item.rotation.z=-PI/2
			item.scale=Vector3.ONE*f
			item.position=mid+Vector3(-.25*f,.108,-.06)
		else:
			item.scale=Vector3.ONE*f
			item.position=mid+Vector3(0,.072,-(.93 if j==3 else 4.56)*f+.16)
			if fp:item.position.z-=.135
	if things.size()>2:things[2].rotation.x=-.24*impact if train==2 else .0

func camera(dt):
	var m=size
	var d=Basis(Vector3.UP,yaw)
	var r=d*Basis(Vector3.RIGHT,pitch)
	var head=pos+Vector3.UP*(1.68+.043*bulk+.014*sin(t*3.)+.066*abs(sin(step))*float(walking))*m
	if train==1:head.y-=.32*m*sin(action*PI)
	var aim=pos+Vector3.UP*1.09*m
	var desired=aim+r*Vector3(0,.46,3.46+bulk*.64)*m
	var pose_angle=0.
	if inspect:
		desired=aim+d*Vector3(0,.35,-3.94)*m
		if train<0 and state=="town":
			var best=-1.
			for index in [0,1,-1,2,-2,3,-3,4,-4,5,-5,6]:
				var angle=index*PI/6.
				var test_pos=aim+d*Vector3(0,.35,-3.94).rotated(Vector3.UP,angle)*m
				var clearance=aim.distance_to(test_pos)
				for pair in obs:
					if not pair[0].visible:continue
					var q=pair[1].grow(.18+.08*m).intersects_segment(aim,test_pos)
					if q!=null:clearance=minf(clearance,aim.distance_to(q))
				if clearance>best+.005:
					best=clearance
					pose_angle=angle
					desired=test_pos
				if best>3.9*m:break
	if train in [0,1,3,4,5] and third and not inspect:
		desired=aim+d*Vector3(-2.65,1.12,3.0)*m
	if third and not inspect:
		if train in [3,4]:
			aim+=d*Vector3(0,.17,-.23)*m
			desired=aim+d*Vector3(2.26 if pos.x< -4. else -1.77,.78,-2.94)*m
		if train==5:
			aim+=d*Vector3(0,.35,-.33)*m
			desired=aim+d*Vector3(-2.8,.86,3.3)*m
		if train==6 or (state=="town" and levels[0].position.y<-.001 and levels[0].position.y> -2.5):
			aim+=d*Vector3(0,-.16,-.64)*m
			desired=aim+d*Vector3(-2.98,1.14,1.46)*m
	if train==2:r=d*Basis(Vector3.RIGHT,-.64)
	if train==7:r=d*Basis(Vector3.RIGHT,-.72)
	desired.y=maxf(.27,desired.y)
	var dist=aim.distance_to(desired)
	var limit=dist
	if third and state=="town":
		for pair in obs:
			if not pair[0].visible or (train>=0 and train<7 and pair[0]==things[train]):continue
			var bounds=pair[1].grow(.17+.078*m)
			if bounds.has_point(aim) and pair[0]==levels[0]:continue
			var p=bounds.intersects_segment(aim,desired)
			if p!=null:
				limit=minf(limit,maxf(.03,aim.distance_to(p)-.12*m))
	cam_blocked=limit<dist-.01
	if cam_distance<.01:cam_distance=limit
	cam_distance=minf(limit,cam_distance+dt*m*9)
	fp=not third or cam_distance<m*(1.18+bulk*.5)
	hero.visible=not fp
	viewmodel.visible=fp
	hero.position=pos
	hero.rotation.y=yaw+pose_angle
	hero.scale=Vector3.ONE*m
	if fp:
		cam.position=head
		if train==6:cam.position+=d*Vector3(0,0,.39*m)
		if train==7:cam.position.y-=m*.55*sin(action*PI)
		cam.basis=r
	else:
		cam.position=aim+aim.direction_to(desired)*cam_distance
		cam.look_at(aim)
	cam.fov=lerpf(cam.fov,69.+impact*5.+(4. if walking else 0.),minf(dt*12,1.))
	cam.position+=Vector3(randf_range(-1,1),randf_range(-1,1),0)*shake*m
	cam.rotation.z+=.027*impact*(1 if combo%2==0 else -1)
