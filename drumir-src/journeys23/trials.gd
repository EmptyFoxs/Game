extends RefCounted

# Puzzle state is local to a single fixture, reproducible after a checkpoint.
# A hint explains one legal move. No paid hint, waiting, or forced restart.
const INPUTS=["gears","pipes","signal","question","seal","trap","forge","bridge"]
const DIRECTIONS=[Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]
const SIGNAL=["Круг","Ромб","Луна"]
const Questions=preload("res://journeys23/questions.gd")
const LAYOUT=[
	[0,1,4,3,6,7,8],[0,3,4,1,2,5,8],[0,3,6,7,4,1,2,5,8],
	[0,1,2,5,4,3,6,7,8],[0,1,4,7,8],[0,3,4,7,8],[0,1,4,5,8]
]
const GUIDE={
	"gears":"Поставь три стрелки вверх. Каждая рукоять двигает также соседнюю справа.",
	"pipes":"Соедини вход слева с выходом справа. Касание поворачивает секцию на четверть оборота.",
	"signal":"Повтори узор в указанном порядке. Приёмник загорается после каждого верного знака.",
	"question":"Выбери вывод, который подтверждает услышанное.",
	"seal":"Зажги все девять огней. Нажатие меняет свой огонь и четыре соседних по прямой.",
	"trap":"Найди все спрятанные петли. Число показывает, сколько петель примыкает по прямой.",
	"forge":"Нагревай или остужай металл до отметки, затем бей. У каждого удара своя температура.",
	"bridge":"Перейди по целым плитам снизу вверх. Шагай прямо или на одну плиту вбок. Отступить можно.",
}
var seed_id:=0
var mode:=""
var pattern:=[]
var values:=[]
var targets:=[]
var choices:=[]
var prompt:=""
var advice:=""
var tip:=""
var moves:=0
var solved:=false
var version:=0
var rng:=RandomNumberGenerator.new()

func configure(key:String,token:int,chapter:int,subject:String):
	mode=key
	seed_id=token
	rng.seed=(token+17)*9811
	advice=""
	prompt=""
	values=[]
	choices=[]
	targets=[]
	pattern=[]
	solved=false
	tip=""
	moves=0
	version+=1
	match mode:
		"gears":
			values=[0,0,0]
			for i in 3:
				for step in rng.randi_range(1,3):_spin(i)
			choices=["Левая","Средняя","Правая"]
		"pipes":
			pattern=LAYOUT[token%LAYOUT.size()].duplicate()
			targets.resize(9)
			targets.fill(0)
			values.resize(9)
			values.fill(0)
			for j in pattern.size():
				var k:int=pattern[j]
				var previous:int=pattern[j-1] if j>0 else -1
				var following:int=pattern[j+1] if j+1<pattern.size() else 9
				var mask:=(1<<_side(k,previous)) | (1<<_side(k,following))
				targets[k]=mask
				for step in rng.randi_range(1,4):mask=_twist(mask)
				values[k]=mask
			if values==targets:values[0]=_twist(values[0])
		"signal":
			for i in 4+token%3:pattern.append(rng.randi_range(0,2))
			choices=SIGNAL.duplicate()
		"question":
			var q:=Questions.clue(subject,chapter)
			if q.is_empty():q=Questions.WORDS["Расспросить откатчика"]
			prompt=q[0]
			advice=q[4]
			values=[rng.randi_range(0,2)]
			for i in 3:choices.append(q[1+posmod(i-values[0],3)])
		"seal":
			values=[511]
			var onset:=rng.randi_range(1,510)
			for i in 9:
				if onset&(1<<i):values[0]^=_cross(i)
			if values[0]==511:values[0]^=_cross(4)
		"trap":
			# Explosives can lie only on alternate tiles. The other parity
			# contains the four mechanical feelers and a central brass key.
			var pins:=rng.randi_range(1,15)
			for i in 4:
				if pins&(1<<i):targets.append([0,2,6,8][i])
			if targets.size()==4:targets.pop_back()
			pattern=[0,0,0,0,0,0,0,0,0]
			for i in targets:
				for adj in _adjacent(i):pattern[adj]+=1
			prompt="Число петель   ·   %d       Ближний левый угол   ·   "%targets.size()+("опасен" if 6 in targets else "чист")
		"forge":
			choices=["Раздуть  +2","Остудить  −1","Удар"]
			values=[1,0]
			for j in 3:
				var mark:=rng.randi_range(1,7)
				if (j==0 and mark==1) or (j>0 and targets.back()==mark):mark=mark%7+1
				targets.append(mark)
		"bridge":
			var col:=2
			for j in 4:
				col=clampi(col+rng.randi_range(-1,1),0,4)
				var bit:=1<<col
				for i in 5:
					if rng.randf()<.24:bit|=(1<<i)
				pattern.append(bit)
				targets.append(col)
			values=[2]

func _cross(i:int)->int:
	var bits:=1<<i
	for j in _adjacent(i):bits|=(1<<j)
	return bits

func _adjacent(i:int)->Array:
	var list:=[]
	if i>=3:list.append(i-3)
	if i<6:list.append(i+3)
	if i%3>0:list.append(i-1)
	if i%3<2:list.append(i+1)
	return list

func _spin(i:int):
	values[i]=(values[i]+1)%4
	values[(i+1)%3]=(values[(i+1)%3]+1)%4

func _side(a:int,b:int)->int:return [-3,1,3,-1].find(b-a)
func _twist(mask:int)->int:return ((mask<<1)&15)|(mask>>3)

func press(i:int)->bool:
	if solved:return false
	tip=""
	moves+=1
	match mode:
		"gears":
			if i<0 or i>=3:return false
			_spin(i)
			solved=values==[0,0,0]
		"pipes":
			if i not in pattern:return false
			values[i]=_twist(values[i])
			solved=values==targets
		"signal":
			if i<0 or i>=3:return false
			if pattern[values.size()]==i:values.append(i)
			else:
				values.clear()
				tip="Сигнал сорвался. Начни с первого знака."
			solved=values.size()==pattern.size()
		"question":
			if i<0 or i>=3:return false
			solved=i==values[0]
			if not solved:tip=advice
		"seal":
			if i<0 or i>=9:return false
			values[0]^=_cross(i)
			solved=values[0]==511
		"trap":
			if i not in [0,2,6,8]:return false
			if i not in targets:tip="Здесь проволоки нет. Пересчитай показания."
			elif i not in values:values.append(i)
			solved=values.size()==targets.size()
		"forge":
			if i==0:values[0]=mini(8,values[0]+2)
			elif i==1:values[0]=maxi(0,values[0]-1)
			elif i==2:
				if values[0]!=targets[values[1]]:
					tip="Жар не тот. Посмотри на золотую риску."
				else:
					values[1]+=1
					values[0]=maxi(0,values[0]-2)
			solved=values[1]>=targets.size()
		"bridge":
			if i==5 and values.size()>1:values.pop_back()
			elif i<0 or i>4:return false
			elif absi(i-values.back())>1:tip="Слишком далеко. Отступи на шаг."
			elif not (pattern[values.size()-1]&(1<<i)):tip="Эта плита ушла под воду."
			else:values.append(i)
			solved=values.size()==pattern.size()+1
	return solved

# These solvers are shared by the in-game hint button and the regression
# player. A hint points to one button, it never changes the player's state.
func hint()->int:
	if solved:return -1
	match mode:
		"gears":
			for i in 4:
				var j:int=posmod(-values[1]-i,4)
				var k:int=posmod(-values[2]-j,4)
				if (values[0]+k+i)%4==0:return 0 if i else (1 if j else 2)
		"signal":return pattern[values.size()]
		"question":
			tip=advice
			return values[0]
		"pipes":
			for i in pattern:
				if values[i]!=targets[i]:return i
		"seal":
			for bits in range(1,512):
				var board:int=values[0]
				var next:=-1
				for i in 9:
					if bits&(1<<i):
						board^=_cross(i)
						next=i
				if board==511:return next
		"trap":
			for i in targets:
				if i not in values:return i
		"forge":
			var difference:int=targets[values[1]]-values[0]
			return 2 if difference==0 else (0 if difference>0 else 1)
		"bridge":
			var col:int=targets[values.size()-1]
			return col if absi(values.back()-col)<=1 else 5
	return -1
