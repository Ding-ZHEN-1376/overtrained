extends "res://icons.gd"
var help_open=false
var g
const L="fff01b"
const ART=preload("res://comic.png")
const SKY="05d6f2"
var heavy
const O="ff6533"
const W="fff9ed"
const B="a5bbd1"
const A="5af0de"
const D="0a1629ef"
const M="1c3450"
const Y="ffda67"
func _ready():
	heavy=FontVariation.new()
	heavy.base_font=g.font
	heavy.variation_embolden=.71
	heavy.variation_transform=Transform2D(Vector2(1,0),Vector2(-.146,1),Vector2.ZERO)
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
func reward_at(p):
	if p.y>475 and p.y<630:return 3 if g.power_rank+g.speed_rank==6 else 2
	for i in 2:
		if Rect2(286+i*366,261,342,214).has_point(p):return i
	return -1
const RED="ff554c"
const WARM="ffbb46"
const NAVY="0b1628"
const SLATE="162b44"
func within(p,x,y,w,h):return Rect2(x,y,w,h).has_point(p)
func over(x,y,w,h):return within(get_local_mouse_position(),x,y,w,h)
func button(x,y,w,h,word,c=L,s=18):
	var hot=over(x,y,w,h)
	panel(x-2,y-2,w+4,h+8,"020817",10)
	panel(x,y,w,h,c if hot else "355679",10)
	if not hot:
		panel(x+2,y+2,w-4,h-4,"133258",9)
		panel(x,y,8,h,c,4)
	txt(x+w*.5,y+h*.5+s*.36,word,s,NAVY if hot else W,true)
# All pause hit targets share the same layout as their visible buttons.
var test_open=false
var volume_hold=false
var menu_mouse=Vector2(-100,-100)
const PAUSE_X=447
const PAUSE_W=386
const SETTINGS_BAR=Rect2(369,155,260,44)
const BACK_BUTTON=Rect2(488,578,304,52)
const TEST_BUTTON=Rect2(1133,634,112,42)
func pause_item(i):
	return Rect2(PAUSE_X-i*4+8,200+i*72,PAUSE_W,58)
func test_item(i):
	return Rect2(372+(i%2)*280,238+(i/2)*84,256,64)
func button_at(p):
	if help_open:
		if within(p,245,153,114,48):return 20
		if SETTINGS_BAR.has_point(p):return 21
		if within(p,752,153,278,48):return 22
		if BACK_BUTTON.has_point(p):return 5
	elif test_open:
		if BACK_BUTTON.has_point(p):return 5
		for i in 6:
			if test_item(i).has_point(p):return 10+i
	else:
		if TEST_BUTTON.has_point(p):return 6
		for i in 5:
			if pause_item(i).has_point(p):return i
	return -1
func pause_close_panel():
	test_open=false
	help_open=false
	volume_hold=false
	menu_mouse=Vector2(-100,-100)
func level_at(p):
	return clampi(ceili((p.x-SETTINGS_BAR.position.x)/26.),0,10)
func pause_card(x,y,w,h):
	panel(x-5,y+5,w+10,h+8,"020816",32)
	panel(x-3,y-3,w+6,h+6,SKY,32)
	panel(x,y,w,h,"081934",32)
	dots(x+w-211,y+9,21,9,9,"113861")
	for i in 3:panel(x+w-116+i*27,y,43,64,L,28)
func pause_return():
	var r=BACK_BUTTON
	button(r.position.x,r.position.y,r.size.x,r.size.y,"返回菜单",A,20)
func test_navigation():
	pause_card(292,118,696,543)
	ink(368,193,"测试导航",37,W)
	for i in 6:
		var r=test_item(i)
		var x=r.position.x
		var y=r.position.y
		var enabled=g.state=="town" and (g.freight<0 or i>=4)
		var c=[A,WARM,A,WARM,L,SKY][i]
		var hot=enabled and r.has_point(menu_mouse)
		panel(x,y+5,256,64,"020816")
		panel(x,y,256,64,c if hot else "14355c" if enabled else M)
		symbol(["pair","food","lab","box","path","map"][i],x+42,y+32,31,NAVY if hot else c if enabled else B,NAVY if hot else W)
		var label=["前往哑铃架","去食堂","去药店","街上接活","自动引路" if g.freight>=0 else "主线引路","小镇地图"][i]
		txt(x+141,y+39,label,20,NAVY if hot else W if enabled else B,true)
	if g.state!="town":txt(640,532,"回到小镇后可用",17,B,true)
	elif g.freight>=0:txt(640,532,"配送途中，跟随当前订单引路",17,WARM,true)
	else:txt(640,532,"选择地点自动引路，移动即可中断",17,B,true)
	pause_return()
func close_x():
	panel(1168,39,66,47,L if over(1168,39,66,47) else M)
	txt(1201,73,"×",30,NAVY if over(1168,39,66,47) else W,true)
func draw_pause():
	rect(0,0,1280,720,"020d20aa")
	if help_open:
		manual()
		return
	if test_open:
		test_navigation()
		return
	pause_card(384,81,512,537)
	symbol("pause",496,141,39,L)
	ink(536,157,"游戏暂停",40,W)
	for i in 5:
		var row=pause_item(i)
		var x=row.position.x
		var y=row.position.y
		var enabled=i!=1 or g.state=="town"
		var hot=enabled and row.has_point(menu_mouse)
		var confirm=i==3 and g.confirm>0.
		var c=O if confirm else L if i==0 else A
		var light=hot or i==0 or confirm
		var fg=NAVY if light else W if enabled else B
		panel(x-2,y-2,390,66,"040c1f")
		panel(x,y,386,58,W if hot and i==0 else c if light else "274f77")
		if not light:panel(x+2,y+2,382,54,"133155" if enabled else SLATE)
		symbol(["play","book","tune","restart","exit"][i],x+51,y+29,28,fg if light else c if enabled else B,fg)
		var label=["继续游戏","训练手册","游戏设置","重新开始","保存退出"][i]
		if confirm:label="再点确认重开"
		txt(x+195,y+37,label,22,fg,true)
		if hot:symbol("arrow",x+332,y+29,24,NAVY)
		if confirm:rect(x+10,y+53,364*clampf(g.confirm/3.,0.,1.),4,NAVY)
	if g.save_fail:txt(640,589,"保存失败，请检查存档目录",16,RED,true)
	elif g.confirm>0.:
		txt(640,589,"选择强化后开始新一轮" if g.passed else "本轮进度将清空，永久强化保留",16,WARM,true)
	else:
		symbol("check",579,580,17,A)
		txt(652,586,"已自动保存",16,B,true)
	var p=TEST_BUTTON.position
	var hi=TEST_BUTTON.has_point(get_local_mouse_position())
	panel(p.x,p.y,112,42,A if hi else NAVY)
	symbol("pin",p.x+30,p.y+21,20,NAVY if hi else A)
	txt(p.x+70,p.y+27,"测试",17,NAVY if hi else W,true)
func handbook_tab(p):
	for i in 2:
		if within(p,558+i*230,46,222,59):return ["body","guide"][i]
	return ""
func handbook():
	ink(54,85,"训练手册",37,W)
	for i in 2:
		var x=558+i*230
		var on=g.page==["body","guide"][i]
		var hot=over(x,46,222,59)
		var fg=NAVY if on else L if hot else W
		panel(x-2,46,226,65,"020917")
		panel(x,46,222,59,L if on else "1e5278" if hot else "12365a")
		symbol(["strength","book"][i],x+40,76,29,fg,NAVY if on else A)
		txt(x+108,83,["体型档案","训练图鉴"][i],19,fg,true)
		panel(x+165,58,36,35,NAVY if on else M,5)
		txt(x+183,82,["B","T"][i],17,L if on else A,true)
	close_x()
func body_row(p):
	for i in 20:
		if within(p,542+335*(i/10),160+(i%10)*39,312,36):return i
	return -1
func dossier():
	var bk=g.fresh if g.baseline else g.book
	if g.page=="intro":
		cover()
		return
	rect(0,0,1280,9,L)
	panel(481,9,865,711,"081429fc",72)
	dots(1012,14,28,9,8,"113153")
	handbook()
	panel(45,101,172,33,L,7)
	txt(130,124,"第一天" if g.baseline else nickname(),15,NAVY,true)
	var info=[[548,"scale","%.1f kg"%bk.mass()],[681,"drop","体脂 %.1f%%"%bk.fat_percent()],[829,"strength","力量 %d"%(0 if g.baseline else g.power)],[1004,"height","户外 %.2f m"%bk.HEIGHTS[bk.tall]]]
	for row in info:
		symbol(row[1],row[0]+14,131,23,A,W)
		txt(row[0]+34,137,row[2],16,W)
	for i in 20:
		var x=542+335*(i/10)
		var y=160+i%10*39
		var lv=bk.levels[i]
		var c=[A,A,A,L,L,L,WARM,WARM,A,A,A,O,O,O,L,L,L,L,L,L][i]
		var hot=within(menu_mouse,x,y,312,36)
		panel(x,y,312,35,"23537a" if hot else SLATE,4)
		txt(x+13,y+24,bk.GROUPS[i],16,W)
		rect(x+111,y+14,113,7,NAVY)
		if lv>0:rect(x+111,y+14,113*minf(1.,lv/bk.ceiling()),7,c)
		txt(x+265,y+24,"%.1f"%lv,15,c if lv>0 else B,true)
		if hot and g.freight<0:symbol("arrow",x+294,y+18,15,L)
	var n=body_row(menu_mouse)
	var rec=bk.recommend() if n<0 else bk.for_group(n)
	symbol("path",565,582,22,L)
	var hint="点肌群找器械" if n<0 else bk.GROUPS[n]+"   →   "+bk.EX[rec][0]
	txt(590,588,hint if g.freight<0 else "送达后可引路",18,L)
	txt(945,588,"围度上限 %d    脂肪 %.1f kg"%[bk.ceiling(),bk.fat],16,B)
	if g.freight<0:button(545,615,295,62,"推荐    "+bk.EX[g.book.recommend()][0]+"   →")
	button(871,615,309,62,"返回游戏",A)
	button(61,626,178,50,"转身  /  拖动旋转",A,16)
	button(261,626,184,50,"回到当前体型" if g.baseline else "对比开局体型",L,16)
	panel(63,553,366,47,D)
	txt(244,584,"开局    138 kg    /    体脂 42.8%" if g.baseline else "已减脂 %.1f kg     /     增肌 %.1f kg"%[59.-bk.fat,bk.mass()-79.-bk.fat],17,L,true)
func anatomy(x,y,sc,idx):
	var ex=g.book.EX[idx]
	draw_set_transform(Vector2(x,y),0,Vector2.ONE*sc)
	for back in [false,true]:
		var a=114 if back else 0
		var ink="4b637a"
		draw_circle(Vector2(a,9),8.8,Color("9db2c5"))
		rect(a-5,13,10,11,ink)
		poly([Vector2(a-19,22),Vector2(a+19,22),Vector2(a+13,55),Vector2(a+15,74),Vector2(a-15,74),Vector2(a-13,55)],ink)
		for side in [-1,1]:
			draw_polyline(PackedVector2Array([Vector2(a+20*side,29),Vector2(a+26*side,53),Vector2(a+37*side,78)]),Color(ink),10,true)
			draw_polyline(PackedVector2Array([Vector2(a+9*side,71),Vector2(a+11*side,97),Vector2(a+14*side,134)]),Color(ink),12,true)
			draw_circle(Vector2(a+38*side,81),5.,Color(B))
			rect(a+(10 if side>0 else -22),134,12,5,ink)
			var regions=[[8,10,24,8,5],[2,20,29,7,7],[4,25,43,5,10],[10,7,36,7,8],[9,12,46,6,10],[13,4,56,3,11],[15,13,66,5,7],[14,7,72,7,7],[17,10,88,7,12],[19,13,113,6,13],[5,32,65,4,10]] if back else [[1,23,29,6,7],[0,17,29,6,7],[3,24,43,5,10],[5,31,63,5,12],[6,8,30,8,5],[7,8,38,8,4],[11,4,54,4,11],[12,12,54,4,11],[16,12,85,7,15],[18,5,81,4,10],[19,13,114,5,13]]
			for region in regions:
				var j=region[0]
				var c=RED if j in ex[1] else (WARM if j in ex[2] else "91acc4")
				var pts=PackedVector2Array()
				for q in 14:
					var angle=q*PI/7.
					pts.append(Vector2(a+(region[1]+cos(angle)*region[3]+(sin(angle)*2.9 if j==5 else 0))*side,region[2]+sin(angle)*region[4]))
				draw_colored_polygon(pts,Color(c))
	draw_set_transform(Vector2.ZERO)
func guide_pick(p):
	for i in 16:
		if within(p,99+i%2*299,163+(i/2)*57,285,50):return g.book.ROUTINES[i] if i<15 else g.book.recommend()
	return -1
func guide_load(idx):
	var bk=g.book
	if idx in bk.BENCH or idx in bk.FREE:
		return "单手 %d kg"%bk.PAIRS[bk.fitting_pair(idx,g.power)]
	if idx in bk.ADJUSTABLE:
		# Use the same grade calculation and plate / selector increments as the gym.
		for st in g.iron.machines:
			if st.k!=idx:continue
			var kg=st.max_kg
			while kg>st.increment and bk.effort(idx,kg,g.power).grade>0:kg-=st.increment
			return "配重 %d kg"%kg
	return ""
func guide_view():
	rect(0,0,1280,720,"04152afb")
	rect(0,0,1280,9,L)
	dots(47,15,52,12,8,"10365a")
	handbook()
	txt(106,144,"点动作找器械" if g.freight<0 else "送达后可引路",17,A)
	var idx=guide_pick(menu_mouse)
	var show_recommendation=idx<0
	if idx<0:idx=g.book.recommend()
	for i in 16:
		var n=g.book.ROUTINES[i] if i<15 else g.book.recommend()
		var x=99+i%2*299
		var y=163+(i/2)*57
		var c=A if i<4 else WARM if i<8 else L
		var hot=within(menu_mouse,x,y,285,50) or (show_recommendation and i==15)
		panel(x-2,y-2,289,56,"030b18",7)
		panel(x,y,285,50,c if hot else "133257",7)
		symbol("star" if i==15 else "pair" if i<4 else "bench" if i<8 else "strength",x+37,y+25,26,NAVY if hot else c,NAVY if hot else c)
		txt(x+145,y+32,("推荐  " if i==15 else "")+g.book.EX[n][0],18,NAVY if hot else W,true)
		if hot and g.freight<0:symbol("arrow",x+252,y+25,21,NAVY)
	panel(723,139,446,474,"184265",16)
	dots(778,147,47,10,8,"265980")
	ink(944,199,g.book.EX[idx][0],30,L,true)
	anatomy(864,224,1.36,idx)
	txt(942,449,g.book.EX[idx][3],20,W,true)
	txt(943,497,"主练   "+g.book.names(g.book.EX[idx][1]),18,"ff7960",true)
	txt(943,533,"辅助   "+g.book.names(g.book.EX[idx][2]),16,WARM,true)
	var advice=guide_load(idx)
	if advice=="":
		txt(943,574,"体力 −%d / 次"%g.book.cost(),18,A,true)
	else:
		panel(759,550,374,42,"0e2d4b",6)
		symbol("energy",790,571,20,A)
		txt(808,577,"−%d / 次"%g.book.cost(),16,A)
		txt(987,577,"建议  "+advice,17,L,true)
	for i in 3:
		symbol(["pair","bench","strength"][i],127+i*159,655,24,[A,WARM,L][i],[A,WARM,L][i])
		txt(152+i*159,661,["哑铃架","健身椅","器械"][i],16,B)
	symbol("tree",792,654,24,A)
	txt(819,661,"户外举树时，滚轮能换三种姿势",16,B)
func offer_pick(p):
	if g.desk>=2:
		var choices=commission_ids()
		for i in choices.size():
			if commission_rect(i).has_point(p):return choices[i]
		return -1
	var count=4 if g.desk==0 else 5
	for i in count:
		if within(p,88+i*(1104/count),187,1104/count-12,363):return i
	return -1
func goods(x,y,n):
	draw_circle(Vector2(x,y),56,Color("203c53"))
	if n<4:
		var c=[A,O,L,WARM][n]
		for j in range(5):
			draw_circle(Vector2(x-29+15*j,y-6-10*sin(j*.79)),15,Color([W,"7ab63d",c,W,c][(j+n)%5]))
		draw_circle(Vector2(x+10,y-9),17,Color(W))
		draw_circle(Vector2(x+10,y-9),9,Color(WARM))
		poly([Vector2(x-47,y),Vector2(x+47,y),Vector2(x+27,y+30),Vector2(x-27,y+30)],c)
		rect(x-46,y,92,6,W)
		rect(x-22,y+30,44,6,W)
	elif n<9:
		var w=[67,51,35,38,66][n-4]
		var c=[L,A,O,"8d81ff","fb559a"][n-4]
		rect(x-w*.5,y-27,w,64,W)
		rect(x-w*.5-2,y-36,w+4,13,NAVY)
		rect(x-w*.5,y-16,w,40,c)
		bolt(x,y+4,21,NAVY)
	else:
		var c=["dd9152","a0bacb",O][n-7]
		rect(x-44,y-29,88,61,c)
		for j in [-1,1]:rect(x+j*31-4,y-31,8,66,WARM)
		rect(x-17,y-13,34,24,W)
		for j in 5:rect(x-12+j*5,y-9,3,16,NAVY)
func storefront():
	var bk=g.book
	if g.desk>=2:
		commissions()
		return
	var count=4 if g.desk==0 else 5
	var accent=WARM if g.desk==0 else A
	mask(g.SERVICES[g.desk],"")
	symbol("energy",492,90,32,L)
	ink(520,100,str(bk.energy),24,W)
	symbol("coin",675,90,32)
	ink(702,100,str(bk.money),24,W)
	symbol("height" if g.desk==1 else "scale",872,90,32,W,A)
	ink(900,100,"%.2f m"%bk.HEIGHTS[bk.tall] if g.desk==1 else "%.1f kg"%bk.mass(),22,W)
	var stride=1104/count
	for i in count:
		var n=4*g.desk+i
		var item=bk.MENU[n]
		var x=88+stride*i
		var mid=x+(stride-12)/2.
		var hot=over(x,187,stride-12,363)
		panel(x-3,181,stride-6,370,accent if hot else "33557a",10)
		panel(x,184,stride-12,363,SLATE,10)
		dots(x+24,197,(stride-55)/9,9,9,"244362")
		goods(mid,271,n)
		ink(mid,369,item[0],24,W,true)
		var benefits=["+48","+72","+80","回满","增肌 +60%","力量 +1","增肌 ×2","%.2f m"%bk.HEIGHTS[mini(4,bk.tall+1)],"容量 +180"]
		var details=["","增肌 +40% · 9 次","减脂 · 10 次","消耗 −2 · 10 次","10 次","12 次","力量 +1 · 消耗 +2","户外","每组"]
		symbol(["energy","energy","energy","energy","pair","strength","pair","height","strength"][n],mid-(64 if n>=4 else 37),403,23,accent,accent)
		txt(mid+15,410,benefits[n],18,accent,true)
		if n in [1,2,3,4,5,6]:
			symbol(["","pair","drop","energy","clock","clock","clock"][n],mid-(74 if n in [1,6] else (45 if n in [4,5] else 62)),440,18,B,B)
		txt(mid+9,446,details[n],15,B,true)
		if n==6:txt(mid+42,235,"×8",16,WARM)
		var call="免费" if n==0 else "¥ "+str(bk.price(n))
		if n in [4,5,6] and bk.effects[n]>0:call="剩 %d 次"%bk.effects[n]
		if n==7 and bk.tall==4:call="已满"
		panel(x+12,469,stride-36,55,L if hot else accent,7)
		txt(mid,505,call,20,NAVY,true)
	if g.notice!="":ink(640,612,g.notice,21,L,true)
	elif g.desk==0:
		symbol("food",571,603,28,WARM,A)
		txt(677,610,"餐效不叠加",17,B,true)
	else:
		symbol("star",550,604,27,L)
		txt(667,610,"围度上限  %d"%bk.ceiling(),18,A,true)
func commission_ids():
	return [2,3] if g.desk==2 else [0,1,4]
func commission_rect(i):
	if g.desk==2:return Rect2(112+i*539,160,516,418)
	return Rect2(87+i*375,160,354,418)
func commissions():
	mask(g.SERVICES[g.desk],"选择委托")
	symbol("coin",915,91,31)
	ink(943,101,str(g.book.money),23,W)
	var choices=commission_ids()
	for i in choices.size():
		var n=choices[i]
		var row=g.offer(n)
		var card=commission_rect(i)
		var x=card.position.x
		var w=card.size.x
		var mid=x+w*.5
		var hovering=card.has_point(get_local_mouse_position())
		var shade=[WARM,A,SKY,O,L][n]
		panel(x-3,158,w+6,426,"020916",20)
		panel(x,160,w,418,shade if hovering else "264560",20)
		panel(x+4,164,w-8,410,"132d47" if not hovering else "1a3b5a",19)
		dots(x+36,172,11,7,9,"245071")
		panel(x+31,186,56,29,shade,5)
		txt(x+59,207,"%02d"%(i+1),17,NAVY,true)
		circ(mid,239,54,"0e1c30")
		draw_arc(Vector2(mid,239),53,-1.41,3.94,64,Color(shade),3.,true)
		symbol(["pizza","box","motor","truck","pizza"][n],mid,238,63,W,shade)
		if n==4:
			panel(mid+21,257,55,26,shade,5)
			txt(mid+48,277,"×4",17,NAVY,true)
		ink(mid,336,row.name,29,W,true)
		symbol("pin",mid-48,369,24,shade)
		txt(mid+13,376,row.title,20,W,true)
		rect(x+46,399,w-92,2,"385470")
		txt(mid,430,"%d 件   ×   %d kg"%[row.qty,row.kg],18,B,true)
		txt(mid,464,"单价   ¥ %d"%row.unit,20,shade,true)
		panel(x+25,491,w-50,60,L if hovering else shade,10)
		txt(mid-10,529,"接单",21,NAVY,true)
		symbol("arrow",mid+41,521,25,NAVY)
	symbol("truck",521,621,31,W,WARM)
	txt(669,628,"货车在店门口，送达后结算",18,B,true)
func freight_strip():
	var order=g.courier
	var job=g.waybill
	var phase=job.phase
	var text="自动引路"
	var icon="box"
	if phase=="park" or phase=="lift":
		var at=order.zone()
		if phase=="lift":text="试搬中"
		elif at=="cab":text="上车"
		elif job.failed:text="去驾驶室"
		elif at=="tail":text="试搬"
		else:text="去车尾"
		if phase=="park":
			if not job.failed and at!="tail":
				pin(order.bay+Vector3(0,2.32,-1.99),"车尾 · 试搬",WARM)
			if at!="cab":pin(order.cab_spot+Vector3.UP*1.52,"驾驶室",A)
	else:
		var meters=roundi(order.distance(g.pos,order.goal))
		pin(order.goal+Vector3.UP*1.54,"%s  %d m"%[order.title,meters],WARM)
		if phase=="drive":
			if order.cockpit():
				panel(838,480,355,88,D,11)
				txt(1016,509,"W 前进    S 刹车 / 倒车    A D 转向",16,W,true)
				key_icon(897,540,"left","自动引路",L)
				key_icon(1059,540,"right","退单",B)
				return
			icon="truck"
			panel(463,564,354,46,D,9)
			txt(501,595,"%02d"%roundi(absf(order.velocity)*3.6),21,A,true)
			txt(523,594,"km/h",15,B)
			rect(574,576,2,20,M)
			txt(684,594,"W / S 加减速    A / D 转向",16,W,true)
		elif job.whole:icon="strength"
	if g.auto_walk:text="停止引路"
	panel(406,623,468,63,D,12)
	panel(406,623,13,63,A if phase=="drive" else WARM,11)
	symbol(icon,451,654,29,W,A)
	ink(478,662,"连车扛起" if job.whole else job.name,19,W)
	rect(585,641,2,27,M)
	key_icon(617,653,"left",text,L)
	key_icon(769,653,"right","退单",B)
func show_receipt():
	var s=g.last_slip
	if s.is_empty():return
	var x=953+roundi(323.*smoothstep(6.74,7.,g.receipt))
	var paper="fff9e9"
	rect(x+6,139,287,365,"03152c88")
	rect(x,132,287,363,paper)
	for j in 14:
		var dx=x+j*20.5
		poly([Vector2(dx,494),Vector2(dx+10.25,503),Vector2(dx+20.5,494)],paper)
	rect(x,132,287,50,NAVY)
	rect(x,132,7,50,A)
	symbol("check",x+32,157,28,A)
	txt(x+55,165,"已送达",21,W)
	txt(x+223,163,"# %03d"%g.book.jobs,16,A,true)
	txt(x+144,213,"%s   →   %s"%[s.title,s.to],18,NAVY,true)
	for y in [229,399]:
		for j in 25:rect(x+20+j*10,y,6,2,"b2b6b0")
	for i in 5:
		var y=257+i*31
		var price=[s.unit,s.gross,s.rent,s.fuel,s.other][i]
		var costs=["保温袋","周转箱","防震垫","救援保险","打包费"]
		var word=["件数   %d"%s.qty,"收入","租金","油费",costs[s.id]][i]
		var color=NAVY if i<2 else "526073"
		txt(x+22,y,word,17,color)
		var amount=("单价   " if i==0 else "− " if i>1 and price>0 else "")+"¥ %d"%price
		var width=g.font.get_string_size(amount,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
		txt(x+262-width,y,amount,18,color)
	rect(x+20,415,247,55,"123547")
	txt(x+34,450,"实收",21,W)
	ink(x+186,453,"¥ %d"%s.pay,27,L,true)
	rect(x+20,479,247*minf(g.receipt/7.,1.),3,"25b6a7")

func energy():
	var e=g.book.energy
	var color=A if e>=g.book.cost() else O
	panel(20,21,370,53,"040c18b8",11)
	panel(17,17,370,53,D,11)
	panel(17,17,9,53,L,8)
	symbol("energy",46,43,30,L)
	ink(70,52,str(e),21,W)
	for i in 10:
		panel(121+i*10,33,10,20,"264966",4)
		var frac=clampf((e-i*10)/10.,0,1)
		if frac>0:panel(121+i*10,33,10*frac,20,color,4*frac)
	symbol("coin",254,43,29)
	ink(279,52,str(g.book.money),21 if g.book.money<100000 else 16,W)
func stats():
	var b=g.book
	energy()
	panel(18,76,136,43,D,9)
	symbol("strength",47,96,31,L,O)
	ink(73,105,str(g.power),23,W)
	if g.size>1.01 or (g.pos.z< -12. and b.tall>0):
		panel(158,76,143,43,D,9)
		symbol("height",184,97,23,W,A)
		txt(203,104,"%.1f m"%(g.size*1.86),18,A)
	elif g.state=="town" and g.train<0 and g.carried.is_empty():
		panel(158,76,230,43,D,9)
		symbol("scale",185,97,23,W,A)
		txt(204,104,"%.1f kg"%b.mass(),16,W)
		symbol("drop",290,97,20,SKY)
		txt(306,104,"%.1f%%"%b.fat_percent(),16,W)
	var count=0
	for j in range(1,7):
		if b.effects[j]>0:
			var x=19+count*86
			panel(x,125,84,33,D,6)
			symbol(["","food","drop","energy","lab","strength","star"][j],x+21,141,22,[W,WARM,SKY,A,L,A,"ff7694"][j])
			txt(x+41,147,"×"+str(b.effects[j]),15,W)
			count+=1
	if g.state=="town":
		var home=g.stage<3
		var ready=g.stage==7
		var goal=56 if home else g.LIMIT[mini(7,g.stage+1)]
		var title="举车" if home else g.NAMES[g.stage]
		var icon="truck" if home else ["truck","tree","tower","strength","star"][g.stage-3]
		if g.freight>=0:
			title=g.courier.title
			icon="pin"
		if (g.train<0 and g.carried.is_empty()) or (not home and g.train>0 and not g.WORK.has(g.train)):
			panel(965,17,295,65,D,12)
			panel(1244,17,16,65,O,11)
			symbol(icon,998,46,29,L,A)
			ink(1021,54,title,20,W)
			if g.freight>=0:
				symbol("box",1153,46,23,WARM,L)
				txt(1172,53,"×%d"%g.waybill.qty,18,W)
			elif not ready:
				txt(1134,53,"%d / %d"%[g.power,goal],16,L)
				panel(989,68,235,5,M,3)
				var progress=minf(1.,float(g.power)/goal)
				if progress>0:panel(989,68,235*progress,5,L,3)
			if home and g.freight<0:
				for i in 2:
					var done=[b.meals,b.jobs][i]>0
					var posx=1103+74*i
					panel(posx,87,72,34,D,7)
					symbol(["food","box"][i],posx+23,104,22,A if done else B,WARM if done else B)
					if done:symbol("check",posx+49,104,22,A)
					else:draw_arc(Vector2(posx+49,104),6,0,TAU,20,Color(B),1.6,true)
	if g.message_t>0:
		var w=clampf(g.font.get_string_size(g.message,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+53,106,527)
		panel(652-w*.5,25,w,41,D)
		ink(652,53,g.message,18,L,true)
func cue(word,kind="left",tint=L,other=""):
	var w=maxf(138,g.font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+89+(41 if other!="" else 0))
	var x=640.-w*.5
	panel(x+2,621,w,57,"040c17b2")
	panel(x,616,w,57,D)
	panel(x,616,12,57,tint,10)
	symbol(kind,x+36,644,32,W,tint)
	if other!="":symbol(other,x+76,644,27,tint,W)
	ink(x+(101 if other!="" else 67),653,word,21,tint)
func key_icon(x,y,key,word,tint=W):
	symbol(key,x,y,28,W,tint)
	txt(x+22,y+6,word,16,tint)
func rack_strip(st):
	var spring=clampf(1.-(g.t-g.selected_since)*5.,0,1)
	var y=611.
	panel(367,y+4,548,76,"010917b9",15)
	panel(364,y,548,76,D,15)
	symbol("wheel",401,y+36,33,W,A)
	for j in 5:
		var hot=j==st.type
		var kg=g.book.PAIRS[j]
		var can_take=g.book.can_carry(kg,g.power)
		var tint=L if can_take else WARM
		var x=434+54*j
		var lift=5.+spring*4. if hot else 0.
		panel(x,y+13.-lift,53,46,tint if hot else M,6)
		if hot:panel(x,y+62,47,4,tint,2)
		txt(x+24,y+44-lift,str(kg),22 if hot else 18,NAVY if hot else B,true)
		if not can_take:symbol("lock",x+43,y+22.-lift,14,NAVY if hot else WARM)
	txt(718,y+44,"kg",18,A)
	rect(757,y+16,2,42,M)
	if not g.book.can_carry(st.kg,g.power):
		key_icon(783,y+37,"lock","前臂不足",WARM)
	else:key_icon(787,y+37,"left","拿起",L)
	if not g.returning_to.is_empty() and g.book.can_carry(st.kg,g.power):
		symbol("bench",861,y+37,27,W,A)
func load_tag(x,y,info):
	var color=[A,WARM,RED][info.grade]
	var word=["轻松","吃力","过重"][info.grade]
	if info.grade>0:word=g.book.SHORT_GROUP[info.weak]+" · "+word
	if info.tired and info.grade==1 and g.sore_left>0.:word=g.book.SHORT_GROUP[info.weak]+"拉伤 %ds"%ceili(g.sore_left)
	panel(x,y,127,33,NAVY,7)
	symbol(["check","strength","lock"][info.grade],x+17,y+16,19,color,W)
	txt(x+75,y+22,word,15,color,true)

func targets(x,y,move):
	var primary=g.book.EX[move][1]
	var short=g.book.SHORT_GROUP
	anatomy(x,y,.478,move)
	var word=short[primary[0]]
	if primary.size()>1:word+="·"+short[primary[1]]
	txt(x+26,y+83,word,14,W,true)
func movement_strip(k):
	var bench=k==18
	var list=g.book.BENCH if bench else g.book.FREE
	var choice=g.bench_move if bench else g.standing_move
	var active=g.train>=0
	var pending=active and choice!=g.active_move
	var exhausted=g.book.energy<g.book.cost()
	var effort=g.effort_now if active and not pending and not g.effort_now.is_empty() else g.effort_for(choice,g.carried.kg,g.power)
	var verb="停止" if active else ("去吃饭" if exhausted else "试举" if effort.grade==2 else "开练")
	var spring=clampf(1.-(g.t-g.selected_since)*5.5,0,1)
	var reps=g.combo+int(g.hit)
	if not pending and not g.full_strip():
		# The selector folds down without pausing or changing the scroll action.
		panel(409,637,462,57,D,10)
		panel(409,637,10,57,A if bench else L,9)
		symbol("wheel",442,665,25,W,A)
		exercise(choice,489,665,45,false,.77)
		panel(817,650,36,30,M,4)
		txt(835,672,"F",17,B,true)
		ink(518,674,g.book.EX[choice][0],19,W)
		txt(641,671,("× %02d"%reps if active and reps else "%d kg"%g.carried.kg),16,A)
		key_icon(735,665,"left",verb,L if not exhausted or active else O)
		if effort.grade>0:load_tag(574,598,effort)
		if active and g.action>.01:panel(421,637,445*g.action,3,L,2)
		return
	var y=595.
	var slot_label=["卧推","上斜","飞鸟","推肩"] if bench else ["弯举","侧平举","划船","提踵"]
	panel(306,y+4,673,102,"020714ae",17)
	panel(303,y,673,102,"071629f4",17)
	panel(304,y,12,102,A if bench else L,10)
	symbol("bench" if bench else "pair",355,y+31,36,A if bench else L)
	txt(353,y+72,"%d kg"%g.carried.kg,16,W,true)
	symbol("wheel",405,y+48,30,W,A)
	for j in 4:
		var hot=choice==list[j]
		var x=437+67*j
		var top=y+(3.-6.*spring if hot else 10.)
		panel(x,top,66,81,L if hot else "173454",7)
		if hot:
			panel(x-1,top+84,60,4,L,2)
		elif active and g.active_move==list[j]:panel(x,top+78,60,3,A,2)
		exercise(list[j],x+34,top+28,51,hot,.5-.5*cos(g.t*5.))
		txt(x+30,top+70,slot_label[j],16 if hot else 15,NAVY if hot else W,true)
		var risk=g.effort_for(list[j],g.carried.kg,g.power).grade
		if risk>0:circ(x+55,top+10,4.,RED if risk==2 else O)
	load_tag(363 if active else 576,y-40,effort)
	targets(734,y+9,choice)
	rect(827,y+17,1,68,M)
	key_icon(853,y+29,"left",verb,L if not exhausted or active else O)
	key_icon(853,y+71,"right","归架",B)
	if active:
		panel(520,y-40,240,36,D,7)
		symbol("clock" if pending else "pair",546,y-22,22,A if pending else L)
		txt(568,y-16,g.book.EX[g.active_move][0]+("  ×%02d"%reps if reps else ""),16,W)
		var length=227*g.action
		if length>1.:panel(522,y-6,length,3,A if g.hit else L,1)
func fixed_strip(st):
	var active=g.train>=0
	var move=g.routine(st)
	var kg=st.kg
	var action="停止" if active else ("开练" if g.book.energy>=g.book.cost() else "去吃饭")
	if move in g.book.ADJUSTABLE:
		var changing=g.iron.busy(st)
		var effort=g.effort_now if active and not changing and not g.effort_now.is_empty() else g.effort_for(move,st.goal,g.power)
		var count=int((st.goal-20)/20) if st.bar else int(st.goal/5)
		var shade=[L,WARM,RED][effort.grade]
		if action=="开练" and effort.grade==2:action="试举"
		panel(321,598,640,99,D,14)
		panel(321,598,12,99,A,10)
		targets(367,606,move)
		ink(450,643,g.book.EX[move][0],21,W)
		symbol("energy",460,668,20,L)
		txt(471,674,"−%d"%g.book.cost(),15,L)
		if active:txt(515,674,"×%02d"%(g.combo+int(g.hit)),16,A)
		symbol("wheel",588,646,31,W,A)
		panel(615,613,104,69,shade,8)
		txt(666,645,"%d kg"%st.goal,23,NAVY,true)
		var steps=st.max_kg/st.increment
		for j in steps:
			var col=NAVY if j<st.goal/st.increment else "00000033"
			rect(624+j*(84./steps),662,84./steps-1.7,8,col)
		load_tag(733,611,effort)
		if changing:
			symbol("clock",751,665,21,A)
			txt(772,671,"下一次" if st.swap<0. else ("换片中" if st.bar else "换销中"),16,A)
		else:
			txt(794,672,("每侧 %d 片"%count if st.bar else "%d 层"%count),16,W,true)
		key_icon(886,646,"left",action,L)
		if active and g.action>.01:panel(333,598,610*g.action,4,shade,2)
		return
	panel(422,598,441,99,D,14)
	panel(422,598,12,99,A,10)
	targets(471,606,move)
	ink(566,643,g.book.EX[move][0],21,W)
	if active:
		symbol("pair",579,668,22,A)
		txt(601,674,"×%02d"%(g.combo+int(g.hit)) if g.hit or g.combo else "…",17,W)
	elif kg:
		txt(568,675,"%d kg"%kg,16,B)
	symbol("energy",660,669,20,L)
	txt(672,675,"−%d"%g.book.cost(),15,L)
	key_icon(747,646,"left",action,L)
	if active and g.action>.01:panel(435,598,409*g.action,4,L,2)
func log_icon(x,y,j,hot):
	var fg=NAVY if hot else W
	var accent="167366" if hot else A
	var beat=.5-.5*cos(g.t*4.2) if hot else .63
	var bend=8.*beat if j==2 else 0.
	var high=[9.-10.*beat,-2.-11.*beat,-3.+bend][j]
	draw_set_transform(Vector2(x,y),0,Vector2.ONE)
	circ(0,-6.+bend,5.,fg)
	roundline(Vector2(0,bend),Vector2(0,10.+bend),6.,fg)
	for s in [-1,1]:
		stroke([0,bend,8*s,(7.+bend if j!=1 else high*.3),11*s,high],fg,3.3)
		stroke([0,10.+bend,s*(5.+bend*.51),16.+bend*.47,s*8,23],fg,3.7)
	roundline(Vector2(-17,high),Vector2(17,high-3),4.5,accent)
	circ(19,high-4,7.,accent)
	circ(21,high-9,4.5,accent)
	draw_set_transform(Vector2.ZERO)

func tree_strip(active):
	var choice=g.book.tree_move
	var pending=active and g.active_move!=choice
	var info=g.effort_now if active and not pending and not g.effort_now.is_empty() else g.effort_for(choice,0,g.power)
	panel(342,598,598,99,D,14)
	panel(342,598,11,99,A,10)
	symbol("tree",385,632,34,A,W)
	if active:txt(385,674,"×%02d"%(g.combo+int(g.hit)),17,L,true)
	elif g.spot>=0:txt(385,674,"×1.5",16,L,true)
	symbol("wheel",427,647,30,W,A)
	for j in 3:
		var hot=choice==g.book.TREES[j]
		var x=455+j*75
		var y=604 if hot else 610
		panel(x,y,72,78,L if hot else M,7)
		log_icon(x+34,y+25,j,hot)
		txt(x+35,y+68,g.book.EX[g.book.TREES[j]][0],15,NAVY if hot else W,true)
		if active and g.active_move==g.book.TREES[j]:panel(x,y+77,70,4,A,2)
	targets(710,606,choice)
	key_icon(827,631,"left","停止" if active else "开练",L)
	if pending:symbol("clock",905,631,20,A)
	load_tag(799,651,info)
	if active and g.action>.01:panel(354,598,571*g.action,4,L,2)

func gain_pop(k):
	if g.popup_t<=0:return
	var b=g.book
	if k>=0 and (g.WORK.has(k) or g.active_move in b.TREES) and g.last_gain_group>=0:
		var group=g.last_gain_group
		var anchor=Vector2(921,371)
		var on_left=k in [11,12,13] and g.view_mode==2
		if not g.fp:
			var a=g.cam.unproject_position(g.muscles[group*2].global_position)
			var c=g.cam.unproject_position(g.muscles[group*2+1].global_position)
			anchor=a if (a.x<c.x if on_left else a.x>c.x) else c
		elif group in [0,1,2,3,4,5]:
			anchor=g.cam.unproject_position(g.hands["GloveR"].global_position)
		anchor.x=clampf(anchor.x,420,1020)
		anchor.y=clampf(anchor.y,196,529)
		var offset=Vector2(-216 if on_left else 72,-28.-(.52-g.popup_t)*99.)
		var p=anchor+offset
		var w=151.
		var color=RED if g.last_gain_value>.01 else WARM
		# A short leader follows the muscle, even as the camera or the arm moves.
		var line_end=p+Vector2(132 if on_left else 0,0)
		draw_line(anchor,line_end,Color(D),4,true)
		draw_line(anchor,line_end,Color(color),2,true)
		draw_circle(anchor,5.,Color(color))
		panel(p.x-13,p.y-22,w,42,D,8)
		panel(p.x-14,p.y-22,10,42,color,6)
		txt(p.x+6,p.y+5,b.GROUPS[group],15,W)
		ink(p.x+94,p.y+7,"+%.1f"%g.last_gain_value if g.last_gain_value>.01 else "满",20,L,true)
		if g.popup.begins_with("+") and not "次" in g.popup:
			symbol("strength",p.x+47,p.y-42,26,L,O)
			ink(p.x+66,p.y-34,g.popup,24,W)
		return
	var y=360-(.63-g.popup_t)*99
	if k<0 and g.last_gain_group>=0 and g.popup_t<.53:return
	var pts=[]
	for j in 26:
		var scale=1. if j%2==0 else .78
		pts.append(Vector2(1091,y+4)+Vector2(cos(j*PI/13.)*135,sin(j*PI/13.)*60)*scale)
	poly(pts,"071932e7")
	ink(1090,y+10,("力量  "+g.popup if g.popup.begins_with("+") else g.popup),26,L,true)
	if g.impact>.23 and k in [2,6,22] and g.combo%3==0:ink(306,229,"砰！" if k!=22 else "起！",49,WARM,true)

func manual():
	pause_card(170,51,940,604)
	ink(246,122,"游戏设置",39,W)
	panel(240,151,488,52,SLATE,6)
	var muted=g.mute or g.volume_step==0
	var col=B if muted else A
	if over(245,153,114,48):panel(245,153,114,48,"275777",5)
	symbol("silent" if muted else "sound",278,177,28,W,col)
	txt(308,183,"静音" if muted else "音量",18,col)
	for i in 10:
		var on=i<g.volume_step and not muted
		var x=SETTINGS_BAR.position.x+i*26
		panel(x,165,23,24,L if over(x,155,26,44) else col if on else "35516d",5)
	txt(678,183,"%d%%"%(0 if muted else g.volume_step*10),18,W,true)
	var full=DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
	button(752,153,278,48,"全屏显示     "+("开" if full else "关"),A,18)
	panel(242,233,790,3,SKY,1)
	panel(244,217,110,34,SKY,6)
	txt(299,240,"按键帮助",17,NAVY,true)
	var rows=[
		["WASD","移动    Shift 跑    空格跳","中键 / V","切换三种视角"],
		["左键 / E","交互、拿起、开练或停止","右键","归架、退单、取消或返回"],
		["滚轮","换重量、配重或动作","举树时滚轮","切换三种姿势"],
		["B / T","体型档案、训练图鉴","Tab / G","地图、主线引路"],
		["开车时","W 加速  S 刹车或倒车","A / D","转向    左键切自动驾驶"],
		["F","展开或收起动作栏","Esc / F11","菜单、全屏切换"]]
	for i in rows.size():
		var y=271+i*47
		if i%2==0:panel(242,y,792,43,"0f2849",5)
		for j in 2:
			var x=256+j*397
			txt(x,y+28,rows[i][j*2],16,A)
			txt(x+113,y+28,rows[i][1+j*2],16,W)
	pause_return()
func pin(p,word,c):
	var pt=g.cam.unproject_position(p)
	if g.cam.is_position_behind(p):
		pt.x=83 if pt.x>640 else 1197
		pt.y=319
	pt.x=clampf(pt.x,83,1197)
	pt.y=clampf(pt.y,169,420)
	diamond(pt.x,pt.y,17,D)
	diamond(pt.x,pt.y,13,c)
	diamond(pt.x,pt.y,5,D)
	panel(pt.x-70,pt.y+18,140,30,D,6)
	txt(pt.x,pt.y+40,word,16,W,true)
func play():
	var b=g.book
	var k=g.train
	if k<0 and not g.auto_walk and g.freight<0 and g.carried.is_empty() and g.collapse<0:
		# Discoverable shortcuts without another instructions panel.
		panel(19,655,232,42,D,8)
		for j in 3:
			var x=43+j*77
			symbol(["map","book","path"][j],x,676,22,A if j<2 else L,W)
			txt(x+18,682,["Tab","T","G"][j],16,W)
			if j<2:rect(x+51,666,1,20,"425979")
	var st=g.engaged if k>=0 else g.nearby
	if st.is_empty() and not g.carried.is_empty() and k<0:st=g.carried
	var outdoor=g.near_id==g.stage and g.stage>=3
	if g.chatter!=null and g.desk<0 and g.freight<0 and k<0 and not g.auto_walk:
		var npc=g.chatter
		var point=npc[0].item.position+Vector3.UP*2.14
		if not g.cam.is_position_behind(point):
			var pt=g.cam.unproject_position(point)
			if within(pt,124,179,1032,296):
				var remarks=["朋友，举我试试！","我自带配重！","你这袖子还好吗？","腿没来上班吗？","你家门还好吗？","不许举我的早餐！"]
				var line=remarks[npc[4]%3] if g.power<45 else remarks[2+npc[4]%4]
				if g.size>2.:line="楼上的，慢点走！"
				panel(pt.x-100,pt.y-36,200,43,"020817",6)
				panel(pt.x-98,pt.y-39,196,42,W,7)
				poly([pt,pt+Vector2(8,14),pt+Vector2(13,-4)],W)
				txt(pt.x,pt.y-10,line,17,NAVY,true)
	if g.freight>=0:
		freight_strip()
	elif g.auto_walk:
		cue(g.nav_title if g.destination>=0 else g.NAMES[g.stage],"path",A)
	elif k==4 or (k==22 and g.grab.kind==4):tree_strip(true)
	elif k==22:cue(g.grab.label+"  × %02d"%(g.combo+1),"left",L,"back")
	elif g.desk>=0 and k<0:cue(g.SERVICES[g.desk],"left",L,["food","lab","motor","pizza"][g.desk])
	elif not g.hot_object.is_empty() and k<0:
		var obj=g.hot_object
		if obj.kind==4 and g.power>=obj.need:tree_strip(false)
		elif g.power>=obj.need:cue("举起"+obj.label)
		else:cue(obj.label+"  %d / %d"%[g.power,obj.need],"lock",WARM,"strength")
	elif g.collapse>=0 and g.collapse<2.6:pass
	elif k>=0 and not g.WORK.has(k):cue(g.NAMES[k]+"  ×%02d"%(g.combo+1),"left",L,"pause")
	elif outdoor and g.stage==4:tree_strip(false)
	elif outdoor:cue(g.NAMES[g.stage]+("  ×1.5" if g.spot>=0 else ""))
	elif not g.carried.is_empty():movement_strip(g.context_kind())
	elif not st.is_empty():
		if st.k==0:rack_strip(st)
		elif st.k==18:cue("去拿哑铃","left",A,"path")
		else:fixed_strip(st)
	elif g.inspect:cue("转身","camera",A)
	if g.receipt>0:
		show_receipt()
	if k<0 and g.freight<0 and not g.auto_walk and g.desk<0 and not g.inspect and not outdoor and st.is_empty() and g.hot_object.is_empty():
		var aim=g.entry_goal()
		var inside=g.pos.z> -11.89 and absf(g.pos.x)<13 and g.pos.z<12.
		if g.stage>=3:
			if g.collapse<0 or g.collapse>=2.6:
				if inside:pin(Vector3(0,2.5,-11.85),"出口",L)
				else:
					var target=g.target
					target.y=[0,0,0,2.13,4.48,14.,39.,7.][g.stage]
					pin(target,"%d m"%roundi(g.pos.distance_to(g.target)),L)
		elif aim>=100:
			var stop=aim-100
			if inside:pin(Vector3(0,2.3,-11.85),"出口",A)
			else:pin(g.STOPS[stop]+Vector3.UP*2.1,g.SERVICES[stop],WARM)
		elif not inside:pin(Vector3(0,2.2,-11.85),"回馆训练",A)
	gain_pop(k)
func _draw():
	if not g or not g.font:return
	if g.page!="":
		if g.page in ["intro","body"]:dossier()
		elif g.page=="guide":guide_view()
		elif g.page=="city":city_view()
		else:storefront()
		return
	if g.hud_on and not g.paused:
		if g.state not in ["blast","fly","rise"]:stats()
		if g.state=="town":play()
		elif g.state=="rise":
			for i in 22:
				var a=Vector2(cos(i*TAU/22.),sin(i*TAU/22.))
				var v=Vector2(a.x*730.,a.y*426.)
				var origin=Vector2(640,360)
				var fin=origin+v
				poly([fin+a.orthogonal()*5.,fin-a.orthogonal()*5.,origin+v*(.69+.16*sin(g.flight*9.+i*3.4))],"fff3e1ae")
			ink(640,115,"自重训练，完成一次！",45,L,true)
			ink(640,626,"有人看见我的地板了吗？",23,W,true)
		elif g.state=="orbit":
			panel(427,568,426,84)
			symbol("left",477,604,34,W,L)
			ink(639,611,"按住 · 连击" if g.cracked<6 else ("松手出拳！" if g.charge>=1. else ("先松手" if g.holdoff else "按住 · 蓄力")),23,L,true)
			if g.cracked<6:
				for i in 6:panel(462+59*i,629,56,8,O if i<g.cracked else M,3)
			else:
				rect(462,629,356,8,M)
				if g.charge>0:rect(462,629,356*g.charge,8,L)
		elif g.state=="moon":
			panel(342,531,596,118)
			txt(640,578,"好像真的练过头了！",31,L,true)
			symbol("pair",425,613,26,A,A)
			txt(453,620,"× %d"%g.total,18,W)
			symbol("clock",566,613,24,A)
			txt(593,620,"%02d : %02d"%[int(g.clock/60),int(g.clock)%60],18,W)
			key_icon(737,613,"left","选强化",L)
		elif g.state=="fly":
			panel(458,569,364,54)
			txt(640,604,"月球   /   %s km"%int(maxf(0,384400*(1.-g.flight/5.8))),24,L,true)
	if g.flash>0:draw_rect(Rect2(0,0,1280,720),Color(1.,.89,.59,g.flash))
	if g.paused:draw_pause()
	if g.reward:
		rect(0,0,1280,720,"040c1ced")
		txt(640,167,"月球奖赏   /   永久强化",36,L,true)
		txt(640,213,"新一轮  ·  二选一",18,W,true)
		for i in 2:
			var x=457+i*366
			var rank=g.power_rank if i==0 else g.speed_rank
			panel(x-171,261,342,214,M,15)
			badge(x,304,str(i+1))
			txt(x,364,"爆发力量" if i==0 else "快速恢复",27,W,true)
			txt(x,402,"每次力量收益 +20%" if i==0 else "每次训练耗时 -12%",19,A,true)
			txt(x,445,"已满级" if rank>=3 else "%d 级   →   %d 级"%[rank,rank+1],20,Y,true)
		txt(640,548,"已全部强化，点击此处再来一轮" if g.power_rank+g.speed_rank==6 else "点击强化卡开始下一轮    /    点击此处返回月面",21,L,true)

func dots(x,y,cols,rows,space,c):
	for j in int(rows):
		for i in int(cols):
			draw_circle(Vector2(x+i*space+(j%2)*space*.5,y+j*space),space*.29*(1.-j/float(rows)),Color(c))
func ink(x,y,value,f=32,c=W,center=false):
	var px=x
	if center:px-=heavy.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,f).x*.5
	var pt=Vector2(round(px),round(y))
	draw_string_outline(heavy,pt+Vector2(1,3),value,HORIZONTAL_ALIGNMENT_LEFT,-1,f,6,Color("020914"))
	draw_string_outline(heavy,pt,value,HORIZONTAL_ALIGNMENT_LEFT,-1,f,4,Color("020914"))
	draw_string(heavy,pt,value,HORIZONTAL_ALIGNMENT_LEFT,-1,f,Color(c))
func mask(title,sub):
	rect(0,0,1280,720,"030c20c9")
	panel(26,44,1226,639,"030a17",43)
	panel(32,39,1218,632,SKY,43)
	panel(39,42,1207,626,"081934",42)
	dots(88,56,69,9,9,"10335a")
	for i in 3:panel(1049+i*26,45,48,76,L,32)
	panel(78,124,1029,5,SKY,3)
	ink(94,106,title,41)
	txt(451,101,sub,20,A)
	close_x()
func nickname():
	var b=g.book
	if b.levels.max()<5:return "刚办卡，还没跑路"
	if b.levels.max()>=b.ceiling()-.01:return "这块肌肉住满了！"
	var key=b.best_group()
	return ["门框克星","衣架成精","背后有山","袖子申请工伤","三头六臂缺四臂","开罐器本人","胸有成竹","胸肌先到家","没脖子俱乐部","背包放不下了","背后有靠山","腹肌分房了","转体发电机","钢板腰","凳子压力很大","裤兜在求救","裤腿申请扩建","一蹬就起飞","双腿不合群","楼梯终结者"][key]
func cover():
	rect(0,0,1280,720,NAVY)
	draw_texture_rect_region(ART,Rect2(0,0,723,720),Rect2(0,71,839,870))
	panel(616,-5,799,733,"050b18",99)
	panel(625,-5,789,733,SKY,99)
	panel(633,-5,789,733,"081932",99)
	dots(752,13,58,29,9,"123661")
	panel(663,116,644,51,"07519a",24)
	panel(685,279,587,10,L,7)
	panel(714,275,409,22,L,10)
	ink(743,139,"我好像",78,W)
	ink(721,251,"练过头了",102,L)
	ink(1158,256,"!",119,O)
	ink(720,351,"练哪儿，大哪儿。",31,W)
	for i in 3:
		var x=722+i*168
		panel(x,389,157,87,"123458",9)
		symbol(["scale","pair","truck"][i],x+33,432,34,A,L)
		ink(x+95,440,["138 kg","%d 招"%g.book.ROUTINES.size(),"5 单"][i],22,W,true)
	panel(686,535,520,93,"010919",14)
	panel(682,529,520,91,W if over(682,529,520,91) else L,14)
	bolt(740,575,38,NAVY)
	txt(947,588,"开练      →",33,NAVY,true)
	for i in 3:
		key_icon(740+i*160,666,["left","right","middle"][i],["交互","菜单","视角"][i],W)
const ATLAS=preload("res://atlas.gd")
const ROUTE_BUTTON=Rect2(854,594,384,84)
var atlas
func city_open(show_map):
	if show_map:
		if not atlas:
			atlas=ATLAS.new()
			add_child(atlas)
		atlas.start_map(g)
	elif atlas:atlas.hide()
func city_card(i):
	return Rect2(854+i%2*195,174+(i/2)*96,189,87)
func city_anchor(id):
	if id==199:return ROUTE_BUTTON.get_center()
	if id>=200 and id<208:return city_card(id-200).get_center()
	if not atlas:return Vector2(-1,-1)
	return atlas.anchor(id)
func card_at(p):
	for i in 8:
		if city_card(i).has_point(p):return i
	return -1
func city_at(p):
	if ROUTE_BUTTON.has_point(p):return 199
	var idx=card_at(p)
	if idx>=0:return 200+idx
	return atlas.pin_at(p-atlas.position)
func city_event(e):
	var id=atlas.input_event(e)
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and not atlas.held:
		if not ATLAS.PAPER.has_point(e.position):id=city_at(e.position)
	if id<0:return
	if g.freight>=0:
		if id==199 or atlas.is_delivery(id):
			g.change_page("")
			g.ship_nav()
		return
	g.travel(id)
func city_view():
	rect(0,0,1280,720,"04132bf9")
	rect(0,0,1280,8,L)
	dots(18,9,47,10,8,"0e3459")
	symbol("map",70,61,46,L,A)
	ink(110,76,"望江镇",41,W)
	var mouse=get_local_mouse_position()
	var hint=card_at(mouse)
	atlas.update_preview(hint)
	atlas.marks.queue_redraw()
	for j in 3:
		var x=[303,484,654][j]
		symbol(["left","wheel","left"][j],x,60,28,W,A)
		txt(x+25,66,["点地标引路","滚轮缩放","拖动地图"][j],17,B)
	close_x()
	if not atlas.hover_title.is_empty():
		panel(814,40,210,43,L,8)
		txt(919,68,atlas.hover_title,17,NAVY,true)
	elif g.auto_walk:
		symbol("path",833,61,22,L)
		txt(859,68,"正在引路",17,L)
	else:
		symbol("path",833,61,22,"ff6850")
		txt(859,68,"你的位置",17,B)
	panel(1034,43,111,38,M,6)
	txt(1089,68,"Tab  关闭",16,A,true)
	rect(37,103,803,578,SKY)
	rect(39,105,799,574,NAVY)
	panel(852,105,386,58,"102c50",8)
	ink(877,144,"街头图鉴",25,W)
	txt(1138,142,"%d / %d"%[atlas.found.reduce(func(a,b):return a+b),g.lifts.size()],19,A,true)
	for i in 8:
		var r=city_card(i)
		var x=r.position.x
		var y=r.position.y
		var hot=i==hint and g.freight<0
		var known=atlas.found[i]>0
		var icon=["hydrant","seat","lamp","car","tree","tower","person","arena"][i]
		panel(x,y+4,189,87,"020b1c",8)
		panel(x,y,189,87,L if hot else "1c4969" if known else "163354",8)
		if not hot:panel(x+2,y+2,185,83,"123555" if known else "102948",7)
		var center=Vector2(x+43,y+42)
		circ(center.x,center.y,27,NAVY if known else "c7bb2d" if hot else "4c728f")
		symbol(icon,center.x,center.y,36,L if known else NAVY,A if known else NAVY)
		var fg=NAVY if hot else W if known else B
		if known:
			txt(x+80,y+36,g.TYPES[i],16,fg)
			txt(x+80,y+63,"%d / %d"%[atlas.found[i],atlas.counts[i]],15,NAVY if hot else A)
		else:
			txt(x+80,y+50,"0 / %d"%atlas.counts[i],17,fg)
		if g.freight<0 and (hot or not known):symbol("arrow",x+164,y+57 if known else y+43,16,NAVY if hot else "5f839f")
	var tip=("点剪影寻找目标" if atlas.found.has(0) else "点图标寻找目标") if hint<0 else "引路到最近的目标"
	if g.freight>=0:tip="配送途中，送达后可继续探索"
	txt(1046,576,tip,15,B,true)
	var main_label="主线引路"
	var goal=""
	if g.freight>=0:
		main_label="去驾驶室" if atlas.loading and g.waybill.get("failed",false) else "去车尾" if atlas.loading else "送货引路"
		goal=g.courier.title
	elif g.stage>=3:goal=g.NAMES[g.stage]
	else:
		var choice=g.entry_goal()
		goal=g.SERVICES[choice-100] if choice>=100 and choice<=103 else g.book.EX[g.book.recommend()][0]
	var color=W if ROUTE_BUTTON.has_point(mouse) else L
	panel(854,599,384,84,"030817")
	panel(854,594,384,84,color)
	symbol("path" if g.freight>=0 else "star",899,636,29,NAVY)
	txt(934,645,main_label,21,NAVY)
	txt(1120,643,goal,17,NAVY,true)
	symbol("arrow",1201,636,23,NAVY)
