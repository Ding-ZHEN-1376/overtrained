extends Control
var g
const L="ceff46"
const O="ff6533"
const W="fff9ed"
const B="a5bbd1"
const A="5af0de"
const D="0a1629ef"
const M="1c3450"
const Y="ffda67"
func _ready():
	size=Vector2(1280,720)
	mouse_filter=MOUSE_FILTER_IGNORE
func rect(x,y,w,h,c):draw_rect(Rect2(x,y,w,h),Color(c))
func poly(pts,c):draw_colored_polygon(PackedVector2Array(pts),Color(c))
func panel(x,y,w,h,c=D,k=12):
	poly([Vector2(x+k,y),Vector2(x+w,y),Vector2(x+w-k,y+h),Vector2(x,y+h)],c)
func txt(x,y,s,f=20,c=W,center=false):
	var w=g.font.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,f).x if center else 0.
	draw_string(g.font,Vector2(round(x-w*.5),y),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,f,Color(c))
func bolt(x,y,k,c):
	var p=[]
	for a in [Vector2(-.11,-.64),Vector2(.62,-.64),Vector2(.13,-.08),Vector2(.54,-.08),Vector2(-.47,.71),Vector2(-.15,.11),Vector2(-.53,.11)]:
		p.append(Vector2(x,y)+a*k)
	poly(p,c)
func diamond(x,y,s,c):
	poly([Vector2(x-s,y),Vector2(x,y-s),Vector2(x+s,y),Vector2(x,y+s)],c)
func badge(x,y,s):
	panel(x-21,y-17,42,34,L,5)
	txt(x,y+7,s,18,D,true)
func button_at(p):
	for i in 8:
		if Rect2(353+i%2*296,246+floori(i/2.)*67,279,52).has_point(p):return i
	return -1
func reward_at(p):
	if p.y>475 and p.y<630:return 3 if g.power_rank+g.speed_rank==6 else 2
	for i in 2:
		if Rect2(286+i*366,261,342,214).has_point(p):return i
	return -1
func draw_pause():
	rect(0,0,1280,720,"030b1ac9")
	panel(277,74,726,571,D,33)
	panel(310,74,693,4,L,0)
	txt(640,147,"肌肉战争   /   破星 II",36,W,true)
	txt(640,192,"第 %02d 轮   ·   %d 次训练   ·   %s"%[g.lap+1,g.total,"保存失败" if g.save_fail else "已自动存档"],17,A,true)
	var items=["继续","切换视角","正面展示","自动引路","切换街区" if g.stage in [3,4] else "街区路线 · 车和树","声音   "+("关" if g.mute else "开"),"确认重新开始" if g.confirm>0 else ("登月强化" if g.passed else "重新开始"),"全屏 / 窗口"]
	for i in 8:
		var x=353+i%2*296
		var y=246+floori(i/2.)*67
		var hover=button_at(get_local_mouse_position())==i
		panel(x,y,279,52,L if hover else M)
		txt(x+140,y+34,items[i],18,D if hover else W,true)
	txt(640,558,"本轮次数     手臂 %d    腿部 %d    背部 %d    胸肌 %d"%g.training_load,18,W,true)
	txt(640,603,"中键打开菜单    ·    WASD 移动    ·    空格跳跃",16,B,true)

func draw_stats():
	var n=g.stage
	panel(22,24,322,93)
	panel(21,24,10,93,L,5)
	bolt(67,65,38,L)
	txt(103,56,"力量",16,B)
	txt(100,96,"%03d"%g.power,37,W)
	rect(200,44,2,53,M)
	for j in 6:rect(221,50+j*8,11 if j%2==0 else 6,2,A)
	rect(219,50,2,43,A)
	txt(244,56,"巅峰" if g.state!="town" else ("身高" if g.stage<3 or g.pos.z< -12 or g.pos.z>12 or absf(g.pos.x)>13 else "馆内"),16,B)
	var height=g.size*1.86 if not g.passed else 42.
	txt(241,92,("%.2f" if height<10 else "%.1f")%height,26,A)
	txt(308,91,"m",16,A)
	panel(23,126,302,28,D,6)
	for i in 7:panel(35+i*40,136,36,8,L if i<n else (O if i==n else M),3)
	panel(927,24,329,93)
	panel(1233,24,23,93,O)
	var label=["海湾健身房","海湾健身房","海湾健身房","滨海大道","常青路口","落日旅馆","云顶中心","震中","近地轨道","近地轨道","月海基地"]
	var a=n if g.state=="town" else (10 if g.passed else (9 if g.cracked>=6 else 8))
	txt(964,54,"海湾力量   /   任意器械" if a<3 else "%02d  /  %s"%[a+1,label[a]],16,L)
	txt(962,88,"自由训练" if a<3 else (g.NAMES[a] if a<10 else "登月成功"),24,W)
	if n<7:
		txt(1114,86,"%d / %d"%[g.power,56 if n<3 else g.LIMIT[n+1]],17,B)
		var ratio=g.power/56. if n<3 else (g.power-g.LIMIT[n])/float(g.LIMIT[n+1]-g.LIMIT[n])
		panel(960,99,251,5,M,2)
		panel(960,99,2+249*ratio,5,L,2)
	if g.lap>0:
		panel(26,162,282,31,D,5)
		txt(44,184,"第 %d 轮    力量 +%d%%    耗时 -%d%%"%[g.lap+1,g.power_rank*20,g.speed_rank*12],15,A)
	if g.message_t>0:
		panel(425,32,430,44,D)
		txt(640,61,g.message,19,L,true)

func mouse(x,y,c):
	draw_rect(Rect2(x-11,y-16,22,32),Color(c),false,2.)
	rect(x-9,y-14,8,13,c)
	rect(x-1,y-16,2,16,c)
func waypoint():
	var i=g.stage
	var club=g.WORK.has(g.train)
	var item=g.engaged if club else g.nearby
	if item.is_empty() and not g.carried.is_empty():item=g.carried
	var inside=g.pos.z> -11.86 and absf(g.pos.x)<13 and g.pos.z<12.
	var back=i<3 and not inside
	if (i>=3 or back) and g.train<0 and not g.inspect and not (i==7 and g.collapse<2.6):
		var p=g.target
		p.y=[0,0,0,2.13,4.48,14.,39.,7.][i]
		if inside or back:p=Vector3(0,2.84,-11.83)
		var pt=g.cam.unproject_position(p)
		if g.cam.is_position_behind(p):
			pt.x=61 if pt.x>640 else 1219
			pt.y=327
		pt.x=clampf(pt.x,64,1216)
		pt.y=clampf(pt.y,185,498)
		diamond(pt.x,pt.y,18,D)
		diamond(pt.x,pt.y,14,L)
		diamond(pt.x,pt.y,6,D)
		panel(pt.x-37,pt.y+21,74,27)
		txt(pt.x,pt.y+41,"回馆" if back else ("出口" if inside else "%d m"%roundi(g.pos.distance_to(g.target))),16,W,true)
	if g.train>=0 and g.train!=7:
		var word=g.WORK[g.train] if club else g.NAMES[g.train]
		var sub=(g.TARGETS[g.train] if g.power<100 else "肌群 +1") if club else ("侧街 ×1.5" if g.active_side>=0 else "连续训练")
		panel(432,572,416,62)
		panel(436,572,9,62,L)
		txt(470,610,word,23,W)
		txt(616,609,sub,16,A)
		txt(761,612,"%02d"% (g.combo+1),29,L)
		txt(808,609,"次",16,B)
	elif g.collapse>=0 and g.collapse<2.6:
		panel(450,557,380,54,D)
		txt(640,593,"高塔崩塌   /   力量极限",24,L,true)
	elif g.inspect:
		panel(461,568,358,54,D)
		txt(640,602,"移动退出展示    /    滚轮切换视角",17,L,true)
	elif not item.is_empty() or (g.near_id==i and i>=3) or g.train==7:
		var street=g.near_id==i and i>=3
		var title=g.NAMES[i] if street else g.WORK[item.k]
		if not street and item.kg>0:title+="   %d kg"%item.kg
		if g.spot>=0:title+="  ×1.5"
		panel(413,571,454,62)
		mouse(455,602,L)
		txt(484,610,"按住左键",19,W)
		txt(603,610,title,21,L)
	else:
		panel(430,579,420,50)
		txt(640,611,("引路中" if g.auto_walk else ("走近任意器械   ·   力量 56 可举汽车" if i<3 else "前往   /   "+g.NAMES[i])),18,L,true)
	if g.popup_t>0:
		var h=368-(.63-g.popup_t)*96
		panel(995,h-36,132,48)
		bolt(1022,h-12,22,L)
		txt(1050,h,g.popup,25,W)
	if g.train<0 or not g.carried.is_empty():
		var tips="WASD 移动      空格 跳跃      滚轮 视角      右键 菜单"
		if item.get("k",-1)==0:tips="WASD 移动     横移选重量     空格跳跃     滚轮视角     右键菜单"
		if not g.carried.is_empty():tips="可以边走边练     /     右键归还哑铃     /     中键菜单"
		elif back:tips="跟随标记回馆训练     /     再涨 %d 力量就能举车"%(56-g.power)
		elif i in [3,4] and not inside:tips="金色训练点 ×1.5     /     右键菜单可切路线或引路"
		panel(358,662,564,37,D,7)
		txt(640,687,tips,16,W,true)
func _draw():
	if not g or not g.font:return
	if g.hud_on:
		if g.state not in ["blast","fly","rise"]:draw_stats()
		if g.state=="town":waypoint()
		elif g.state=="orbit":
			panel(378,560,524,86)
			txt(640,597,"按住左键   /   轰击地球" if g.cracked<6 else ("松开左键   /   破星一拳" if g.charge>=1. else ("松开左键，再按住蓄力" if g.holdoff else "按住左键或 E 蓄力")),23,L,true)
			rect(414,615,452,9,M)
			rect(414,615,452*(g.cracked/6. if g.cracked<6 else g.charge),9,O if g.cracked<6 else L)
		elif g.state=="moon":
			panel(342,531,596,118)
			txt(640,578,"破星成功    /    月球漫步",31,L,true)
			txt(640,619,"再按 R 确认重开" if g.confirm>0 else "%d 次训练   ·   %02d 分 %02d 秒    /    点击选强化    中键菜单"%[g.total,int(g.clock/60),int(g.clock)%60],18,W,true)
		elif g.state=="fly":
			panel(458,569,364,54)
			txt(640,604,"月球   /   %s km"%int(maxf(0,384400*(1.-g.flight/5.8))),24,L,true)
	if g.flash>0:draw_rect(Rect2(0,0,1280,720),Color(1.,.89,.59,g.flash))
	if g.paused:draw_pause()
	if g.reward:
		rect(0,0,1280,720,"040c1ced")
		txt(640,167,"月球奖赏   /   永久强化",36,L,true)
		txt(640,213,"选择一项带入下一轮，力量与身高从头练起。每项最多 3 级。",18,W,true)
		for i in 2:
			var x=457+i*366
			var rank=g.power_rank if i==0 else g.speed_rank
			panel(x-171,261,342,214,M,15)
			badge(x,304,str(i+1))
			txt(x,364,"爆发力量" if i==0 else "快速恢复",27,W,true)
			txt(x,402,"每次力量收益 +20%" if i==0 else "每次训练耗时 -12%",19,A,true)
			txt(x,445,"已满级" if rank>=3 else "%d 级   →   %d 级"%[rank,rank+1],20,Y,true)
		txt(640,548,"已全部强化，点击此处再来一轮" if g.power_rank+g.speed_rank==6 else "点击强化卡开始下一轮    /    点击此处返回月面",21,L,true)
