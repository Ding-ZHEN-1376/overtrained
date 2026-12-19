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
	panel(x,y,w,h,c if hot else M,7)
	if not hot:panel(x,y,7,h,c,3)
	txt(x+w*.5,y+h*.5+s*.36,word,s,NAVY if hot else W,true)
func button_at(p):
	if within(p,912,112,132,43):return 13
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
	txt(245,159,"肌肉战争   /   破星 III",32,W)
	txt(243,194,"第 %02d 轮    ·    %d 次训练    ·    %s"%[g.lap+1,g.total,"存档写入失败" if g.save_fail else "已自动存档"],16,B)
	var items=["继续游戏","切换视角","正面展示","自动引路","切换街区" if g.stage in [3,4] else "街区路线 · 车和树","声音   "+("关" if g.mute else "开"),"确认重新开始" if g.confirm>0 else ("登月强化" if g.passed else "重新开始"),"全屏 / 窗口"]
	for i in 8:button(240+i%2*257,219+floori(i/2.)*76,242,61,items[i],O if i==6 else L)
	if g.state=="town" and g.freight<0:
		txt(800,149,"快速导航",19,A)
		for i in 5:
			button(794,183+i*70,246,56,["体型档案   /   B","训练图鉴   /   T","前往食堂","前往药店","去街上接活"][i],[A,L,WARM,A,WARM][i])
	elif g.freight>=0:txt(827,275,"交货后可用导航",19,WARM)
	button(912,112,132,43,"保存退出",O,16)
	rect(244,535,790,2,M)
	txt(640,566,"本轮用餐 %d 次      ·      搬运 %d 趟      ·      购买强化 %d 次"%[g.book.meals,g.book.jobs,g.book.purchases],17,A,true)
	txt(640,601,"单击左键开始或停止   ·   滚轮切换视角   ·   中键随时打开菜单" if not g.lap else "永久强化     力量收益 +%d%%    /    训练耗时 −%d%%"%[g.power_rank*20,g.speed_rank*12],16,B,true)
func body_row(p):
	for i in 20:
		if within(p,542+335*(i/10),160+(i%10)*39,312,36):return i
	return -1
func dossier():
	var bk=g.book
	var intro=g.page=="intro"
	rect(0,0,1280,11,L)
	panel(481,11,866,709,"081429f9",72)
	panel(40,52,215,39,L)
	txt(146,79,"BREAKWATER    /    03",16,NAVY,true)
	txt(49,129,"海 湾 力 量 俱 乐 部",17,W)
	if intro:
		txt(572,104,"CAREER    /    01       新的起点",19,A)
		txt(563,188,"肌肉战争",68,W)
		txt(885,186,"破星 III",42,L)
		txt(570,234,"从 138 公斤起步，练出自己的身形。",24,W)
		panel(566,273,620,99,SLATE)
		for i in 3:
			var x=597+i*200
			txt(x,307,["初始体重","体脂率","可训练肌群"][i],15,B)
			txt(x,350,["138.0 kg","42.8%","20 组"][i],29,[W,L,A][i])
		for i in 3:
			var y=423+i*48
			badge(592,y-6,str(i+1))
			txt(623,y,["靠近器械，点一下左键自动练，再点停止。","去食堂补体力，出门搬货赚钱，药店买强化。","力量达到 56，吃过饭、交过货，就能上街举车。"][i],19,W)
		panel(555,567,618,78,L if not over(555,567,618,78) else W)
		txt(860,618,"进入健身房       →",28,NAVY,true)
		txt(861,685,"滚轮切视角     /     右键导航     /     B 查看体型",16,B,true)
		return
	close_x()
	txt(566,88,"体型档案",36,W)
	txt(758,86,"%.1f kg   /   体脂 %.1f%%   /   脂肪 %.1f kg"%[bk.mass(),bk.fat_percent(),bk.fat],19,A)
	txt(564,129,"20 组独立成长    ·    点击任一部位，自动走向对应器械",17,B)
	for i in 20:
		var x=542+335*(i/10)
		var y=160+i%10*39
		var lv=bk.levels[i]
		var c=[A,A,A,L,L,L,WARM,WARM,A,A,A,O,O,O,L,L,L,L,L,L][i]
		var hot=over(x,y,312,36)
		panel(x,y,312,35,M if hot else SLATE,4)
		txt(x+13,y+24,bk.GROUPS[i],16,W)
		rect(x+111,y+14,113,7,NAVY)
		rect(x+111,y+14,113*bk.amount(i),7,c)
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
	for i in 12:
		if within(p,113+(i%2)*293,186+(i/2)*69,279,58):return g.book.ROUTINES[i] if i<11 else g.book.recommend()
	return -1
func guide_view():
	rect(0,0,1280,720,"071125cc")
	panel(54,57,1171,602,NAVY,21)
	close_x()
	txt(115,125,"训练图鉴",36,W)
	txt(332,123,"点击动作自动引路    /    到达后单击左键开始训练",18,B)
	var idx=guide_pick(get_local_mouse_position())
	if idx<0:idx=g.book.recommend()
	for i in 12:
		var n=g.book.ROUTINES[i] if i<11 else g.book.recommend()
		button(113+i%2*293,186+(i/2)*69,279,58,("推荐  /  " if i==11 else "")+g.book.EX[n][0],WARM if i==11 else L)
	panel(726,172,434,431,SLATE)
	txt(941,223,g.book.EX[idx][0],25,W,true)
	anatomy(877,244,1.14,idx)
	txt(942,448,g.book.EX[idx][3],18,W,true)
	txt(943,497,"主练   "+g.book.names(g.book.EX[idx][1]),18,RED,true)
	txt(943,533,"辅助   "+g.book.names(g.book.EX[idx][2]),16,WARM,true)
	txt(943,572,"体力消耗   %d / 次"%g.book.cost(),16,A,true)
	txt(124,628,"四个哑铃架动作不同，沿架横移可选重量。",17,B)
func offer_pick(p):
	var count=4 if g.desk==0 else 3
	for i in count:
		if within(p,96+i*(1088/count),206,1088/count-12,344):return i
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
	elif n<7:
		var w=[67,51,35][n-4]
		var c=[L,A,O][n-4]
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
	var job=g.desk>=2
	var count=4 if g.desk==0 else 3
	var accent=[WARM,A,WARM,WARM][g.desk]
	var head=["港湾食堂","能量药店","东货站","西货站"][g.desk]
	var caption=["选一份即刻用餐，新餐替换上一份餐食效果","购买后自动生效，不同强化可以同时使用","抱起货物，走到西货站的光圈交付","抱起货物，走到东货站的光圈交付"][g.desk]
	rect(0,0,1280,720,"040b17bd")
	panel(58,70,1167,590,NAVY,19)
	rect(81,70,976,6,accent)
	close_x()
	txt(104,141,head,36,W)
	txt(105,178,caption,17,B)
	txt(818,138,"体力 %d   /   力量 %d"%[bk.energy,g.power],19,A)
	txt(1036,141,"¥ %d"%bk.money,26,WARM)
	for j in count:
		var w=1088/count-12
		var x=96+j*(w+12)
		var mid=x+w*.5
		var idx=j+g.desk*4
		var item=bk.JOBS[j] if job else bk.MENU[idx]
		var locked=g.power<item[1] if job else (bk.money<item[3] or (g.desk==1 and bk.effects[idx]>0))
		var hot=over(x,206,w,344)
		panel(x,206,w,344,"23425b" if hot else SLATE,9)
		if hot:rect(x+12,206,w-19,4,accent)
		goods(mid,279,7+j if job else idx)
		txt(mid,375,item[0],23,W,true)
		txt(mid,409,("报酬   ¥ %d"%item[2]) if job else item[1],17,accent,true)
		txt(mid,444,("所需力量   %d"%item[1]) if job else item[2],15,B,true)
		var call="接下这单" if job else ("免费领取" if idx==0 else ("¥ %d   "%item[3])+("用餐" if g.desk==0 else "购买"))
		if locked:call="力量不足" if job else (("已生效   ·   还剩 %d 次"%bk.effects[idx]) if g.desk==1 and bk.effects[idx]>0 else "余额不足")
		panel(x+17,474,w-34,54,M if locked else (W if hot else accent),6)
		txt(mid,510,call,19,B if locked else NAVY,true)
	txt(640,596,g.notice if g.notice!="" else ["体力用完也可接货。街坊例餐始终免费。","全部效果仅为游戏设定。星核激素是虚构道具。","不消耗训练体力，交货时结算。","不消耗训练体力，交货时结算。"][g.desk],18,L if g.notice!="" else B,true)
	txt(640,632,"右键退出窗口",15,B,true)
func stats():
	var b=g.book
	var energy_color=L if b.energy>=b.cost() else O
	panel(19,20,356,104,D)
	panel(20,20,10,104,L,4)
	bolt(57,54,26,L)
	txt(80,47,"力量",15,B)
	txt(76,81,str(g.power),31,W)
	txt(159,47,"体力   %d"%b.energy,16,energy_color)
	rect(157,64,102,9,M)
	rect(157,64,b.energy*1.02,9,energy_color)
	txt(282,65,"¥%d"%b.money,21,WARM)
	if g.stage>=3 and (g.pos.z< -12. or g.state!="town"):
		txt(47,109,"街头训练免体力      ·      身高 %.2f m"%(g.size*1.86 if g.state=="town" else 42.),16,A)
	else:txt(47,109,"%.1f kg     体脂 %.1f%%    %.2f m"%[b.mass(),b.fat_percent(),g.size*1.86],17,A)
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
	if g.freight>=0:title="送往"+g.SERVICES[g.drop_at]
	panel(917,20,343,104,D)
	panel(1238,20,23,104,O)
	txt(945,53,"海湾计划   /   第 %02d 轮"%(g.lap+1) if a<3 else "破星挑战   /   %02d"%(a-2),16,L)
	txt(943,89,title,22,W)
	if a<7:
		var goal=56 if a<3 else g.LIMIT[a+1]
		txt(1144,53,"%d / %d"%[g.power,goal],15,B)
		rect(945,103,268,5,M)
		rect(945,103,268*minf(1.,float(g.power)/goal),5,L)
	if g.message_t>0:
		panel(391,29,504,45,D)
		txt(640,59,g.message,19,L,true)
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
	if g.freight>=0:
		pin(g.STOPS[g.drop_at]+Vector3.UP*1.6,g.SERVICES[g.drop_at],WARM)
		msg="走入光圈交货    /    报酬 ¥%d"%b.JOBS[g.freight][2]
		tip="W 前进      鼠标转向      右键取消搬运"
	elif g.auto_walk:
		msg="正在引路   /   "+(g.nav_title if g.destination>=0 else g.NAMES[g.stage])+"      ·      移动取消"
	elif g.desk>=0 and k<0:
		msg="单击左键    /    "+["去食堂用餐","购买补剂或激素","接搬运单","接搬运单"][g.desk]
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
		txt(640,575,ex[0]+("   %d kg"%st.kg if st.kg else ""),23,W,true)
		var call="单击左键自动练    /    体力 −%d"%b.cost()
		if k>=0:call="自动训练   %02d 次    /    单击停止"%(g.combo+1)
		elif b.energy<b.cost():call="体力不足   /   右键菜单前往食堂"
		txt(640,615,call,18,L,true)
		if not g.carried.is_empty():tip="可边走边练     右键归架     中键菜单     B 体型     T 训练图鉴"
	elif g.stage<3:msg="靠近器械   /   右键可导航至食堂、药店、货站"
	else:msg="前往"+g.NAMES[g.stage]+"   /   右键可自动引路"
	if msg!="":
		panel(365,575,550,57,D)
		txt(640,611,msg,20,L,true)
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
			if (inside and stop>=2) or (not inside and stop<2):pin(Vector3(0,2.3,-11.85),"出口" if inside else "回馆",A)
			else:pin(g.STOPS[stop]+Vector3.UP*2.1,g.SERVICES[stop],WARM)
		elif not inside:pin(Vector3(0,2.2,-11.85),"回馆训练",A)
	if g.popup_t>0:
		var y=379-(.63-g.popup_t)*99
		panel(967,y-36,253,76 if k>=0 and g.WORK.has(k) else 48,D)
		txt(997,y,"力量  "+g.popup,22,L)
		if k>=0 and g.WORK.has(k):txt(996,y+26,"%s  +%.1f"%[b.GROUPS[b.EX[g.active_move][1][0]],b.last_gain],16,W)
	if st.get("k",-1)==0 and g.carried.is_empty():tip="横移选重量    WASD 移动    空格跳跃    滚轮视角    右键导航    B 体型"
	if not g.carried.is_empty() and k<0:tip="右键归还哑铃    中键菜单    B 体型    T 训练图鉴"
	panel(321,662,638,38,D)
	txt(640,688,tip,16,W,true)
func _draw():
	if not g or not g.font:return
	if g.page!="":
		if g.page in ["intro","body"]:dossier()
		elif g.page=="guide":guide_view()
		else:storefront()
		return
	if g.hud_on:
		if g.state not in ["blast","fly","rise"]:stats()
		if g.state=="town":play()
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
