extends "res://club.gd"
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
var pos=Vector3(-2.32,.14,8.19)
var shake=0.
var impact=0.
var flight=0.
var jump_y=0.
var speed_y=0.
var step_count=0
var cam_distance=0.
var cam_blocked=false
var shoulder_blend=0.
var bench_cam_blend=0.
var bench_enter_view=Transform3D.IDENTITY
var bench_exit_view=Transform3D.IDENTITY
var bench_hold_view=false
var bench_exit_t=0.
var muscles=[]
var layers=[]
func spawn():
	viewmodel=node(cam)
	viewmodel.scale=Vector3.ONE*.19
	for k in kit:
		if k in ["Squat","Curl","Bag","Oak"]:continue
		body[k]=part(hero,k)
		if k.begins_with("Fore") or k.begins_with("Glove"):
			hands[k]=part(viewmodel,k)
			hands[k].cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for n in 20:
		for s in ["L","R"]:
			muscles.append(body["U%02d"%n+s])
	for item in things:
		base.append(item.transform)
		var o=node(self)
		var copy=mesh(o,item.mesh,Vector3.ZERO,Vector3.ONE)
		if item==things[0]:mesh(o,item.mesh,Vector3.ZERO,Vector3.ONE)
		o.visible=false
		props.append(o)
	hero.visible=false
	for k in ["ThighL","ThighR","ShinL","ShinR","BootL","BootR","HemL","HemR"]:
		hands[k]=part(viewmodel,k)
		hands[k].hide()

func pivot(o,a,b,s):
	var axis=(a-b).normalized()
	var x=axis.cross(Vector3.BACK)
	if x.length()<.12:x=Vector3.RIGHT
	x=x.normalized()
	o.basis=Basis(x,axis,x.cross(axis).normalized()).scaled_local(Vector3(s,a.distance_to(b)/.33,s))
	o.position=a

func animate():
	var m=bulk
	var benching=train==18
	var pivot_tilt=Basis(Vector3.RIGHT,PI*.5-bench_angle)
	var hips=Vector3(0,.728,-.157)
	var recline=Transform3D(pivot_tilt,hips-pivot_tilt*Vector3(0,.95,0))
	var levitate=state=="rise" or train==7
	var breath=.012*sin(t*3.)
	var flex=sin(action*PI)
	if WORK.has(train):flex=smoothstep(0.,.445,action)*(1.-smoothstep(.486,1.,action))
	var seated=train in [11,12,13]
	if seated:update_machine(engaged,flex)
	var hauling=not carried.is_empty() and state=="town" and page not in ["intro","body"]
	var bar=train in [1,10]
	var thrust=pow(maxf(0,1.-absf(action-.43)*2.36),.65)
	var punch=train in [2,6,8,9]
	var squat=flex if train==1 else (.42*flex if train in [3,5] else (thrust if train==7 else 0.))
	var h=breath- .345*squat + (.034*abs(sin(step)) if walking else 0.)
	if benching:h=0.
	if seated:h=.668/size-.885
	if train==10:
		squat=1.-flex
		h=-.425*squat
	var adipose=book.padding()
	var shoulder=.229+.104*m+.087*adipose+.04*book.amount(1)+.042*maxf(book.amount(3),book.amount(4))
	var chest=1.+m*.46+.16*adipose
	var arm=1.+m*.63+.405*adipose+flex*.061+.054*maxf(book.amount(3),book.amount(4))
	var hip=.12+.036*m+.044*adipose+.028*maxf(book.amount(16),book.amount(18))
	var lean=thrust*.17 if punch else (.203*squat if train==10 else 0.)
	if active_move==15:lean=.21
	if active_move==16:h+=flex*.129
	var flying=state=="fly"
	var pose=inspect and train<0 and not hauling
	var v=Vector3(0,h,-lean)
	for name in ["Chest","Core","Head","Belt","Build","Chin"]:body[name].rotation=Vector3.ZERO
	body.Core.position=Vector3(0,1,0)+v
	body.Core.scale=Vector3(1.+.23*m+.6*adipose,1.,1.+.27*m+.58*adipose)
	body.Chest.position=Vector3(0,1.39,0)+v
	body.Chest.scale=Vector3(chest,1.+.24*m+.049*flex+.041*pulse,chest)
	body.Head.position=Vector3(0,1.57+.05*m,0)+v
	body.Head.rotation.x=.08*sin(t*1.6)-.23*squat+.3*lean
	body.Belt.position=Vector3(0,.95+h,.085*squat-lean*.6)
	body.Belt.scale=Vector3(1.+.39*m+.48*adipose,1.,1.+.38*m+.58*adipose)
	body.Build.position=Vector3(0,1.16,0)+v
	body.Build.scale=Vector3(.382+.618*adipose,.65+.35*adipose,.242+.758*adipose)
	body.Build.visible=adipose>.071
	body.Chin.position=Vector3(0,1.634+.05*m,0)+v
	body.Chin.scale=Vector3.ONE*(.65+.35*adipose)
	body.Head.scale=Vector3(1.+adipose*.109,1.,1.+adipose*.085)
	if benching:
		for name in ["Chest","Core","Head","Belt","Build","Chin"]:body[name].transform=recline*body[name].transform
	var stride=sin(step)*.29 if walking else 0.
	var both=[]
	var handle=.39+.125*m
	var lift_y=1.23+.89*flex-.2*squat+h
	var lift_z=-.55-.06*m
	if train==4:lift_y=1.13+.86*flex
	if train in [3,5]:lift_y=1.615+.682*flex
	if train==1:
		lift_y=1.47+h
		lift_z=-.291
	if train==10:
		lift_y=lerpf(.29/size,.784,flex)
		lift_z=-.38
	for i in [-1,1]:
		var k="L" if i<0 else "R"
		var top=Vector3(i*hip,.885+h*.84,.078*squat-lean*.49)
		var foot=Vector3(i*(hip+.046),.11+maxf(0,stride*i)*.49,stride*i)
		if active_move==16:foot.y+=.048*flex
		if flying:foot+=Vector3(0,.08,.4*i)
		var knee=(foot+top)*.5+Vector3(.08*squat*i,0,-.055-.31*sqrt(squat)-abs(stride)*.45)
		if seated:
			top=Vector3(i*hip,.659/size,0)
			knee=Vector3(i*.153,.553,-.416)/size
			foot=knee+Vector3(0,-.416,-.022).rotated(Vector3.RIGHT,1.22*flex if train==13 else .08)/size
		if benching:
			top=hips+Vector3(i*hip,-.072,-.036)
			knee=Vector3(i*(hip+.145),.537,-.61)
			foot=Vector3(i*(hip+.142),.096,-.72)
		if levitate:
			knee=Vector3(i*.246,.89+h,-.383)
			foot=Vector3(i*.229,.694+h,-.17)
		pivot(body["Thigh"+k],top,knee,1.+.32*m+.473*adipose)
		body["Thigh"+k].scale.y*=.33/.418
		body["Hem"+k].transform=body["Thigh"+k].transform
		body["Hem"+k].scale*=Vector3(1.+.396*maxf(book.amount(16),book.amount(18)),1.,1.+.421*maxf(book.amount(16),book.amount(17)))
		pivot(body["Shin"+k],knee,foot,1.+.27*m+.212*adipose)
		body["Shin"+k].scale.y*=.33/.362
		body["Boot"+k].position=foot
		body["Boot"+k].scale=Vector3.ONE*(1.+.34*m)
		body["Boot"+k].rotation=Vector3(flex*1.22 if train==13 else (-.38*flex if active_move==16 else 0.),-i*.14,0)
		var a=Vector3(i*shoulder,1.448,0)+v
		var wrist=Vector3(i*(shoulder+.13+.09*m),1.+h+.05*i,-.316+stride*i*.84-.09*m)
		var elbow_dir=Vector3(i*.39,-1.,.32)
		var hitting=punch and i==(1 if combo%2==0 else -1)
		if hauling:
			wrist=Vector3(i*(shoulder+.075),.868+.58*flex,-.34-.197*sin(flex*PI))
			if train<0:wrist+=Vector3(0,h+.18*handoff,-.19*handoff+stride*i*.34)
			elbow_dir=Vector3(i*.23,-.58,.87)
		if hauling and active_move==14:
			wrist=Vector3(i*(shoulder+.097+.527*flex),.87+.621*flex,-.255)
		if hauling and active_move==15:
			wrist=Vector3(i*(shoulder+.066),.828+.44*flex,-.377+.292*flex)
			elbow_dir=Vector3(.32*i,.21,.86)
		if hauling and active_move==16:wrist=Vector3(i*(shoulder+.15),.92+h,-.181)
		if train==17:
			var spin=(1. if combo%2==0 else -1.)*1.116*flex
			wrist=Vector3(i*.186,1.309,-.497).rotated(Vector3.UP,spin)
			body.Chest.rotation.y=spin*.41
		elif freight>=0 and not waybill.back:
			wrist=Vector3(i*.371,1.19+h,-.591)
			if freight==3:wrist=Vector3(i*.38,1.955+h,-.186)
		if train in [1,3,4,5,10]:
			wrist=Vector3(i*handle,lift_y,lift_z)
		if train==11:
			wrist=(engaged.move.position+Vector3(.39*i,-.036,.018))/size
			elbow_dir=Vector3(i*.99,-.81,.19)
		if train==12:
			wrist=(engaged.move.transform*Vector3(.355*i,-.673,-.496))/size
			elbow_dir=Vector3(i,-.44,.32)
		if train==13:
			wrist=Vector3(.321*i,.648,-.108)/size
			elbow_dir=Vector3(i*.71,-.46,.51)
		if punch:
			wrist=Vector3(i*shoulder,1.36+h,-.44)
			if hitting:wrist+=Vector3(-i*.22,.089,-.53)*thrust
		if train==2 and hitting:wrist.y-=.48*thrust
		if train==22:wrist=Vector3(i*(.137 if grab.kind in [0,2,4,6] else shoulder+.046),1.67+.56*flex,-.334)
		if levitate:
			wrist=foot+Vector3(i*.018,-.092,-.067)
			elbow_dir=Vector3(i,-1.,-.1)
		if benching:
			var lateral=(.443-.263*flex) if active_move!=20 else .834-.67*flex
			var reach=.284+.411*flex
			if active_move==20:reach=.095+.618*flex
			wrist=Vector3(i*lateral,1.429,-reach)
			if active_move==19:wrist.y+=.242*flex
			if active_move==21:wrist=Vector3(i*(.392-.12*flex),1.595+.499*flex,-.196)
			elbow_dir=pivot_tilt*Vector3(i,-.55,.6)
			wrist=recline*wrist
			a=recline*a
		if pose or flying:
			wrist=Vector3(i*shoulder,1.89+.045*sin(t*4),-.14)
			elbow_dir=Vector3(i,0,0)
			if flying and i>0:wrist=Vector3(.11,1.78,-.69)
		var normal=(wrist-a).normalized()
		var extension=sqrt(maxf(.004,.1225-a.distance_squared_to(wrist)*.25))
		var elbow=(a+wrist)*.5+elbow_dir.slide(normal).normalized()*extension
		pivot(body["Bicep"+k],a,elbow,arm)
		pivot(body["Fore"+k],elbow,wrist,1.+m*.59+.292*adipose+.33*book.amount(5))
		var g=body["Glove"+k]
		g.position=wrist
		g.rotation=Vector3(1.44 if punch or flying else (2.45 if pose or train in [3,4,5] else .87),-i*.18,0)
		g.scale=Vector3.ONE*(1.+m*.52)
		# A separate near-camera rig keeps the punching arm readable at every world scale.
		var w=Vector3(i*(.413+.051*m),-.286+.021*i+breath,-.636)
		w+=Vector3(stride*.047,abs(stride)*.088,0)
		if state=="town" and not hauling and train<0 and (nearby.get("k",-1)==0 or (pos.z< -7. and pos.z> -32.)):
			w+=Vector3(.133*i,-.105,0.)
		if hitting:w+=Vector3(-i*.295,.23,-.51)*thrust
		if hauling:w=Vector3(i*.342,-.317+.218*flex,-.654+.121*flex)
		if hauling and train<0:
			var raise=sin(handoff*PI)
			w=Vector3(i*(.449-.071*raise),-.342-.25*handoff+.14*raise+breath+.033*stride*i,-.79-.05*handoff)
		if hauling and active_move==14:w=Vector3(i*(.248+.441*flex),-.372+.45*flex,-.782)
		if hauling and active_move==15:w=Vector3(i*.356,-.31+.208*flex,-.922+.408*flex)
		if hauling and active_move==16:w=Vector3(i*.442,-.334+.082*flex,-.722)
		if train==17:w=Vector3(i*.183+(.435 if combo%2 else -.435)*flex,-.197+flex*.081,-.727)
		if benching:
			w=Vector3(i*(.376-.18*flex if active_move!=20 else .707-.546*flex),-.19+.32*flex,-.56-.44*flex)
			if active_move==21:w=Vector3(.336*i,-.23+.608*flex,-.784)
			if active_move==19:w.y+=.091*flex
		if freight>=0 and not waybill.back:w=Vector3(i*.369,-.326+breath,-.946)
		if train in [1,3,4,5]:
			w=Vector3(i*.37,-.298+.35*flex,-.84)
			if train in [3,5]:w=Vector3(i*.4,-.36+.38*flex,-1.04)
			if train==4:w.y=-.33+.3*flex
			if train==1:w.y=-.26+.11*flex
		if flying and i>0:w=Vector3(.273,.026,-.84)
		var l=Vector3(i*(.412+.08*m),-.53,-.076)
		pivot(hands["Fore"+k],l,w,1.04+m*.64+.218*adipose+minf(1.03,.417*book.amount(5)+.153*book.amount(3)))
		hands["Glove"+k].position=w
		hands["Glove"+k].rotation=Vector3(1.94,-i*.32,-i*.09)
		hands["Glove"+k].scale=Vector3.ONE*(1.03+.58*m)
		both.append(w if fp else wrist)
	update_muscles(v,adipose,flex)
	if train==17:
		engaged.move.global_transform=viewmodel.global_transform if fp else hero.global_transform
		engaged.move.global_position=engaged.move.global_transform*((both[0]+both[1])*.5)
	for j in cargo.size():
		var obj=cargo[j]
		obj.visible=freight==j and not waybill.rent and not waybill.back and state=="town" and page not in ["body","intro"]
		if obj.visible:
			obj.global_transform=viewmodel.global_transform if fp else hero.global_transform
			obj.global_position=obj.global_transform*((both[0]+both[1])*.5+Vector3(0,-.071 if fp else .01,-.037))
			if fp:obj.scale*=.942
			if j==1:
				for child in obj.get_children():child.visible=not fp and child.get_index()<mini(waybill.qty,waybill.loaded)-1
			if j==3:
				obj.global_position=hero.global_transform*Vector3(0,1.95+h,-.186)
				obj.rotate_y(PI/2)
	truck.visible=freight>=0 and waybill.rent and state=="town" and page not in ["body","intro"]
	if truck.visible:
		truck.position=pos
		for shelf in truck.get_children():shelf.visible=shelf.get_index()==freight
		truck.rotation.y=yaw
		hero.hide()
		viewmodel.hide()
	if bar:
		var p=Vector3(0,lift_y,lift_z)
		engaged.move.global_position=hero.global_transform*p
		engaged.move.global_basis=hero.global_basis.orthonormalized()
	var anchored=seated or bar
	for k in hands:
		var leg=k.begins_with("Hem") or k.begins_with("Shin") or k.begins_with("Boot") or k.begins_with("Thigh")
		hands[k].visible=not leg or seated or train==10
		if anchored:hands[k].global_transform=body[k].global_transform
		if train==10 and k.begins_with("Fore"):
			# Keep the end of the arm outside the frame without shifting the actual grip.
			var side_sign=-1. if k=="ForeL" else 1.
			var a=cam.global_transform*(Vector3(side_sign*.209,-.471,-.279)*size)
			var b=body["Glove"+k.right(1)].global_position
			pivot(hands[k],viewmodel.to_local(a),viewmodel.to_local(b),(1.+m*.59+.23*adipose+.39*book.amount(5)) * size/.19)
	if train==2:
		engaged.move.rotation.x=-.21*thrust
	for j in props.size():
		var o=props[j]
		var active=(train==j and j in [3,4,5] and state=="town") or (j==0 and (hauling or benching))
		o.visible=active
		if j in [0,1,3,4,5]:things[j].visible=not active or (active and o.has_meta("side"))
		if not active:continue
		o.global_transform=viewmodel.global_transform if fp else hero.global_transform
		var item=o.get_child(0)
		var mid=(both[0]+both[1])*.5
		var f=1./size
		if fp:f=minf(f,.39 if j==3 else .19 if j==5 else .47)
		if fp and j in [3,5]:f*=.82
		if j==0:
			for r in 2:
				o.get_child(r).position=both[r]+Vector3(0,0,-.058)
				o.get_child(r).scale=Vector3.ONE*(1.23 if fp else 1.27)
				o.get_child(r).rotation.z=(-.15 if r==0 else .15)*flex
		elif j==1:
			item.position=mid+Vector3(0,0,-.04)
		elif j==4:
			item.rotation.z=-PI/2
			item.scale=Vector3.ONE*f
			item.position=mid+Vector3(-.25*f,.108,-.06)
		else:
			item.scale=Vector3.ONE*f
			item.position=mid+Vector3(0,.072,-(.93 if j==3 else 4.56)*f+.16) if fp else mid
			if fp:item.position.z-=.135
	if things.size()>2:things[2].rotation.x=-.24*impact if train==2 else .0

func update_muscles(v,pad,flex):
	# Local muscle centres are mapped to the current limb transforms. Growth is radial.
	var m=bulk
	var offset=[Vector3(.008,-.006,-.053),Vector3(.055,-.005,0),Vector3(.008,-.018,.056),
		Vector3(0,-.177,-.049),Vector3(0,-.161,.043),Vector3(0,-.105,0),
		Vector3(.109,.054,-.101),Vector3(.111,-.026,-.104),Vector3(.095,.108,.067),Vector3(.166,-.061,.054),
		Vector3(.099,.002,.093),Vector3(.052,.157,-.106),Vector3(.122,.164,-.062),Vector3(.053,.177,.094),
		Vector3(.098,-.045,.086),Vector3(.148,-.016,.043),Vector3(.007,-.263,-.049),
		Vector3(.005,-.245,.046),Vector3(-.051,-.208,.001),Vector3(0,-.143,.032)]
	for n in 20:
		var gain=book.amount(n)
		var fired=active_move>=0 and n in book.EX[active_move][1]
		var amp=1.+gain*(1.16 if n in [3,4,19,0,1,2] else .88)+(.14*flex+.09*pulse if fired else 0.)
		var s=Vector3(amp,1.+.166*gain,amp)
		if n in [6,7,8,9,10,11,12,13,14,15]:s=Vector3(1.+gain*.376,1.+gain*.24,amp)
		for j in 2:
			var k="L" if j==0 else "R"
			var ob=muscles[n*2+j]
			var par=body.Chest
			if n<5:par=body["Bicep"+k]
			elif n==5:par=body["Fore"+k]
			elif n in [11,12,13]:par=body.Core
			elif n in [14,15]:par=body.Belt
			elif n in [16,17,18]:par=body["Thigh"+k]
			elif n==19:par=body["Shin"+k]
			var rel=offset[n]
			rel.x*=(-1 if j==0 else 1)
			var basis=par.basis
			if n in [5,16,17,18,19]:basis=basis.scaled_local(Vector3(.92,1,.92))
			ob.transform=Transform3D(basis.scaled_local(s),par.transform*rel)
			if n in [6,7,8,9,10]:
				ob.scale*=Vector3(1.+m*.205,1.+m*.227,1.+m*.217)
			if n in [11,12]:ob.visible=pad<.68
			if n in [0,1,2,3,4]:ob.scale*=Vector3.ONE*(1.-pad*.177)
			if n in [3,4]:ob.scale*=Vector3(1.+.157*m,1.,1.+.157*m)
func camera(dt):
	var m=size
	var d=Basis(Vector3.UP,yaw)
	var r=d*Basis(Vector3.RIGHT,pitch)
	var head=pos+Vector3.UP*(1.68+.043*bulk+.014*sin(t*3.)+.066*abs(sin(step))*float(walking))*m
	if train in [1,10]:head.y+=.078
	if train==1:head.y-=.32*m*sin(action*PI)
	var aim=pos+Vector3.UP*1.09*m
	if train in [11,12,13]:
		head=pos+Vector3.UP*(.663+.812*m)
		aim=pos+Vector3.UP*.997
		r=d*Basis(Vector3.RIGHT,{11:-.18,12:-.539,13:-.987}[train])
	if train==11:
		head.z+=.092
		r=d*Basis(Vector3.RIGHT,.245-.80*sin(action*PI))
	if train==10:
		head.y-=.42*m*(1.-sin(action*PI))
		r=d*Basis(Vector3.RIGHT,-.923)
	if train==1:r=d*Basis(Vector3.RIGHT,-.543)
	if train==18:
		aim=pos+Vector3(0,.885,.116)
		head=pos+Vector3(0,.756,-.157)+Vector3(0,.721,0).rotated(Vector3.RIGHT,PI/2.-bench_angle)
		r=d*Basis(Vector3.RIGHT,1.21-bench_angle*.69)
	var desired=aim+r*Vector3(0,.46,3.46+bulk*.64)*m
	# Drift over the shoulder in the weight aisle, so the pad is still visible in front of the player.
	var preview_seat=not carried.is_empty() and nearby.get("k",-1)==18 and train<0 and not inspect
	shoulder_blend=move_toward(shoulder_blend,1. if preview_seat else 0.,dt*4.)
	if third and shoulder_blend>.0 and train<0:
		var offset=-1.84 if pos.x>0 else 1.84
		desired+=d*Vector3(offset,.312,-.397)*shoulder_blend
		aim+=d*Vector3(offset*.404,-.16,-.51)*shoulder_blend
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
		if freight>=0:desired=aim+d*Vector3(-3.52 if sin(yaw)>0 else 3.52,.807,-1.637)*m
		if train==17:desired=aim+d*Vector3(-1.78 if pos.x>0 else 1.78,.58,-2.51)*m
		if train in [1,2,10,11,12,13]:
			desired=aim+d*Vector3(-2.26,.8,-2.46)*minf(m,1.23)
			if train==2:desired=aim+d*Vector3(-2.29,.76,1.4)*m
			if train==13:desired=aim+d*Vector3(-2.43,.58,-1.52)
			if train==11:desired=aim+d*Vector3(-2.62,.668,-1.372)
			if train==1:desired=aim+d*Vector3(-1.065,.416,-3.59)
		if train in [3,4]:
			aim+=d*Vector3(0,.393 if train==3 else .17,-.23)*m
			desired=aim+d*Vector3(2.26 if pos.x< -4. else -1.77,.78,-3.34 if train==3 else -2.94)*m
		if train==5:
			aim+=d*Vector3(0,.35,-.33)*m
			desired=aim+d*Vector3(-2.8,.86,3.3)*m
		if train==6 or (state=="town" and levels[0].position.y<-.001 and levels[0].position.y> -2.5):
			aim+=d*Vector3(0,-.16,-.64)*m
			desired=aim+d*Vector3(-2.98,1.14,1.46)*m
	if train==18:desired=aim+Vector3(-2.539,1.05,-1.625)
	if train==17:r=d*Basis(Vector3.RIGHT,-.369)
	if train==2:r=d*Basis(Vector3.RIGHT,-.64)
	if train==7:r=d*Basis(Vector3.RIGHT,-.72)
	desired.y=maxf(.27,desired.y)
	var dist=aim.distance_to(desired)
	var limit=dist
	if third and state=="town":
		for pair in obs:
			if (not engaged.is_empty() and pair[0]==engaged.root) or not pair[0].visible or (train>=0 and train<7 and pair[0]==things[train]):continue
			var bounds=pair[1].grow(.17+.078*m)
			if bounds.has_point(aim) and pair[0]==levels[0]:continue
			var p=bounds.intersects_segment(aim,desired)
			if p!=null:
				limit=minf(limit,maxf(.03,aim.distance_to(p)-.12*m))
	cam_blocked=limit<dist-.01
	if cam_distance<.01:cam_distance=limit
	cam_distance=minf(limit,cam_distance+dt*m*9)
	fp=not third or cam_distance<m*(1.18+bulk*.5)
	if train in [7,22] or freight==3 or (freight>=0 and waybill.rent):fp=false
	hero.visible=not fp
	viewmodel.visible=fp
	hero.position=pos+Vector3.UP*(.078 if train in [1,10] else 0.)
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
	if not fp and train in [3,4,5]:
		var extent=[4.35,6.85,12.6][train-3]
		var high=m*(2.24 if train!=4 else 1.91)+[1.55,1.86,12.6][train-3]
		var reach_cam=maxf(high*1.215,extent*.98)+(.37*extent if train==5 else 0.)
		cam.position=pos+d*Vector3(-reach_cam*.481,1.12*m,-reach_cam*.9)
		cam.look_at(pos+Vector3.UP*(high*.504))
	if train==7:
		hero.rotation.y=yaw+PI+.56
		cam.position=pos+d*Vector3(0,1.68,3.02)*size
		cam.look_at(pos+Vector3.UP*.889*size)
	if freight>=0 and waybill.rent:
		# Keep the loading bay and the truck in view, even when parked against a wall.
		var eye=pos+d*Vector3(0,4.23,6.6)
		if absf(pos.x)<14.5 and pos.z< -14. and pos.z> -55.:
			var mix=smoothstep(4.,10.,absf(pos.x))
			eye=eye.lerp(pos+Vector3(-signf(pos.x)*5.16,3.68,-3.67),mix)
			eye.x=clampf(eye.x,-10.24,10.24)
			eye.z=minf(-15.8,eye.z)
			eye.y=maxf(eye.y,3.51)
		cam.position=eye
		cam.look_at(pos+d*Vector3(0,.81,-.42))
	if freight>=0 and not waybill.rent and not fp:
		var height=1.17 if freight==1 and waybill.loaded>=3 else .0
		var delta=pos.direction_to(Vector3(0,0,-32.))
		if delta.length()<.5:delta=Vector3.BACK
		var back=d*Vector3(3.75,.0,-2.045)
		if pos.x*back.x>0:back=d*Vector3(-3.75,0,-2.045)
		if absf(pos.x)>8. and pos.x*back.x>0:back=delta*4.2
		cam.position=pos+back+Vector3.UP*(1.73+height*.46)
		if freight==3:cam.position=pos+back*1.39+Vector3.UP*1.52
		cam.look_at(pos+d*Vector3(0,1.109+height*.66+(.72 if freight==3 else .0),-.38))
	# Follow the character down onto the pad. Only blend first person, where the travel is short.
	if train==18 and fp:
		if not bench_hold_view:
			bench_enter_view=bench_exit_view
			bench_cam_blend=0.
			bench_hold_view=true
		bench_cam_blend=minf(1.,bench_cam_blend+dt*3.67)
		if bench_cam_blend<1.:
			cam.transform=bench_enter_view.interpolate_with(cam.transform,smoothstep(0.,1.,bench_cam_blend))
		bench_exit_t=0.
	elif bench_hold_view and fp and train<0:
		bench_exit_t=minf(1.,bench_exit_t+dt*4.5)
		cam.transform=bench_exit_view.interpolate_with(cam.transform,smoothstep(0.,1.,bench_exit_t))
		if bench_exit_t>=1.:bench_hold_view=false
	else:bench_hold_view=false
	if bench_exit_t<=0. or not bench_hold_view:bench_exit_view=cam.transform
	cam.fov=lerpf(cam.fov,(92. if fp and desk>=0 and freight<0 else (82. if fp and train in [1,10,11,12,13] else 69.))+impact*5.+(4. if walking else 0.),minf(dt*12,1.))
	cam.position+=Vector3(randf_range(-1,1),randf_range(-1,1),0)*shake*m
	cam.rotation.z+=.027*impact*(1 if combo%2==0 else -1)
