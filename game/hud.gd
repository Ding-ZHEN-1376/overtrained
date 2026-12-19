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
func onbutton(i):
	return Rect2(467,302+i*64,346,50).has_point(get_local_mouse_position())

func draw_pause():
	rect(0,0,1280,720,"030b1acf")
	panel(383,103,514,507,D,34)
	panel(416,103,476,5,L,3)
	txt(640,180,"肌肉战争   /   破星",37,W,true)
	txt(640,219,"B R E A K E R    B A Y       //       已暂停",15,L,true)
	txt(640,264,"第 %02d 轮     ·     %d 次训练     ·     %s"%[g.lap+1,g.total,"存档写入失败" if g.save_fail else "进度已保存"],17,B,true)
	var items=["继续游戏             ESC","声音    "+("关" if g.mute else "开")+"               M","再按一次确认重开" if g.confirm>0 else ("选择强化                 R" if g.passed else "从头开始                 R")]
	for i in 3:
		panel(467,302+i*64,346,50,L if onbutton(i) else M)
		txt(640,335+i*64,items[i],21,D if onbutton(i) else W,true)
	txt(640,523,"V 切换视角    Q 正面展示    H 界面    F11 全屏",16,W,true)
	txt(640,558,"移动会结束本组训练    /    按 G 自动走向目标",16,B,true)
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
	txt(244,56,"身高",16,B)
	txt(241,92,"%.1f"% (g.size*1.86 if not g.passed else 42.),27,A)
	txt(303,91,"m",16,A)
	panel(23,126,302,28,D,6)
	for i in 7:panel(35+i*40,136,36,8,L if i<n else (O if i==n else M),3)
	panel(927,24,329,93)
	panel(1233,24,23,93,O)
	var label=["海湾健身房","海湾健身房","海湾健身房","滨海大道","常青路口","落日旅馆","云顶中心","震中","近地轨道","近地轨道","月海基地"]
	var a=n if g.state=="town" else (10 if g.passed else (9 if g.cracked>=6 else 8))
	txt(964,54,"%02d  /  %s"%[a+1,label[a]],16,L)
	txt(962,88,g.NAMES[a] if a<10 else "登月成功",24,W)
	if n<7:
		txt(1114,86,"%d / %d"%[g.power,g.LIMIT[n+1]],17,B)
		var ratio=(g.power-g.LIMIT[n])/float(g.LIMIT[n+1]-g.LIMIT[n])
		panel(960,99,251,5,M,2)
		panel(960,99,2+249*ratio,5,L,2)
	if g.lap>0:
		panel(26,162,282,31,D,5)
		txt(44,184,"第 %d 轮    力量 +%d%%    耗时 -%d%%"%[g.lap+1,g.power_rank*20,g.speed_rank*12],15,A)
	if g.message_t>0:
		panel(425,32,430,44,D)
		txt(640,61,g.message,19,L,true)

func waypoint():
	var i=g.stage
	var p=g.target
	p.y=[1.18,2.29,2.46,2.13,4.48,14.,39.,7.][i]
	var pt=g.cam.unproject_position(p)
	if g.cam.is_position_behind(p):
		pt.x=61 if pt.x>640 else 1219
		pt.y=327
	pt.x=clampf(pt.x,64,1216)
	pt.y=clampf(pt.y,185,498)
	var r=roundi(g.pos.distance_to(g.target))
	if i in [3,4] and g.train<0:
		panel(920,128,322,37,D,7)
		txt(1080,153,("Tab  换路线    /    侧街 ×1.5" if g.alt<0 else "Tab  换路线    /    已选侧街 ×1.5"),17,Y,true)
	if g.train<0 and (g.near_id!=i or i>=3) and not g.inspect and not (i==7 and g.collapse<2.6):
		diamond(pt.x,pt.y,22,D)
		diamond(pt.x,pt.y,17,L)
		diamond(pt.x,pt.y,8,D)
		panel(pt.x-37,pt.y+25,74,27)
		txt(pt.x,pt.y+45,"%d m"%r,16,W,true)
	if g.train<0 and not g.inspect:
		draw_circle(Vector2(640,360),5,Color("07182bab"))
		draw_circle(Vector2(640,360),2.6,Color(W))
	if g.train>=0 and g.train<7:
		panel(444,566,392,78)
		txt(471,596,g.NAMES[g.train]+("  ×1.5" if g.active_side>=0 else ""),21)
		txt(677,596,"绿区按空格   ×2",16,L)
		rect(468,612,338,9,M)
		rect(468+338*.63,612,338*.28,9,L)
		rect(467+338*g.action,607,5,19,W)
		if g.combo>=1:
			panel(1000,208,144,44,D)
			txt(1072,238,"%02d   连击"%(g.combo+1),22,Y,true)
	elif g.collapse>=0 and g.collapse<2.6:
		panel(450,557,380,54,D)
		txt(640,593,"高塔崩塌   /   力量极限",24,L,true)
	elif g.inspect:
		panel(481,568,318,54,D)
		txt(640,602,"Q   退出展示    /    V   第一人称",17,L,true)
	elif g.near_id==i or g.train==7:
		panel(432,565,416,64)
		badge(479,597,"E")
		txt(517,604,"按住左键或 E",18,B)
		txt(655,604,g.NAMES[i]+("  ×1.5" if g.spot>=0 else ""),21,L)
	else:
		panel(454,572,372,52)
		badge(494,598,"G")
		txt(535,605,("引路中   /   " if g.auto_walk else "引路   /   前往 ")+g.NAMES[i],19)
	if g.popup_t>0:
		var h=353-(.65-g.popup_t)*97
		panel(1018,h-32,112,45)
		bolt(1040,h-10,20,L)
		txt(1065,h,g.popup,25,W)
	panel(270,661,740,40)
	txt(640,687,"WASD 移动     Shift 奔跑     空格 跳跃     V 视角     Q 展示     G 引路     Esc 暂停",16,W,true)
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
			txt(640,619,"再按 R 确认重开" if g.confirm>0 else "%d 次训练   ·   %02d 分 %02d 秒    /    R 选择强化    Esc 菜单"%[g.total,int(g.clock/60),int(g.clock)%60],18,W,true)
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
		txt(640,548,"已全部强化，按 Enter 再来一轮" if g.power_rank+g.speed_rank==6 else "按 1 或 2 选择并重开    /    Esc 返回月面",21,L,true)
