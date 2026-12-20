extends Control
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
	txt(640,601,"街头举车条件   /   力量 56、吃过一餐、交过一单货。用自动引路找目标。" if not g.lap else "永久强化     力量收益 +%d%%    /    训练耗时 −%d%%"%[g.power_rank*20,g.speed_rank*12],16,B,true)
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
	txt(146,79,"BULK CLUB    /    04",16,NAVY,true)
	ink(43,129,nickname(),25,W)
	close_x()
	ink(560,87,"体型档案",34,W)
	txt(758,86,"%.1f kg   /   体脂 %.1f%%   /   脂肪 %.1f kg"%[bk.mass(),bk.fat_percent(),bk.fat],19,A)
	txt(559,129,"单组容量 %d   ·   载重 %d kg   ·   户外 %.2f m     /    点击肌群去练"%[bk.ceiling(),bk.mass_limit(),bk.HEIGHTS[bk.tall]],17,B)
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
	txt(553,591,("推荐补练    " if n<0 else "对应器械    ")+bk.EX[rec][0]+"    /    "+bk.names(bk.EX[rec][1]),18,L)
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
	mask("训练图鉴","点动作就带路    /    到达后点左键")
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
	txt(116,649,"蓝色  哑铃架       橙色  可调健身椅       黄色  专项器械",17,B)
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
	mask(g.SERVICES[g.desk],"体力 %d   /   ¥ %d   /   当前载重 %d kg"%[bk.energy,bk.money,bk.mass_limit()])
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
		txt(mid,407,("户外 %.2f 米"%bk.HEIGHTS[mini(4,bk.tall+1)] if n==7 else item[1]),16,accent,true)
		txt(mid,439,item[2],14,B,true)
		var call="免费领取" if n==0 else "¥ %d   %s"%[bk.price(n),"用餐" if n<4 else "购买"]
		if n in [4,5,6] and bk.effects[n]>0:call="还剩 %d 次"%bk.effects[n]
		if n==7 and bk.tall==4:call="已到云端"
		panel(x+12,469,stride-36,55,L if hot else accent,7)
		txt(mid,505,call,18,NAVY,true)
	txt(640,602,g.notice if g.notice!="" else ["新餐会替换上一餐的效果。没钱也能来吃例餐。","游戏虚构道具  ·  买完自动生效，长高和围度保留到本轮结束。"][g.desk],18,L,true)
	txt(640,641,"右键返回街道",15,B,true)
func commissions():
	var bk=g.book
	mask(g.SERVICES[g.desk],"可搬 %d kg     现金 ¥%d     已赚 ¥%d"%[bk.mass_limit(),bk.money,bk.earnings])
	for i in 2:
		var n=i+(2 if g.desk==2 else 0)
		var x=125+539*i
		var row=bk.JOBS[n]
		var info=g.offer(n,false)
		var car=g.offer(n,true)
		panel(x-9,159,495,447,"122f51")
		dots(x+39,164,50,7,8,"1d4469")
		ink(x+19,225,row[0],32,W)
		ink(x+331,225,"¥ "+str(row[2]),31,L)
		txt(x+20,270,"%d 件 × %d kg    →   "%[row[3],row[4]]+g.SERVICES[info.next],21,A)
		txt(x+20,316,["腿脚训练  /  上面那层芝士还在拉丝","前臂和背  /  分趟搬，练强后一趟搞定","背部训练  /  老板说零件自己会走了","全身训练  /  车坏了，把车一起送去"][n],17,W)
		txt(x+20,363,"徒手 %.1f 米/秒    ·    货车 6.4 米/秒"%info.speed,17,B)
		txt(x+20,397,"力量需求 %d    ·    租车扣 ¥%d    ·    完单结算"%[row[1],car.cost] if n!=3 else "要求力量 95，载重 330 kg     含拖车费",16,B)
		button(x,444,468,60,("自己搬  /  %d 趟  ·  净赚 ¥%d"%[info.trips,info.pay]) if info.eligible else "徒手条件不足",L if info.eligible else B,20)
		button(x,517,468,60,"老爷车  /  1 趟  ·  净赚 ¥%d"%car.pay if n!=3 else "车已抛锚",A if n!=3 else B,20)
	txt(640,647,g.notice if g.notice!="" else "可自己控制方向，或点左键自动跑单    ·    空体力也能接单",18,L,true)
func stats():
	var b=g.book
	energy()
	panel(16,81,426,41,D,9)
	txt(39,109,"力量 %d     %.1f kg     体脂 %.1f%%     %.2f m"%[g.power,b.mass(),b.fat_percent(),g.size*1.86],17,W)
	var row=0
	for j in range(1,7):
		if b.effects[j]>0:
			panel(24,132+30*row,164,27,D,5)
			txt(43,152+row*30,"%s   /   余 %d 次"%[b.SHORT[j],b.effects[j]],15,WARM if j==6 else A)
			row+=1
	var a=g.stage if g.state=="town" else (10 if g.passed else (9 if g.cracked>=6 else 8))
	var title="健身房   /   自由训练" if a<3 else (g.NAMES[a] if a<10 else "登月成功")
	var aim=g.entry_goal()
	if a<3 and aim>=100:title=["去食堂补体力","药店强化  ·  可选","出门搬运赚钱","出门搬运赚钱"][aim-100]
	if g.pos.z< -12. and g.size==1. and b.tall>0 and g.desk>=0:title="收身中  ·  户外 %.1f m"%b.HEIGHTS[b.tall]
	if g.freight>=0:title="送往"+g.SERVICES[g.drop_at]
	panel(917,20,343,104,D)
	panel(1238,20,23,104,O)
	txt(945,53,"今天练哪儿    /    第 %02d 轮"%(g.lap+1) if a<3 else "破星挑战   /   %02d"%(a-2),16,L)
	ink(939,89,title,22,W)
	if a<7:
		var goal=56 if a<3 else g.LIMIT[a+1]
		txt(1144,53,"%d / %d"%[g.power,goal],15,B)
		rect(945,103,268,5,M)
		rect(945,103,268*minf(1.,float(g.power)/goal),5,L)
	if g.message_t>0:
		panel(476,29,432,45,D)
		txt(692,59,g.message,17,L,true)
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
	var tip="WASD 移动    空格跳跃    滚轮切视角    右键菜单    B 体型    T 训练图鉴"
	var msg=""
	if g.pos.z< -12.:tip="Tab 举重地图    右键菜单    滚轮视角    B 体型    Shift 跑步"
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
		var bill=g.waybill
		msg=("老爷车" if bill.rent else "徒手搬运")+"  /  "+("返回取货" if bill.back else b.JOBS[g.freight][0])+"   ·   净赚 ¥%d"%bill.pay
		tip="左键自动跑单     WASD 自己走     右键取消     剩余 %d 件"%bill.qty
	elif g.auto_walk:
		msg="正在引路   /   "+(g.nav_title if g.destination>=0 else g.NAMES[g.stage])+"      ·      移动取消"
	elif k==22:
		msg=g.grab.label+"    × %02d    /    单击放回"%(g.combo+1)
	elif g.desk>=0 and k<0:
		msg="单击左键    /    "+["去食堂用餐","购买补剂或激素","车行接单","披萨店接单"][g.desk]
	elif not g.hot_object.is_empty() and k<0:
		var obj=g.hot_object
		msg=obj.label+("   /   左键举起" if g.power>=obj.need else "    /    需要 %d 力量"%obj.need)
	elif g.collapse>=0 and g.collapse<2.6:msg="高塔崩塌   /   力量极限"
	elif g.inspect:msg="移动退出展示    /    滚轮切视角"
	elif k>=0 and not g.WORK.has(k):msg=g.NAMES[k]+"    /    "+("侧街 ×1.5" if g.active_side>=0 else "连击 %02d"%(g.combo+1))+"    ·    单击停止"
	elif outdoor:msg="单击左键    /    "+g.NAMES[g.stage]+("  ×1.5" if g.spot>=0 else "")
	elif not st.is_empty():
		var r=g.routine(st)
		var ex=b.EX[r]
		panel(860,469,397,176,D,8)
		panel(862,469,11,176,A,5)
		anatomy(918,498,.865,r)
		txt(1069,510,"主练",15,RED)
		txt(1069,536,b.names(ex[1]),17,W)
		txt(1069,575,"辅助",15,WARM)
		for j in ex[2].size():
			txt(1069+82*(j%2),600+22*(j/2),b.GROUPS[ex[2][j]],15,W)
		panel(442,532,407,112,D)
		var title=ex[0]+("   %d kg"%st.kg if st.kg else "")
		if k<0 and st.k in [0,18]:title="哑铃架   /   自由训练" if st.k==0 else "可调健身椅"
		ink(640,575,title,25,W,true)
		var call="单击左键自动练    /    体力 −%d"%b.cost()
		if k<0 and st.k in [0,18]:call="单击左键    /    选重量和动作"
		if k>=0:call="自动训练   %02d 次    /    单击停止"%(g.combo+1)
		elif b.energy<b.cost():call="体力不足   /   右键菜单前往食堂"
		txt(640,615,call,18,L,true)
		if not g.carried.is_empty():tip="可边走边练     右键归架     中键菜单     B 体型     T 训练图鉴"
	elif g.stage<3:msg="靠近器械   /   右键可导航至食堂、药店、货站"
	else:msg="前往"+g.NAMES[g.stage]+"   /   右键可自动引路"
	if msg!="":
		panel(365,575,550,57,D)
		ink(640,612,msg,20,L,true)
	if g.receipt>0:ink(639,163,g.last_earn,24,A,true)
	if k<0 and g.freight<0 and not g.auto_walk and g.desk<0 and not g.inspect and not outdoor:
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
	if g.popup_t>0:
		var y=379-(.63-g.popup_t)*99
		var rep=k>=0 and g.WORK.has(k)
		var pts=[]
		for j in 26:
			var scale=1. if j%2==0 else .78
			pts.append(Vector2(1091,y+4)+Vector2(cos(j*PI/13.)*155,sin(j*PI/13.)*68)*scale)
		poly(pts,"071932e7")
		ink(1090,y+(-2 if rep else 10),("力量  "+g.popup if g.popup.begins_with("+") else g.popup),26,L,true)
		if rep:txt(1090,y+25,"%s  +%.1f"%[b.GROUPS[b.EX[g.active_move][1][0]],b.last_gain],17,W,true)
		if g.impact>.23 and k in [2,6,22] and g.combo%3==0:
			ink(306,229,"砰！" if k!=22 else "起！",49,WARM,true)
	if st.get("k",-1)==0 and g.carried.is_empty():tip="横移选重量    WASD 移动    空格跳跃    滚轮视角    右键导航    B 体型"
	if not g.carried.is_empty() and k<0:tip="右键归还哑铃    中键菜单    B 体型    T 训练图鉴"
	panel(321,662,638,38,D)
	txt(640,688,tip,16,W,true)
func _draw():
	if not g or not g.font:return
	if g.page!="":
		if g.page in ["intro","body"]:dossier()
		elif g.page=="guide":guide_view()
		elif g.page=="select":selection()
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
			panel(378,560,524,86)
			txt(640,597,"按住左键   /   轰击地球" if g.cracked<6 else ("松开左键   /   破星一拳" if g.charge>=1. else ("松开左键，再按住蓄力" if g.holdoff else "按住左键或 E 蓄力")),23,L,true)
			rect(414,615,452,9,M)
			rect(414,615,452*(g.cracked/6. if g.cracked<6 else g.charge),9,O if g.cracked<6 else L)
		elif g.state=="moon":
			panel(342,531,596,118)
			txt(640,578,"好像真的练过头了！",31,L,true)
			txt(640,619,"再按 R 确认重开" if g.confirm>0 else "%d 次训练   ·   %02d 分 %02d 秒    /    点击选强化    中键菜单"%[g.total,int(g.clock/60),int(g.clock)%60],18,W,true)
		elif g.state=="fly":
			panel(458,569,364,54)
			txt(640,604,"月球   /   %s km"%int(maxf(0,384400*(1.-g.flight/5.8))),24,L,true)
	if g.flash>0:draw_rect(Rect2(0,0,1280,720),Color(1.,.89,.59,g.flash))
	if g.paused:draw_pause()
	if g.reward:
		rect(0,0,1280,720,"040c1ced")
		txt(640,167,"月球奖赏   /   永久强化",36,L,true)
		txt(640,213,"选择一项带入下一轮，力量和身高重置。每项最多 3 级。",18,W,true)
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
	ink(720,351,"从 138 公斤开始，练哪儿大哪儿。",26,W)
	for i in 3:
		var x=722+i*168
		panel(x,389,157,87,"123458",9)
		txt(x+74,421,["独立肌群","馆内动作","小镇委托"][i],16,A,true)
		ink(x+74,460,["20 组","15 种","4 单"][i],26,W,true)
	panel(686,535,520,93,"010919",14)
	panel(682,529,520,91,W if over(682,529,520,91) else L,14)
	bolt(740,575,38,NAVY)
	txt(947,588,"先练一组试试     →",33,NAVY,true)
	txt(947,666,"左键交互    /    右键菜单    /    滚轮切视角",17,B,true)
func select_at(p):
	var list=g.book.BENCH if g.selected_st.k==18 else g.book.FREE
	for i in 5:
		if within(p,703+104*i,115,99,55):g.weight_idx=i
	for i in 4:
		if within(p,703+i%2*265,184+(i/2)*157,252,147):
			g.action_id=list[i]
			g.preview_t=0.
			g.sound("iron",-17.,1.48)
	if within(p,682,616,555,78):g.confirm_set()
func selection():
	var b=g.book
	var is_bench=g.selected_st.k==18
	var list=b.BENCH if is_bench else b.FREE
	var chosen=g.action_id
	var info=b.EX[chosen]
	panel(612,-8,790,747,"030819",76)
	panel(619,-8,783,747,SKY,76)
	panel(626,-8,777,747,"081b34",76)
	dots(715,11,60,15,9,"113d60")
	ink(729,78,"健身椅训练" if is_bench else "哑铃训练",49)
	panel(706,91,490,7,SKY,5)
	panel(874,87,187,14,L,11)
	close_x()
	for i in 5:
		var x=703+i*104
		var hot=i==g.weight_idx
		panel(x,115,99,55,L if hot else "3b668b",12)
		if not hot:panel(x+3,118,93,49,"174363" if over(x,115,99,55) else SLATE,11)
		txt(x+48,153,str([5,8,12,16,20][i])+(" kg" if i==4 else ""),23,NAVY if hot else W,true)
	for i in 4:
		var x=703+i%2*265
		var y=184+(i/2)*157
		var hot=chosen==list[i]
		var c=L if hot else (SKY if over(x,y,252,147) else "39668b")
		panel(x-4,y-4,261,158,"030810",5)
		panel(x,y,252,147,c,4)
		if not is_bench:
			var src=[Rect2(985,234,275,131),Rect2(1326,233,293,135),Rect2(939,456,287,138),Rect2(1287,455,291,138)][i]
			draw_texture_rect_region(ART,Rect2(x+6,y+6,240,112),src)
		else:pose_card(x+126,y+57,i)
		panel(x+3,y+102,246,42,"fff01bf6" if hot else "071932f6",3)
		txt(x+126,y+132,b.EX[list[i]][0],22,NAVY if hot else W,true)
	anatomy(729,500,.735,chosen)
	txt(868,534,"主练   "+b.names(info[1]),20,RED)
	txt(868,573,"辅助   "+b.names(info[2]),17,WARM)
	panel(686,625,554,74,"010819")
	panel(682,616,555,76,W if over(682,616,555,76) else L)
	txt(955,665,"开始自动训练      →" if b.energy>=b.cost() else "没体力了，去食堂   →",30,NAVY,true)
	energy()
	ink(311,599,info[3],23,W,true)
	panel(119,621,393,44,D)
	txt(314,651,"动作预览   /   每次消耗 %d 体力"%b.cost(),18,A,true)
func pose_card(x,y,i):
	rect(x-120,y-51,240,99,"174668")
	dots(x-117,y-48,29,7,8,"22587b")
	var a=Vector2(x-27,y+15)
	var head=a+Vector2(68,-4).rotated([0.,-.56,0.,-1.25][i])
	var end=head.lerp(a,.31)
	var hand=end+Vector2([-9,3,-53,16][i],[-43,-41,-19,-21][i])
	var skin=Color("ffae60")
	draw_line(a+Vector2(-26,10),a+Vector2(0,10),Color(O),9)
	draw_line(a+Vector2(0,10),head+Vector2(0,10),Color(O),9)
	draw_polyline(PackedVector2Array([a+Vector2(-26,30),a+Vector2(-10,10),a+Vector2(44,30)]),Color(B),5)
	draw_line(a,head,Color("11223c"),21)
	draw_line(a,head,Color("1989a0"),14)
	draw_circle(head,12,skin)
	draw_line(head+Vector2(-12,-6),head+Vector2(10,-8),Color(O),6)
	draw_polyline(PackedVector2Array([a,a+Vector2(-36,-1),a+Vector2(-48,28),a+Vector2(-62,28)]),Color(W),10)
	draw_circle(end,10,skin)
	draw_line(end,hand,skin,11)
	rect(hand.x-18,hand.y-3,36,6,B)
	for s in [-1,1]:
		rect(hand.x+s*14-6,hand.y-10,12,20,NAVY)
		rect(hand.x+s*14-2,hand.y-10,4,20,A)
func energy():
	panel(14,18,461,64,"010717",14)
	panel(12,14,459,64,"081a33f7",14)
	bolt(48,45,33,L)
	txt(77,55,"体力 "+str(g.book.energy),21,W)
	for i in 10:panel(172+i*14,33,14,24,A if i*10<g.book.energy else "27425a",6)
	draw_circle(Vector2(344,45),14,Color("fa9520"))
	draw_circle(Vector2(344,45),10,Color("ffde47"))
	txt(344,51,"¥",15,"be6c06",true)
	txt(366,54,str(g.book.money),19 if g.book.money<100000 else 15,W)
func city_at(p):
	for i in 8:
		if within(p,101+i%4*271,175+(i/4)*112,253,98):g.travel(200+i)
	for j in 4:
		if within(p,101+j*271,447,253,68):g.travel(100+j)
	if within(p,253,551,776,64):g.travel(199)
func city_view():
	mask("万物皆可举","力量 %d     举过 %d 个物件   /   点选自动带路"%[g.power,g.book.lifted.size()])
	for i in 8:
		var x=101+i%4*271
		var y=175+(i/4)*112
		var c=L if g.power>=g.NEEDS[i] else B
		panel(x,y,253,98,"265282" if over(x,y,253,98) else "123457")
		ink(x+23,y+42,g.TYPES[i],23,W)
		txt(x+25,y+77,"力量 %d  ·  "%g.NEEDS[i]+("举得动" if c==L else "再练练"),17,c)
	for j in 4:button(101+271*j,447,253,68,g.SERVICES[j],A if j<2 else WARM)
	txt(108,432,"镇上店铺     /     吃饭、购物、接委托",18,B)
	button(253,551,776,64,"前往主线目标    →    "+(g.NAMES[g.stage] if g.stage>=3 else "自由训练和小镇生活"),L,22)
	txt(638,654,"靠近后单击举起，再点一次放回。健身房请在外墙旁举。",16,W,true)
