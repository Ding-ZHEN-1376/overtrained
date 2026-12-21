extends Control
# The map is drawn in world X,Z. A* steps, buildings and player share one transform.
# Keep the street plan cached in its own canvas while the live overlay animates.
const ICONS=preload("res://icons.gd")
const PAPER=Rect2(40,106,797,572)
const INK="06152d"
const CREAM="fff9ed"
const SEA="58f0de"
const YELLOW="fff01b"
const ORANGE="ff9950"
const SWATCHES={
	"hospital":"ed7380","school":"ffa64d","store":"ffb266","hotel":"59c6c9",
	"gym":"ffdf43","hall":"cfbaff","mall":"ff8754","tower":"789cdf",
	"office":"81a5ce","home":"7fa9ce","court":"3fa883","lawn":"256656",
	"track":"cd715e","field":"369771","park":"276d63","plaza":"8194af"}
const GROUND=["lawn","park","court","field","track","plaza"]
const TYPES=["food","lab","motor","pizza","hospital","school","mall","hall","tree","home","pair","water"]
const COLORS=["ffc059","62e9e1","73c6ff","ff8f5e","ff7681","ffe168","ff9b5a","dfbbff","82e4a9","96c3ff",YELLOW,"5de9ff"]
const ALL=Rect2(696,516,87,42)
const ZOOM_IN=Rect2(740,16,41,41)
const ZOOM_OUT=Rect2(740,61,41,41)
const LOCATE=Rect2(740,106,41,41)
const CONTROLS=[ALL,ZOOM_IN,ZOOM_OUT,LOCATE]
var g
var paper=Control.new()
var marks=ICONS.new()
var data={}
var sites=[]
var cars=[]
var stalls=[]
var lots=[]
var shores=[]
var counts=[]
var found=[]
var nav=[]
var scale0=1.
var factor=1.
var extent=Rect2()
var focus=Vector2.ZERO
var cursor=Vector2(-100,-100)
var start=Vector2.ZERO
var held=false
var moved=false
var start_focus=Vector2.ZERO
var selected=-1
var preview=-1
var preview_point=null
var delivery=-1
var main_goal=-1
var player=Vector2.ZERO
var hover_title=""
var loading=false
func _ready():
	position=PAPER.position
	size=PAPER.size
	clip_contents=true
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	for layer in [paper,marks]:
		layer.size=size
		layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
		add_child(layer)
	paper.draw.connect(draw_land)
	marks.draw.connect(draw_marks)
func flat(v):return Vector2(v.x,v.z)
func point(a):return Vector2(a[0],a[1])
func project(v):return size*.5+(v-focus)*scale0*factor
func unproject(pixel):return focus+(pixel-size*.5)/(scale0*factor)
func site(id,title,at,icon,tint):
	sites.append({"id":id,"title":title,"short":title,"at":at,"icon":icon,"tint":tint,"center":Vector2.ZERO,"label":Rect2()})
func start_map(game):
	g=game
	data=g.district
	var r=data.extent
	extent=Rect2(r[0],r[1],r[2]-r[0],r[3]-r[1])
	scale0=minf((size.x-56.)/extent.size.x,(size.y-44.)/extent.size.y)
	player=flat(g.pos)
	sites.clear()
	for i in 4:site(i+100,g.SERVICES[i],flat(g.STOPS[i]),TYPES[i],COLORS[i])
	for item in data.poi:
		var id=int(item.id)
		if id<104:continue
		var index=id-100
		site(id,str(item.name),flat(item),TYPES[index] if index<TYPES.size() else "pin",COLORS[index] if index<COLORS.size() else SEA)
	index_areas()
	delivery=-1
	main_goal=-1
	loading=false
	if g.freight<0:
		if g.stage<3 and not g.auto_walk:
			main_goal=g.entry_goal()
			if main_goal<0:main_goal=110
		elif g.stage>=3 and g.destination<0:
			site(199,g.NAMES[g.stage],flat(g.target),"star",YELLOW)
	if g.freight>=0:
		loading=g.waybill.get("phase","") in ["park","lift"]
		var endpoint=flat(g.courier.goal)
		for loc in sites:
			if loc.title==g.courier.title or loc.at.distance_to(endpoint)<7.:
				delivery=loc.id
				loc.at=endpoint
				break
		if delivery<0:
			delivery=180
			site(delivery,g.courier.title,endpoint,"box",ORANGE)
		if loading:
			var cab=g.waybill.get("failed",false)
			site(181,"驾驶室" if cab else "车尾取货",flat(g.courier.cab if cab else g.courier.tail),"truck",YELLOW)
	nav.clear()
	if g.auto_walk:
		nav.append(player)
		var driving=g.freight>=0 and g.waybill.get("phase","")=="drive"
		var route=g.courier.driver.follow if driving else g.route
		for step in route:nav.append(flat(step))
		if nav.size()>1:nav.append(flat(g.target))
	counts=[0,0,0,0,0,0,0,0]
	found=counts.duplicate()
	cars.clear()
	stalls.clear()
	for row in g.lifts:
		counts[row.kind]+=1
		if g.book.lifted.has(row.key):found[row.kind]+=1
		if row.kind==3:
			cars.append([flat(row.bounds.get_center()),flat(row.bounds.size)])
		elif row.kind==1 and str(row.item.name).begins_with("Kiosk"):
			stalls.append([flat(row.bounds.get_center()),flat(row.bounds.size),int(str(row.item.name).trim_prefix("Kiosk"))])
	selected=-1
	held=false
	moved=false
	preview=-1
	hover_title=""
	preview_point=null
	cursor=Vector2(-100,-100)
	reset_map()
	show()
func index_areas():
	# Clicking a roof or a lake works as well as its pin. Approaches still use
	# the designated street-side entrance so a water click never walks offshore.
	lots.clear()
	shores.clear()
	for b in data.blocks:
		var center=Vector2(b.x,b.z)
		var dims=Vector2(b.w,b.d)
		var id=-1
		if b.kind=="store":
			# Only the four active shops have entrances next to their roof.
			# Other retail blocks can be lifted but are not service counters.
			var gap=5.
			for i in 4:
				var distance=sites[i].at.distance_to(sites[i].at.clamp(center-dims*.5,center+dims*.5))
				if gap>distance:
					gap=distance
					id=sites[i].id
		elif b.kind in ["track","field"]:
			id=105
		else:
			for poi in data.poi:
				if poi.kind!=b.kind:continue
				if b.kind=="home" and point(poi.look).distance_to(center)>15.:continue
				id=int(poi.id)
				break
		if id>=0:lots.append([Rect2(center-dims*.5,dims),id])
		if b.kind=="gym":lots.append([Rect2(-13.5,-18.13,27,6.13),id])
	for poly in data.water:
		var rim=PackedVector2Array()
		for p in poly:rim.append(point(p))
		for poi in data.poi:
			if poi.kind in ["river","park"] and Geometry2D.is_point_in_polygon(point(poi.look),rim):
				shores.append([rim,int(poi.id)])
				break
func reset_map():
	factor=1.
	focus=extent.get_center()
	refresh()
func zoom_at(p,times):
	var at=unproject(p)
	factor=clampf(factor*times,1.,5.)
	focus=at-(p-size*.5)/(scale0*factor)
	refresh()
func refresh():
	# Restrict panning to the map, including a narrow rim at the outermost streets.
	var limit=extent.size*.5*(1.-1./factor)
	focus=focus.clamp(extent.get_center()-limit,extent.get_center()+limit)
	layout_labels()
	update_hover()
	paper.queue_redraw()
	marks.queue_redraw()
func button_here(p):
	for i in CONTROLS.size():
		if CONTROLS[i].has_point(p):return i
	return -1
func pin_at(p):
	if not Rect2(Vector2.ZERO,size).has_point(p) or button_here(p)>=0:return -1
	if Rect2(6,4,60,76).has_point(p) or Rect2(6,518,110,48).has_point(p):return -1
	var best=22.
	var answer=-1
	for loc in sites:
		var distance=p.distance_to(loc.center)
		if distance<best:
			best=distance
			answer=loc.id
		if loc.label.has_point(p):return loc.id
	if answer>=0:return answer
	var world=unproject(p)
	for area in lots:
		if area[0].has_point(world):return area[1]
	for shore in shores:
		if Geometry2D.is_point_in_polygon(world,shore[0]):return shore[1]
	return -1
func anchor(id):
	for loc in sites:
		if id==loc.id:return position+loc.center
	return Vector2(-1,-1)
func update_hover():
	hover_title=""
	var id=pin_at(cursor)
	if g.freight>=0 and not is_delivery(id):return
	for loc in sites:
		if id==loc.id:
			hover_title=loc.title+"   "+str(roundi(player.distance_to(loc.at)))+" m"
			return
func input_event(e):
	var p=e.position-position
	cursor=p
	update_hover()
	if e is InputEventMouseMotion:
		if held and (moved or p.distance_to(start)>5.):
			moved=true
			focus=start_focus-(p-start)/(scale0*factor)
			refresh()
		return -1
	if e.button_index!=MOUSE_BUTTON_LEFT:
		if e.pressed and not held and Rect2(Vector2.ZERO,size).has_point(p):
			zoom_at(p,1.38 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1./1.38)
		return -1
	if e.pressed:
		if not Rect2(Vector2.ZERO,size).has_point(p):return -1
		match button_here(p):
			0:reset_map()
			1:zoom_at(size*.5,1.38)
			2:zoom_at(size*.5,1./1.38)
			3:
				factor=maxf(2.25,factor)
				focus=player
				refresh()
			_:
				held=true
				moved=false
				start=p
				start_focus=focus
				selected=pin_at(p)
		return -1
	if not held:return -1
	held=false
	return selected if not moved and selected==pin_at(p) else -1
func update_preview(i):
	if i==preview:return
	preview=i
	preview_point=null
	if i>=0 and g.freight<0:
		var nearest=g.find_nearest(i)
		if not nearest.is_empty():preview_point=flat(nearest.bounds.get_center())
func layout_labels():
	var occupied=[ZOOM_IN.grow(5),ZOOM_OUT.grow(5),LOCATE.grow(5),ALL.grow(5),Rect2(6,4,60,76),Rect2(6,518,110,48)]
	var here=project(player)
	occupied.append(Rect2(here-Vector2.ONE*15.,Vector2.ONE*30.))
	var bounds=Rect2(Vector2.ZERO,size).grow(-3.)
	var waypoints=[]
	for step in nav:
		var pt=project(step)
		if bounds.has_point(pt) and (waypoints.is_empty() or waypoints[-1].distance_to(pt)>6.):
			waypoints.append(pt)
	for loc in sites:
		loc.label=Rect2()
		var base=project(loc.at)
		var side=signf(loc.at.x)
		var preferred=Vector2(side*18.,0) if loc.id<104 else Vector2.ZERO
		if loc.id==110:preferred=Vector2(37.,28.)
		if loc.id==108 and factor>1.6:preferred=Vector2(-38.-3.*scale0*factor,0)
		loc.center=base+preferred
		if not bounds.grow(20.).has_point(base):continue
		var offsets=[preferred,Vector2.ZERO]
		if loc.id<104:offsets=[preferred,Vector2(side*30.,0),Vector2(side*42.,0),Vector2.ZERO]
		for length in [26.,40.,51.,62.,76.]:
			for j in 8:offsets.append(Vector2(length,0).rotated(j*TAU/8.))
		var choice=null
		for ofs in offsets:
			var rect=Rect2(base+ofs-Vector2.ONE*19.,Vector2.ONE*38.)
			if not bounds.encloses(rect) or occupied.any(func(b):return b.intersects(rect)):continue
			if choice==null:choice=rect
			if not is_destination(loc.id) and waypoints.any(func(q):return rect.grow(4).has_point(q)):continue
			choice=rect
			break
		if choice!=null:
			loc.center=choice.get_center()
			occupied.append(choice)
	for loc in sites:
		if not bounds.has_point(loc.center):continue
		loc.short=["食堂","药店","车行","披萨"][loc.id-100] if loc.id<104 and factor<1.38 else loc.title
		var half=g.font.get_string_size(loc.short,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x*.5+7
		var side=-1. if loc.at.x<0 else 1.
		var side_shift=Vector2((half+22)*side,0)
		var offsets=[side_shift,Vector2(0,33),Vector2(0,-33),-side_shift]
		if loc.id>=104 and loc.id!=110:offsets=[Vector2(0,33),side_shift,Vector2(0,-33),-side_shift]
		for dx in [side,-side]:
			for dy in [1.,-1.]:offsets.append(Vector2((half+16)*dx,dy*27.))
		for shift in offsets:
			var box=Rect2(loc.center+shift-Vector2(half,12),Vector2(half*2,24))
			if not bounds.encloses(box) or occupied.any(func(b):return b.intersects(box)):continue
			if waypoints.any(func(q):return box.grow(4.).has_point(q)):continue
			loc.label=box
			occupied.append(box.grow(2))
			break

func path_points(coords):
	var pts=PackedVector2Array()
	for v in coords:pts.append(project(point(v)))
	return pts
func draw_land():
	var scale_px=scale0*factor
	var screen=Rect2(Vector2.ZERO,size)
	var visible_area=screen.grow(24.)
	paper.draw_rect(screen,Color("102c45"))
	var town=Rect2(project(extent.position),extent.size*scale_px)
	paper.draw_rect(town,Color("28515c"))
	paper.draw_rect(town,Color("6298a5"),false,1.)
	# A faint 20 m survey grid stays fixed to the world as the player pans.
	for i in range(-14,15):
		var q=project(Vector2(i,i)*20.)
		if q.x>=0 and q.x<=size.x:paper.draw_line(Vector2(q.x,0),Vector2(q.x,size.y),Color("a2dfeb16"))
		if q.y>=0 and q.y<=size.y:paper.draw_line(Vector2(0,q.y),Vector2(size.x,q.y),Color("a2dfeb16"))
	for b in data.blocks:
		if b.kind in GROUND and b.kind!="park":draw_block(b,scale_px,visible_area)
	for lake in data.water:
		var rim=path_points(lake)
		if rim.size()<3:continue
		paper.draw_colored_polygon(rim,Color("096caa"))
		var bounds=Rect2(rim[0],Vector2.ZERO)
		for p in rim:bounds=bounds.expand(p)
		bounds=bounds.intersection(screen)
		var step=0
		for y in range(int(bounds.position.y+10),int(bounds.end.y),14):
			for x in range(int(bounds.position.x+14+(step%2)*13),int(bounds.end.x),33):
				if not Geometry2D.is_point_in_polygon(Vector2(x,y),rim):continue
				paper.draw_polyline(PackedVector2Array([Vector2(x-5,y),Vector2(x-2,y-1),Vector2(x+2,y+1),Vector2(x+5,y)]),Color("59c8e97f"),1.45,true)
			step+=1
		rim.append(rim[0])
		paper.draw_polyline(rim,Color("10355295"),scale_px*2.4,true)
		paper.draw_polyline(rim,Color("50c7d8"),1.3,true)
		# The waterside path, centre island and actual landing deck in Wangjiang
		# are separate meshes over the lake. Draw them above the water here too.
		for b in data.blocks:
			if b.kind!="park":continue
			var island=project(Vector2(b.x,b.z))
			if not Geometry2D.is_point_in_polygon(island,rim):continue
			var trail=PackedVector2Array()
			for q in rim:trail.append(q+island.direction_to(q)*scale_px)
			paper.draw_polyline(trail,Color("a4bca4"),2.8*scale_px,true)
			paper.draw_polyline(trail,Color("ddcf9c"),1.92*scale_px,true)
			draw_island(island,b.w*.5*scale_px,scale_px)
	var roads=[]
	for road in data.roads:
		if road.points.size()<2:continue
		var path=path_points(road.points)
		roads.append([path,road.width*scale_px,road.kind])
	# Draw every pavement before the tarmac to keep road junctions connected.
	for r in roads:
		paper.draw_polyline(r[0],Color("718d9c" if r[2]!="path" else "407672"),r[1]+scale_px*2.8,true)
	for r in roads:
		paper.draw_polyline(r[0],Color("203245" if r[2]=="main" else "243951" if r[2]=="street" else "89b89b"),r[1],true)
	for r in roads:
		if r[2]=="path":continue
		var main=r[2]=="main"
		for i in range(1,r[0].size()):
			var from=r[0][i-1]
			var to=r[0][i]
			if main:
				var side=(to-from).normalized().orthogonal()*.44*scale_px
				for dir in [-1.,1.]:
					paper.draw_line(from+side*dir,to+side*dir,Color("ebba5e"),maxf(1.,.29*scale_px),true)
			else:
				paper.draw_dashed_line(from,to,Color("b6c7d8a0"),maxf(1.,.26*scale_px),2.8*scale_px)
	for b in data.blocks:
		if b.kind not in GROUND:draw_block(b,scale_px,visible_area)
	for car in cars:
		var p=project(car[0])
		if not visible_area.has_point(p):continue
		var dims=car[1].clamp(Vector2(1.8,1.8),Vector2(5.1,5.1))*scale_px
		var body=Rect2(p-dims*.5,dims)
		paper.draw_rect(body.grow(.8),Color("122942"))
		paper.draw_rect(body,Color("b6c7d6" if int(car[0].y*3)%2 else "d7925e"))
		paper.draw_rect(body.grow(-minf(dims.x,dims.y)*.24),Color("334957"))
	for stall in stalls:
		var p=project(stall[0])
		if not visible_area.has_point(p):continue
		var dims=stall[1]*scale_px
		var awning=Rect2(p-dims*.5,dims)
		paper.draw_rect(awning.grow(.8),Color(INK))
		paper.draw_rect(awning,Color(["ff8e42","41c7bb","ffcc48","2785bf","ec7342"][stall[2]%5]))
		for n in [1.,3.,5.]:
			paper.draw_rect(Rect2(awning.position+Vector2(n*dims.x/7.,0),Vector2(dims.x/7.,dims.y)),Color(CREAM))
	for tree in data.trees:
		var p=project(point(tree))
		if not visible_area.has_point(p):continue
		var radius=maxf(1.3,tree[2]*scale_px)
		paper.draw_circle(p+Vector2(.28,.45)*radius,radius*1.05,Color("102f3ebf"),true,-1,true)
		paper.draw_circle(p,radius,Color("3daa87" if int(tree[0]*4)%3 else "6fb768"),true,-1,true)
		if radius>3.2:paper.draw_circle(p-Vector2(.26,.29)*radius,radius*.49,Color("b7f59672"),true,-1,true)
func draw_island(center,radius,k):
	paper.draw_circle(center,radius*1.12,Color("e7cb81"),true,-1,true)
	paper.draw_circle(center,radius*1.02,Color("69af64"),true,-1,true)
	for j in 16:
		var flower=center+Vector2.RIGHT.rotated(j*TAU/16.)*radius*.93
		paper.draw_circle(flower,.78*k,Color("328968"),true,-1,true)
		paper.draw_circle(flower,.46*k,Color(["ffdf90","ff9f9b","ff87bb"][j%3]),true,-1,true)
	for j in 5:
		var crown=center+Vector2.RIGHT.rotated(j*TAU/5.)*radius*.54
		paper.draw_circle(crown,2.4*k,Color("307f62"),true,-1,true)
		paper.draw_circle(crown-Vector2(.5,.4)*k,1.72*k,Color("8ed17d"),true,-1,true)
	for poi in data.poi:
		if poi.kind!="park":continue
		var deck=Rect2(project(flat(poi)-Vector2(2.735,6.14)),Vector2(5.47,11.76)*k)
		paper.draw_rect(deck.grow(1.2),Color(INK))
		paper.draw_rect(deck,Color("be8055"))
		for n in 12:
			paper.draw_rect(Rect2(deck.position+Vector2(0,n*.98*k),Vector2(deck.size.x,.49*k)),Color("e3ad72"))
func draw_block(b,k,visible_area):
	var box=Rect2(project(Vector2(b.x-b.w*.5,b.z-b.d*.5)),Vector2(b.w,b.d)*k)
	if not visible_area.intersects(box):return
	var c=Color(SWATCHES.get(b.kind,"849eba"))
	if b.kind=="track":
		draw_track(box,k,c)
		return
	if b.kind in GROUND:
		paper.draw_rect(box,c)
		paper.draw_rect(box,c.lightened(.23),false,1.)
		if b.kind in ["field","court"]:
			var inner=box.grow(-2.)
			paper.draw_rect(inner,Color("b0ebd890"),false,1.)
			var center=inner.get_center()
			var half=inner.size*Vector2(0,.5) if inner.size.x>inner.size.y else inner.size*Vector2(.5,0)
			paper.draw_line(center-half,center+half,Color("b0ebd890"))
			paper.draw_arc(center,minf(inner.size.x,inner.size.y)*.145,0,TAU,24,Color("b0ebd890"),1.,true)
		return
	var depth=clampf(k*.95,2.,6.)
	if b.kind=="gym":
		# Match the 27 m tiled apron and two banks of white stripes in Wangjiang.
		var walk=Rect2(project(Vector2(-13.5,-18.13)),Vector2(27,6.13)*k)
		paper.draw_rect(walk,Color("99b8bb"))
		for side in [-1.,1.]:
			for m in 4:
				var stripe=Vector2(side*(4.4+.83*m)-.265,-16.78)
				paper.draw_rect(Rect2(project(stripe),Vector2(.53,2.76)*k),Color(CREAM))
		paper.draw_rect(Rect2(project(Vector2(-6.,-13.94)),Vector2(12.,1.94)*k),Color(INK))
		paper.draw_rect(Rect2(project(Vector2(-2.38,-13.78)),Vector2(4.76,1.78)*k),Color(SEA))
	var shadow=box
	shadow.position+=Vector2(depth*.8,depth*1.3)
	paper.draw_rect(shadow.grow(1.),Color("091e3dad"))
	paper.draw_rect(box.grow(1.),Color("172e43"))
	paper.draw_rect(box,c.darkened(.32))
	var face=box
	face.size-=Vector2(minf(depth*.56,box.size.x*.12),minf(depth,box.size.y*.14))
	paper.draw_rect(face,c)
	if face.size.x<8. or face.size.y<8.:return
	paper.draw_rect(face,c.lightened(.43),false,1.)
	var vents=face.grow(-minf(minf(face.size.x,face.size.y)*.17,2.4*k))
	if b.kind=="home" and int(b.x*3)%3:
		var axis=Vector2(.5,0) if face.size.x>face.size.y else Vector2(0,.5)
		var center=face.get_center()
		paper.draw_line(center-axis*face.size,center+axis*face.size,c.darkened(.15),maxf(1.,k*.45))
		return
	var unit=minf(2.2*k,minf(vents.size.x,vents.size.y)*.43)
	paper.draw_rect(Rect2(vents.position,Vector2.ONE*unit),c.darkened(.26))
	paper.draw_rect(Rect2(vents.end-Vector2.ONE*unit,Vector2.ONE*unit),c.lightened(.26))
func draw_track(box,k,c):
	# Concentric lanes follow the shape of the school athletics track.
	var center=box.get_center()
	var axis=Vector2.DOWN if box.size.y>box.size.x else Vector2.RIGHT
	var shift=axis*absf(box.size.y-box.size.x)*.5
	var radius=minf(box.size.x,box.size.y)*.5-3.*k
	var loop=PackedVector2Array()
	for dir in [1.,-1.]:
		for i in 27:
			loop.append(center+shift*dir+axis.rotated((i/26.-.5)*PI)*radius*dir)
	loop.append(loop[0])
	paper.draw_polyline(loop,c,5.5*k,true)
	for n in [-2.4,-.8,.8,2.4]:
		var lane=PackedVector2Array()
		for i in loop.size():
			var p=loop[i]
			var origin=center+(shift if i<27 or i==loop.size()-1 else -shift)
			lane.append(p+origin.direction_to(p)*n*k)
		paper.draw_polyline(lane,Color("fce1c4b0"),maxf(1.,k*.2),true)
	var pitch=Rect2(center-box.size*.26,box.size*.52)
	paper.draw_rect(pitch,Color("b1f2caaf"),false,1.2)
	var d=axis.orthogonal()*minf(pitch.size.x,pitch.size.y)*.5
	paper.draw_line(center-d,center+d,Color("b1f2caaf"),1.2)

func type_at(pos,word,font_size,col,stroke=0):
	var width=g.font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
	var p=(pos+Vector2(-width*.5,font_size*.35)).round()
	if stroke>0:marks.draw_string_outline(g.font,p,word,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,stroke,Color(INK))
	marks.draw_string(g.font,p,word,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color(col))
func dot(p,r,col):
	marks.draw_circle(p,r,Color(col),true,-1,true)
func plate(r,c):
	marks.draw_rect(r,Color(c))
func tag(r,word,hot):
	plate(r,INK if not hot else YELLOW)
	type_at(r.get_center(),word,15,CREAM if not hot else INK)
func ring(p,r,c,k=2.):
	marks.draw_arc(p,r,0,TAU,40,Color(c),k,true)
func is_delivery(id):
	return g.freight>=0 and (id==delivery or id==181)
func is_destination(id):
	if g.freight>=0:return is_delivery(id)
	if id==199:return g.auto_walk and g.destination<0
	return g.auto_walk and id==g.destination
func draw_marks():
	var now=Time.get_ticks_msec()*.001
	var cursor_id=-1 if held and moved else pin_at(cursor)
	var here=project(player)
	var area=Rect2(Vector2.ZERO,size)
	if nav.size()>1:
		var pts=PackedVector2Array()
		for v in nav:
			var p=project(v)
			if pts.is_empty() or p.distance_to(pts[pts.size()-1])>.7:pts.append(p)
		if pts.size()>1:
			marks.draw_polyline(pts,Color(INK),8.,true)
			marks.draw_polyline(pts,Color(YELLOW),4.5,true)
			var tick=fmod(now*28.,26.)
			for i in range(1,pts.size()):
				var length=pts[i].distance_to(pts[i-1])
				while tick<length:
					dot(pts[i-1].lerp(pts[i],tick/length),1.8,INK)
					tick+=26.
				tick-=length
			if g.destination<100 or g.destination>=200:
				var finish=pts[pts.size()-1]
				dot(finish,7,INK)
				dot(finish,4,YELLOW)
	for loc in sites:
		var pt=loc.center
		if not area.grow(25).has_point(pt):continue
		var endpoint=project(loc.at)
		var selected_site=cursor_id==loc.id
		var delivery_site=is_delivery(loc.id)
		var hot=(selected_site and g.freight<0) or is_destination(loc.id)
		var bg=YELLOW if hot else loc.tint
		if g.freight>=0 and not delivery_site:bg="6893a9"
		if endpoint.distance_to(pt)>12.:
			marks.draw_line(endpoint,pt,Color(INK),5.,true)
			marks.draw_line(endpoint,pt,Color(bg),2.,true)
			dot(endpoint,3.,INK)
			dot(endpoint,1.9,bg)
		if hot:
			ring(pt,22.+fmod(now*13.,6.),YELLOW,1.45)
			dot(pt,21.,CREAM)
		dot(pt+Vector2(1,2),19.,INK)
		dot(pt,19.,INK)
		dot(pt,16.,bg)
		marks.symbol(loc.icon,pt.x,pt.y,22,INK,CREAM if loc.icon in ["mall","lab","motor","pizza"] else INK)
		if delivery_site:
			var corner=pt+Vector2(13,-12)
			dot(corner,10.,INK)
			marks.symbol("box" if loc.id!=181 else "truck",corner.x,corner.y,14,CREAM,ORANGE)
		elif loc.id==main_goal:
			var corner=pt+Vector2(-14,-12)
			dot(corner,10.,INK)
			marks.symbol("star",corner.x,corner.y,14,YELLOW)
		if loc.label.has_area():tag(loc.label,loc.short,hot)
	if area.has_point(here):
		var forward=Vector2.UP.rotated(-g.yaw)
		var right=forward.orthogonal()
		var ray=PackedVector2Array([here])
		for j in 17:ray.append(here+forward.rotated((j-8)*.070)*42.)
		marks.draw_colored_polygon(ray,Color("f7ff8873"))
		dot(here,14,INK)
		dot(here,11.8,CREAM)
		var arrow=PackedVector2Array([here+forward*16.,here-forward*9.+right*9.,here-forward*5.,here-forward*9.-right*9.])
		marks.draw_colored_polygon(arrow,Color("fb472e"))
		arrow.append(arrow[0])
		marks.draw_polyline(arrow,Color(INK),1.6,true)
	if preview_point!=null:
		var target=project(preview_point)
		var p=target.clamp(Vector2.ONE*21.,size-Vector2.ONE*21.)
		ring(p,15.+fmod(now*12.,10.),YELLOW,2.)
		dot(p,13.,INK)
		marks.symbol("focus",p.x,p.y,20,YELLOW,YELLOW)
	draw_controls()

func draw_controls():
	# Fixed north is -Z. The metre bar measures map scale and changes with zoom.
	var compass=Vector2(35,46)
	dot(compass,23.,INK)
	ring(compass,21.5,SEA,1.4)
	type_at(compass-Vector2(0,12),"N",13,CREAM)
	marks.symbol("path",compass.x,compass.y+6,19,YELLOW)
	var span=25 if factor<1.8 else 10 if factor<3.6 else 5
	var bar=span*factor*scale0
	var y=size.y-24
	plate(Rect2(14,y-17,bar+29,31),"08172de3")
	plate(Rect2(27,y+4,bar,2),CREAM)
	for i in [0.,.5,1.]:plate(Rect2(27+i*bar,y,2,5),CREAM)
	type_at(Vector2(27+bar*.5,y-8),str(span)+" m",12,CREAM)
	for i in CONTROLS.size():
		var r=CONTROLS[i]
		var center=r.get_center()
		var hot=r.has_point(cursor)
		var fg=INK if hot else CREAM
		plate(r.grow(1),INK)
		plate(r,SEA if hot else "102949")
		if i==0:type_at(center,"全图",16,fg)
		elif i==3:marks.symbol("focus",center.x,center.y,23,fg,INK if hot else SEA)
		else:
			plate(Rect2(center.x-8,center.y-1,16,2.5),fg)
			if i==1:plate(Rect2(center.x-1,center.y-8,2.5,16),fg)
