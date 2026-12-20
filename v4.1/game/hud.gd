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
func button_at(p):
	if within(p,845,112,57,43):return 15
	if help_open:return 15
	if within(p,912,112,132,43):return 13
	if g.state=="town" and g.freight<0 and within(p,794,529,246,48):return 14
	for i in 8:
		if within(p,240+i%2*257,219+floori(i/2.)*76,242,61):return i
	if g.state=="town" and g.freight<0:
		for i in 5:
			if within(p,794,183+i*70,246,56):return 8+i
	return -1
func close_x():
	panel(1168,39,66,47,L if over(1168,39,66,47) else M)
	txt(1201,73,"×",30,NAVY if over(1168,39,66,47) else W,true)
func draw_pause():
	rect(0,0,1280,720,"030c1acb")
	panel(185,95,910,530,NAVY,24)
	panel(202,95,880,6,L,2)
	dots(725,101,26,7,5,"164466")
	ink(240,159,"我好像练过头了",39,L)
	txt(243,194,"第 %02d 轮    ·    %d 次训练    ·    %s"%[g.lap+1,g.total,"存档写入失败" if g.save_fail else "已自动存档"],16,B)
	button(845,112,57,43,"?" if not help_open else "×",A,23)
	if help_open:
		manual()
		return
	var items=["继续游戏","切换视角","正面展示","自动引路","前往哑铃架","声音   "+("关" if g.mute else "开"),"确认重新开始" if g.confirm>0 else ("登月强化" if g.passed else "重新开始"),"全屏 / 窗口"]
	for i in 8:button(240+i%2*257,219+floori(i/2.)*76,242,61,items[i],O if i==6 else L)
	if g.state=="town" and g.freight<0:
		txt(800,149,"快速导航",19,A)
		button(794,529,246,48,"举重地图   /   Tab",A,17)
		for i in 5:
			button(794,183+i*70,246,56,["体型档案   /   B","训练图鉴   /   T","前往食堂","前往药店","去街上接活"][i],[A,L,WARM,A,WARM][i])
	elif g.freight>=0:txt(827,275,"交货后可用导航",19,WARM)
	button(912,112,132,43,"保存退出",O,16)
	rect(244,535,500,2,M)
	txt(506,566,"本轮用餐 %d 次      ·      搬运 %d 趟      ·      购买强化 %d 次"%[g.book.meals,g.book.jobs,g.book.purchases],17,A,true)
	txt(640,601,"举车    ·    力量 56     +     吃饭 1 次     +     交货 1 次" if not g.lap else "永久强化     力量收益 +%d%%    /    训练耗时 −%d%%"%[g.power_rank*20,g.speed_rank*12],16,B,true)
func body_row(p):
	for i in 20:
		if within(p,542+335*(i/10),160+(i%10)*39,312,36):return i
	return -1
func dossier():
	var bk=g.book
	if g.page=="intro":
		cover()
		return
	rect(0,0,1280,11,L)
	panel(481,11,866,709,"081429f9",72)
	panel(40,52,215,39,L)
	txt(146,79,"BULK CLUB    /    4.1",16,NAVY,true)
	ink(43,129,nickname(),25,W)
	close_x()
	ink(560,87,"体型档案",34,W)
	txt(758,86,"%.1f kg   /   体脂 %.1f%%   /   脂肪 %.1f kg"%[bk.mass(),bk.fat_percent(),bk.fat],19,A)
	txt(559,129,"容量 %d     载重 %d kg     户外 %.2f m"%[bk.ceiling(),bk.mass_limit(),bk.HEIGHTS[bk.tall]],17,B)
	for i in 20:
		var x=542+335*(i/10)
		var y=160+i%10*39
		var lv=bk.levels[i]
		var c=[A,A,A,L,L,L,WARM,WARM,A,A,A,O,O,O,L,L,L,L,L,L][i]
		var hot=over(x,y,312,36)
		panel(x,y,312,35,M if hot else SLATE,4)
		txt(x+13,y+24,bk.GROUPS[i],16,W)
		rect(x+111,y+14,113,7,NAVY)
		rect(x+111,y+14,113*minf(1.,lv/bk.ceiling()),7,c)
		txt(x+265,y+24,"%.1f"%lv,15,c if lv>0 else B,true)
		if hot:txt(x+291,y+24,"›",21,W)
	var n=body_row(get_local_mouse_position())
	var rec=bk.recommend() if n<0 else bk.for_group(n)
	txt(553,591,("推荐   " if n<0 else "")+bk.EX[rec][0]+"    /    "+bk.names(bk.EX[rec][1]),18,L)
	button(545,615,295,62,"前往推荐器械")
	button(871,615,309,62,"返回游戏",A)
	button(61,626,178,50,"拖动旋转 / 转身",A,16)
	button(261,626,184,50,"返回当前体型" if g.baseline else "对比开局体型",L,16)
	panel(63,553,366,47,D)
	txt(244,584,"第一天    ·    138 kg    /    体脂 42.8%" if g.baseline else "已减脂 %.1f kg     /     增肌 %.1f kg"%[59.-bk.fat,bk.mass()-79.-bk.fat],17,L,true)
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
func guide_view():
	mask("训练图鉴","选动作  →  引路")
	var idx=guide_pick(get_local_mouse_position())
	if idx<0:idx=g.book.recommend()
	for i in 16:
		var n=g.book.ROUTINES[i] if i<15 else g.book.recommend()
		button(99+i%2*299,163+(i/2)*57,285,50,("推荐  " if i==15 else "")+g.book.EX[n][0],A if i<4 else WARM if i<8 else L,19)
	panel(723,159,446,454,"174266",16)
	dots(778,168,47,6,8,"265980")
	ink(944,216,g.book.EX[idx][0],30,L,true)
	anatomy(865,237,1.27,idx)
	txt(942,449,g.book.EX[idx][3],20,W,true)
	txt(943,497,"主练   "+g.book.names(g.book.EX[idx][1]),18,RED,true)
	txt(943,533,"辅助   "+g.book.names(g.book.EX[idx][2]),16,WARM,true)
	txt(943,574,"体力 −%d / 次"%g.book.cost(),19,A,true)
	for i in 3:
		symbol(["pair","bench","strength"][i],127+i*159,642,24,[A,WARM,L][i],[A,WARM,L][i])
		txt(152+i*159,648,["哑铃架","健身椅","器械"][i],16,B)
func offer_pick(p):
	if g.desk>=2:
		for i in 4:
			if within(p,125+(i%2)*539,444+(i/2)*73,468,60):return i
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
func commissions():
	var bk=g.book
	mask(g.SERVICES[g.desk],"")
	symbol("box",519,91,31,W,L)
	ink(546,101,"%d kg"%bk.mass_limit(),23,A)
	symbol("strength",737,91,30,L,O)
	ink(766,101,str(g.power),23,W)
	symbol("coin",907,91,31)
	ink(936,101,str(bk.money),23,W)
	for i in 2:
		var n=i+(2 if g.desk==2 else 0)
		var x=125+539*i
		var row=bk.JOBS[n]
		var info=g.offer(n,false)
		var car=g.offer(n,true)
		panel(x-9,159,495,447,"122f51")
		dots(x+39,164,50,7,8,"1d4469")
		symbol(["pizza","box","motor","truck"][n],x+58,224,65,W,WARM)
		ink(x+111,235,row[0],31,W)
		symbol("coin",x+347,224,31)
		ink(x+375,235,str(row[2]),29,L)
		panel(x+27,271,413,54,"0b1d37",7)
		txt(x+54,306,"%d × %d kg"%[row[3],row[4]],21,A)
		symbol("arrow",x+200,299,26,B)
		symbol("pin",x+264,297,26,WARM)
		txt(x+281,306,g.SERVICES[info.next],20,W)
		symbol("pair",x+59,361,25,A,A)
		txt(x+86,367,["腿脚","前臂 · 背","背部","全身"][n],17,W)
		symbol("strength",x+259,361,26,L,O)
		txt(x+288,367,"%d / %d"%[g.power,row[1]] if row[1] else "不限",17,W)
		symbol("person",x+59,402,24,W,L)
		txt(x+86,408,"%.1f m/s"%info.speed,17,B)
		symbol("truck",x+259,402,27,W,A)
		txt(x+288,408,"6.4 m/s" if n!=3 else "抛锚",17,B)
		for mode in 2:
			var offer=car if mode else info
			var y=444+mode*73
			var col=(A if mode else L) if offer.eligible else B
			var selected=over(x,y,468,60)
			button(x,y,468,60,"",col)
			var fg=NAVY if selected else col
			symbol(("truck" if mode else "person") if offer.eligible else "lock",x+47,y+30,27,fg,fg)
			txt(x+76,y+37,"租车" if mode else "徒手",19,fg)
			if offer.eligible:
				txt(x+186,y+37,"%d 趟"%offer.trips,18,fg)
				txt(x+298,y+37,"净赚  ¥%d"%offer.pay,19,fg)
			else:txt(x+194,y+37,("这次车是货" if mode else "需力量 %d · %d kg"%[row[1],row[4]]),17,fg)
	if g.notice!="":ink(640,647,g.notice,18,L,true)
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
			title=g.SERVICES[g.drop_at]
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
		var x=434+54*j
		var lift=5.+spring*4. if hot else 0.
		panel(x,y+13.-lift,53,46,L if hot else M,6)
		if hot:panel(x,y+62,47,4,L,2)
		txt(x+26,y+44-lift,str([5,8,12,16,20][j]),22 if hot else 18,NAVY if hot else B,true)
	txt(718,y+44,"kg",18,A)
	rect(757,y+16,2,42,M)
	key_icon(787,y+37,"left","拿起",L)
	if not g.returning_to.is_empty():
		symbol("bench",861,y+37,27,W,A)
func targets(x,y,move):
	var primary=g.book.EX[move][1]
	var short=["前肩","侧肩","后肩","二头","三头","前臂","上胸","胸部","斜方","背阔","中背","腹直","腹斜","腰背","臀部","侧臀","腿前","腿后","内收","小腿"]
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
		key_icon(735,665,"left",("停止" if active else ("去吃饭" if exhausted else "开练")),L if not exhausted or active else O)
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
	targets(734,y+9,choice)
	rect(827,y+17,1,68,M)
	key_icon(853,y+29,"left","停止" if active else ("去吃饭" if exhausted else "开练"),L if not exhausted or active else O)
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
func gain_pop(k):
	if g.popup_t<=0:return
	var b=g.book
	if k>=0 and g.WORK.has(k) and g.last_gain_group>=0:
		var group=g.last_gain_group
		var anchor=Vector2(921,371)
		if not g.fp:
			var a=g.cam.unproject_position(g.muscles[group*2].global_position)
			var c=g.cam.unproject_position(g.muscles[group*2+1].global_position)
			anchor=a if a.x>c.x else c
		elif group in [0,1,2,3,4,5]:
			anchor=g.cam.unproject_position(g.hands["GloveR"].global_position)
		anchor.x=clampf(anchor.x,420,1020)
		anchor.y=clampf(anchor.y,196,529)
		var offset=Vector2(72,-28.-(.52-g.popup_t)*99.)
		var p=anchor+offset
		var w=151.
		var color=RED if g.last_gain_value>.01 else WARM
		# A short leader follows the muscle, even as the camera or the arm moves.
		draw_line(anchor,p,Color(D),4,true)
		draw_line(anchor,p,Color(color),2,true)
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
	for j in 6:
		var y=248+54*j
		var icon=["left","wheel","right","middle","pin","strength"][j]
		symbol(icon,280,y,31,W,L)
		txt(319,y+6,["左键","滚轮","右键","按下滚轮","Tab / G","B / T / F"][j],18,A)
		txt(497,y+6,["拿哑铃、训练、停止、互动","架前选重量，手持选动作。空手离架切视角","归架、取消引路、退单。空手开菜单","切换第一和第三人称","小镇地图 / 主线引路","体型 / 图鉴 / 展开或收起动作栏"][j],18,W)
	txt(640,593,"WASD  移动    ·    Shift  跑    ·    空格  跳    ·    Esc  菜单",18,B,true)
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
		pin(g.STOPS[g.drop_at]+Vector3.UP*1.6,g.SERVICES[g.drop_at],WARM)
		panel(410,624,460,61,D)
		symbol("truck" if g.waybill.rent else "box",447,654,28,A,WARM)
		ink(473,662,"取货" if g.waybill.back else b.JOBS[g.freight][0],19,W)
		symbol("coin",580,654,24)
		txt(598,662,"+"+str(g.waybill.pay),19,L)
		if not g.auto_walk:key_icon(687,653,"left","自动",L)
		else:symbol("path",709,653,27,A)
		key_icon(778,653,"right","退单",B)
	elif g.auto_walk:
		cue(g.nav_title if g.destination>=0 else g.NAMES[g.stage],"path",A)
	elif k==22:cue(g.grab.label+"  × %02d"%(g.combo+1),"left",L,"back")
	elif g.desk>=0 and k<0:cue(g.SERVICES[g.desk],"left",L,["food","lab","motor","pizza"][g.desk])
	elif not g.hot_object.is_empty() and k<0:
		var obj=g.hot_object
		if g.power>=obj.need:cue("举起"+obj.label)
		else:cue(obj.label+"  %d / %d"%[g.power,obj.need],"lock",WARM,"strength")
	elif g.collapse>=0 and g.collapse<2.6:pass
	elif k>=0 and not g.WORK.has(k):cue(g.NAMES[k]+"  ×%02d"%(g.combo+1),"left",L,"pause")
	elif outdoor:cue(g.NAMES[g.stage]+("  ×1.5" if g.spot>=0 else ""))
	elif not g.carried.is_empty():movement_strip(g.context_kind())
	elif not st.is_empty():
		if st.k==0:rack_strip(st)
		elif st.k==18:cue("去拿哑铃","left",A,"path")
		else:fixed_strip(st)
	elif g.inspect:cue("转身","camera",A)
	if g.receipt>0:
		panel(466,74,362,41,D)
		symbol("clock",495,94,25,A)
		txt(654,100,g.last_earn,18,A,true)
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
	if g.hud_on:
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
		ink(x+95,440,["138 kg","15 招","4 单"][i],22,W,true)
	panel(686,535,520,93,"010919",14)
	panel(682,529,520,91,W if over(682,529,520,91) else L,14)
	bolt(740,575,38,NAVY)
	txt(947,588,"开练      →",33,NAVY,true)
	for i in 3:
		key_icon(740+i*160,666,["left","right","middle"][i],["交互","菜单","视角"][i],W)
func city_at(p):
	for i in 8:
		if within(p,101+i%4*271,175+(i/4)*112,253,98):g.travel(200+i)
	for j in 4:
		if within(p,101+j*271,447,253,68):g.travel(100+j)
	if within(p,253,551,776,64):g.travel(199)
func city_view():
	mask("万物皆可举","力量 %d     收藏 %d / 565"%[g.power,g.book.lifted.size()])
	for i in 8:
		var x=101+i%4*271
		var y=175+(i/4)*112
		var c=L if g.power>=g.NEEDS[i] else B
		panel(x,y,253,98,"265282" if over(x,y,253,98) else "123457")
		symbol(["hydrant","bench","lamp","truck","tree","tower","person","gym"][i],x+43,y+49,46,c,A if c==L else B)
		ink(x+82,y+42,g.TYPES[i],22,W)
		symbol("strength" if c==L else "lock",x+95,y+71,20,c)
		txt(x+114,y+77,"%d"%g.NEEDS[i],17,c)
		symbol("arrow",x+212,y+68,23,A if c==L else B)
	for j in 4:button(101+271*j,447,253,68,g.SERVICES[j],A if j<2 else WARM)
	txt(108,432,"镇上店铺",18,B)
	button(253,551,776,64,"前往主线目标    →    "+(g.NAMES[g.stage] if g.stage>=3 else "小镇训练"),L,22)
