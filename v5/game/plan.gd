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
	4:["抱树弯举",[3,5],[10,8,11,13],"抱住树干，屈肘拉向胸前"],
	23:["原木推举",[0,4],[1,8,11,12],"从胸前推起整棵树"],
	24:["扛树深蹲",[16,14],[17,15,11,13],"肩扛树干，屈膝再蹬起"],
	5:["整楼推举",[1,4],[6,14,16,19]],
	6:["击倒高塔",[0,7],[4,12,15]]}
const FREE=[0,14,15,16]
const BENCH=[18,19,20,21]
const TREES=[4,23,24]
const ADJUSTABLE=[1,10,11,12,13]
const PAIRS=[5,8,12,16,20]
const SHORT_GROUP=["前肩","侧肩","后肩","二头","三头","前臂","上胸","胸部","斜方","背阔","中背","腹直","腹斜","腰背","臀部","侧臀","腿前","腿后","内收","小腿"]
# Fictional game balance. Pair weights are per hand, bars include a 20 kg shaft.
const START_LOAD={0:8.7,14:6.,15:11.3,16:13.7,18:10.8,19:9.5,20:6.4,21:8.8,
	1:52.,10:63.,11:29.,12:27.,13:32.}
var loads={}
var tree_move=4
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
	return {"tall":tall,"limit_rank":limit_rank,"earnings":earnings,"peak":peak,"lifted":lifted,"levels":levels,"fat":fat,"energy":energy,"money":money,"meals":meals,"jobs":jobs,"effects":effects,"purchases":purchases,"loads":loads,"tree_move":tree_move}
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
	if d.get("loads") is Dictionary:loads=d.loads.duplicate()
	tree_move=d.get("tree_move",4) if d.get("tree_move",4) in TREES else 4
func carry_limit(power):
	return 12.+.345*power+.143*levels[5]+.041*levels[3]+.019*(levels[10]+levels[13])
func can_carry(kg,power):
	return kg<=carry_limit(power)
func fitting_pair(move,power):
	for n in range(PAIRS.size()-1,0,-1):
		if can_carry(PAIRS[n],power) and effort(move,PAIRS[n],power).grade==0:return n
	return 0
func mean_level(group):
	var score=0.
	for i in group:score+=levels[i]
	return score/group.size()
func effort(move,kg,power,sore=-1):
	# Strength transfers to other movements, but the local groups advance first.
	# The weakest group is measured against its share of the movement.
	var main=EX[move][1]
	var assist=EX[move][2]
	var core=[11,12,13]
	var weak=main[0]
	var reserve=INF
	for group in [main,assist,core]:
		var share=1. if group==main else (.44 if group==assist else .24)
		for i in group:
			var margin=(levels[i]+5.)/share
			if margin<reserve:
				reserve=margin
				weak=i
	var local=mean_level(main)
	var support=mean_level(assist)
	var trunk=mean_level(core)
	var tired=sore>=0 and (sore in main or sore in assist or sore in core)
	var ratio=0.
	var gain=1.
	var capacity=0.
	if move in TREES:
		# At the town gate all three poses work, even for a one-muscle build.
		var demand=[.962,1.,.985][TREES.find(move)]
		ratio=clampf(demand-.0027*(power-112)-.0039*local-.0018*support-.0028*trunk,.24,1.)
		gain=1.+.16*ratio
	elif START_LOAD.has(move):
		var ability=1.+.029*power+.018*local+.007*support+.006*trunk
		capacity=START_LOAD[move]*ability
		ratio=kg/capacity
		gain+=minf(.48,kg*(.0019 if move in [1,10] else .003 if move in ADJUSTABLE else .0085))
	var grade=2 if ratio>1. else (1 if ratio>.82 or tired else 0)
	if tired and grade==1:weak=sore
	var pace=1. if grade==0 else lerpf(1.14,1.48,clampf((ratio-.82)/.18,0.,1.))
	if grade==1 and not tired:gain+=.08
	if grade==2:gain=0.
	return {"grade":grade,"weak":weak,"ratio":ratio,"pace":pace,"gain":gain,"limit":capacity,"tired":tired}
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
	if money<price(id):return "余额不足"
	if id>=7:
		if id==7 and tall==4:return "再高就要给云交房租了"
		money-=price(id)
		purchases+=1
		if id==7:tall+=1
		else:limit_rank+=1
		return ""
	if id<4:
		if energy>=100:return "吃饱了"
		energy=mini(100,energy+[48,72,80,100][id])
		meals+=1
		for i in [1,2,3]:effects[i]=0
	else:
		if effects[id]>0:return "剩余 %d 次"%effects[id]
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
