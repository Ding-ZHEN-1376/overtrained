extends RefCounted
# Shared keys for the guide, body meshes and saved progress. The two sides grow together.
const GROUPS=["前肩","侧肩","后肩","肱二头肌","肱三头肌","前臂","上胸","中下胸","斜方肌","背阔肌","中背","腹直肌","腹斜肌","竖脊肌","臀大肌","侧臀","大腿前侧","大腿后侧","大腿内侧","小腿"]
const EX={
	0:["哑铃弯举",[3],[5],"上臂贴身，向上弯举"],
	1:["杠铃深蹲",[16,14],[15,18,11,17],"屈髋下蹲，双脚蹬地站起"],
	2:["重拳沙袋",[0,4],[12,5,6],"转动上身，左右交替出拳"],
	10:["杠铃硬拉",[17,14],[13,5,8,18],"收髋站起，铃杆贴近双腿"],
	11:["高位下拉",[9,10],[3,2,5],"向下收肘，把横杆拉向胸前"],
	12:["坐姿推胸",[7,6],[4,0],"背靠坐垫，双手向前推"],
	13:["坐姿腿屈伸",[16],[11],"抬起小腿，带动滚垫"],
	14:["哑铃侧平举",[1],[8,0,5],"双臂向外抬到肩高"],
	15:["俯身划船",[10,2],[9,3,13,8],"上身前倾，双肘向后拉"],
	16:["负重提踵",[19],[15,5],"手持哑铃，脚跟抬起再放低"],
	17:["药球转体",[12,11],[0,15],"双手抱球，左右交替转身"],
	18:["平板卧推",[7,4],[6,0],"躺平，向上推起两只哑铃"],
	19:["上斜卧推",[6,0],[4,7],"升起靠背，向斜上方推"],
	20:["平板飞鸟",[7,6],[0,3],"打开双臂，再向胸前合拢"],
	21:["坐姿推肩",[0,1],[4,8],"坐直，从耳侧推向头顶"],
	3:["汽车推举",[0,4],[1,6,16]],
	4:["拔树弯举",[3,5],[8,10,13]],
	5:["整楼推举",[1,4],[6,14,16,19]],
	6:["击倒高塔",[0,7],[4,12,15]]}
const FREE=[0,14,15,16]
const BENCH=[18,19,20,21]
const ROUTINES=[0,14,15,16,18,19,20,21,1,10,2,11,12,13,17]
const MENU=[
	["街坊例餐","体力 +48","免费供应，随时可以再来",0],
	["牛肉蛋饭","体力 +72","接下来 9 次局部成长 +40%",14],
	["蔬果鸡肉碗","体力 +80","接下来 10 次额外减脂",18],
	["能量拌面","体力回满","接下来 10 次体力消耗 −2",12],
	["蛋白粉","局部成长 +60%","持续 10 次训练",26],
	["肌酸","每次力量额外 +1","持续 12 次训练",32],
	["星核激素","局部成长翻倍，力量 +1","持续 8 次，每次多耗 2 体力",48],
	["长高汽水","户外长高一档","本轮有效，回馆自动缩放",55],
	["围度突破","提高局部成长上限","每级增加 180 点容量",65]]
# Title, power, pay, units, kg/unit
const JOBS=[["披萨急送",0,60,1,5],["六箱食材",0,120,6,18],["车间电机",32,175,1,85],["整车救援",95,310,1,330]]
var tall=0
var limit_rank=0
var earnings=0
var peak=0.
var lifted={}
const HEIGHTS=[1.86,4.6,10.,19.,32.]
func ceiling():return 145.+limit_rank*180.
func mass_limit():return 22+int(3.8*pow(peak,.95)+.6*levels[5]+.36*(levels[9]+levels[10])+.22*(levels[3]+levels[8]))
func pace():
	return minf(2.7,1.+(levels[19]+levels[16]+levels[17]+levels[14])*.006)
func best_group():return levels.find(levels.max())
func price(id):return MENU[id][3]+(tall*22 if id==7 else limit_rank*40 if id==8 else 0)
func note(i,value):
	levels[i]=snappedf(minf(ceiling(),levels[i]+value),.1)
const USES=[0,9,10,10,10,12,8]
const SHORT=["","牛肉","轻食","拌面","蛋白","肌酸","激素"]
var levels=[]
var effects=[0,0,0,0,0,0,0]
var fat=59.
var energy=72
var money=18
var meals=0
var jobs=0
var purchases=0
var last_gain=0.
var last_id=-1
func _init():
	levels.resize(20)
	levels.fill(0.)
func snapshot():
	return {"tall":tall,"limit_rank":limit_rank,"earnings":earnings,"peak":peak,"lifted":lifted,"levels":levels,"fat":fat,"energy":energy,"money":money,"meals":meals,"jobs":jobs,"effects":effects,"purchases":purchases}
func read(d):
	if d.get("levels",[]).size()==20:levels=d.levels
	if d.get("effects",[]).size()==7:effects=d.effects
	fat=clampf(d.get("fat",59.),9.,59.)
	energy=clampi(d.get("energy",72),0,100)
	money=maxi(0,d.get("money",18))
	meals=d.get("meals",0)
	jobs=d.get("jobs",0)
	purchases=d.get("purchases",0)
	tall=clampi(d.get("tall",0),0,4)
	limit_rank=maxi(0,d.get("limit_rank",0))
	earnings=d.get("earnings",0)
	peak=d.get("peak",0.)
	lifted=d.get("lifted",{})
func amount(i):
	return pow(maxf(levels[i],0.)/43.,.682)
func padding():
	return (fat-9.)/50.
func mass():
	var m=79.+fat
	for i in 20:m+=amount(i)*2.05
	return m
func fat_percent():
	return fat/mass()*100.
func cost():
	return 8-2*int(effects[3]>0)+2*int(effects[6]>0)
func buy(id):
	var row=MENU[id]
	if money<price(id):return "余额不足，去门外接搬运单"
	if id>=7:
		if id==7 and tall==4:return "再高就要给云交房租了"
		money-=price(id)
		purchases+=1
		if id==7:tall+=1
		else:limit_rank+=1
		return ""
	if id<4:
		if energy>=100:return "体力已满，训练后再来"
		energy=mini(100,energy+[48,72,80,100][id])
		meals+=1
		for i in [1,2,3]:effects[i]=0
	else:
		if effects[id]>0:return "尚余 %d 次，先用完再买"%effects[id]
		purchases+=1
	money-=row[3]
	effects[id]=USES[id]
	return ""
func earn(idx,wage,manual):
	money+=wage
	earnings+=wage
	jobs+=1
	if manual:
		fat=maxf(9.,fat-1.25)
		var groups=[[19,16,12],[5,10,14],[5,9,13],[4,8,17]][idx]
		for j in groups:note(j,4.+2.*idx)
	return wage
func practice(idx,gym=true,load_factor=1.):
	var move=EX[idx]
	var scale=1.+.4*int(effects[1]>0)+.6*int(effects[4]>0)+float(effects[6]>0)
	var extra=int(effects[5]>0)+int(effects[6]>0)
	if gym:energy=maxi(0,energy-cost())
	fat=maxf(9.,fat-(1.72 if gym else 1.1)-.89*int(effects[2]>0))
	last_gain=snappedf(5.*scale*load_factor,.1)
	last_id=idx
	var old=levels[move[1][0]]
	for i in move[1]:note(i,last_gain)
	for i in move[2]:note(i,last_gain*.4)
	last_gain=levels[move[1][0]]-old
	for i in range(1,7):effects[i]=maxi(0,effects[i]-1)
	return extra
func names(indices):
	var words=PackedStringArray()
	for i in indices:words.append(GROUPS[i])
	return " · ".join(words)
func for_group(i):
	for column in [1,2]:
		for j in ROUTINES:
			if i in EX[j][column]:return j
	return 0
func recommend():
	var best=100000.
	var selected=0
	for j in ROUTINES:
		var load_value=0.
		for i in EX[j][1]:load_value+=levels[i]
		load_value/=EX[j][1].size()
		if load_value<best:
			best=load_value
			selected=j
	return selected
