extends RefCounted

# A trial is ["ordeal", chapter, seed]. No timers: one move costs a turn.
# The same transition table drives the buttons, save validation and hints.
const WON=-2
const BLOCKED=-1
const TITLES=["Поддельный след","Часовые у прохода","Долг Ллос","Голоса Инферно","Оборона Первохрама","Ловушка звероловов","Последний рейс","Зеркала Древа","Сигнал домой"]
const RULES=[
	"Сложи номера жетонов в цепь. Начни с числа слева. Последняя цифра одного жетона должна открывать следующий.",
	"Проведи отряд к воротам на отметке 9. В конце каждого хода фонарь освещает две клетки. Можно переждать в тени.",
	"Уравняй натяжение трёх нитей. Нажатая нить отдаёт один узел соседке справа. С третьей узел уходит на первую.",
	"Уведи четыре души. За каждую заплати огнём. После двух спасений можно взять искру у костра. Третью душу выводи после привала.",
	"Удержи три участка пять ударов. Перед каждым ударом добавь две опоры одному участку. При нуле стена рухнет.",
	"Разведи запалы по порядку от 1 до 4, пока не сработали силки. За ход можно поменять местами две соседние скобы.",
	"Посади шесть семей по две за рейс. В ладье семь мест. Выбери первую семью, затем вторую. Разлучать родных нельзя.",
	"Выставь три кольца на полночь. Обычная ветвь сдвигает два кольца вперёд, зеркальная вращает их в разные стороны.",
	"Повтори три отрезка сигнала. Короткий стук длится такт, долгий — три. Два одинаковых стука подряд заглушат связь."
]
const DANGERS=["Номера не сходятся.","Сюда упадёт свет.","Нить пуста.","Огонь иссяк.","Здесь обвалится стена.","Скобы заело.","Семьи не помещаются.","Переход закрылся.","Сигнал сорвётся."]
const MARKS=[0,2,7,3,6,5,8,1]
const FAMILIES=["Товы","Рыжие","Мхи","Дины","Совы","Лисы"]
const CHESTS=[1,4,2,5,3,6]
const LINKS=[0,2,1,3]
const WALLS=["Ворота","Башня","Свод"]
const MOON=["0","3","6","9"]
const WAVES=[[0,1,2,0,1],[1,1,0,2,0],[2,1,0,1,2],[0,2,2,1,0],[2,0,1,1,2]]
const EMBERS=[[2,3,1,2],[1,3,2,2],[3,2,2,1],[3,3,1,1],[2,2,3,1]]
const SIGNAL=[[5,4,3],[4,7,1],[3,5,4],[1,4,7],[4,4,5],[5,4,4],[7,4,1]]
const WEBS=[[5,1,0],[0,5,1],[1,0,5],[4,0,2],[2,4,0],[0,2,4]]
const TRAPS=[[3,1,4,2],[4,3,1,2],[2,4,3,1],[3,4,2,1],[4,2,1,3],[3,2,4,1],[4,3,2,1]]
const MIRRORS=[[1,3,2],[2,2,0],[1,1,0],[3,3,0],[1,2,1],[2,1,3],[0,2,2]]

func volume(e:Array)->int:
	return floori(e[1]/30.)

func _three(a:Array)->int:
	return a[0]*100+a[1]*10+a[2]

func _split(n:int)->Array:
	return [floori(n/100.)%10,floori(n/10.)%10,n%10]

func _trap(a:Array)->int:
	return a[0]*1000+a[1]*100+a[2]*10+a[3]

func _pins(n:int)->Array:
	return [floori(n/1000.)]+_split(n)

func initial(e:Array)->int:
	var seed:int=e[2]
	match volume(e):
		2:return _three(WEBS[seed%6])
		3:return 64 # 4 embers and a four-bit rescue mask
		4:return 333
		5:return _trap(TRAPS[seed%7])
		7:return _three(MIRRORS[seed%7])
	return 0

func _identity(seed:int,n:int)->int:
	return LINKS[(n+seed)%4]

func _number(seed:int,n:int)->int:
	return 1+(MARKS[(seed+n)%8]+seed)%9

func _beam(seed:int,t:int)->int:
	return 1+(seed+t*3)%7

func _souls(mask:int)->Array:
	var remaining:=[]
	for i in 4:
		if not mask&(1<<i):remaining.append(i)
	return remaining

func _family(seed:int,n:int)->int:
	return CHESTS[(seed+n)%6]

func _bells(seed:int,turn:int)->int:
	return SIGNAL[seed%7][turn]

func labels(e:Array,state:int)->Array:
	var seed:int=e[2]
	var out:=[]
	match volume(e):
		0:
			for n in 4:
				var k:=_identity(seed,n)
				out.append("%d — %d"%[_number(seed,k),_number(seed,k+1)] if not state&(1<<n) else "Сверен")
		1:out=["Затаиться","Шаг","Рывок +2"]
		2:out=["I → II","II → III","III → I"]
		3:
			var left:=_souls(state&15)
			for i in 4:out.append("Голос %d · %d"%[i+1,EMBERS[seed%5][i]] if i in left else "Спасён")
			out.append("Костёр")
		4:out=WALLS
		5:out=["1 ↔ 2","2 ↔ 3","3 ↔ 4"]
		6:
			for n in 6:
				var label:String=FAMILIES[n]+" · "+str(_family(seed,n))
				if state&63&(1<<n):label="На берегу"
				elif state>>6==n+1:label="В ладье"
				out.append(label)
		7:out=["I + II","II + III","III − I"]
		8:out=["Короткий · 1","Долгий · 3"]
	return out

func display(e:Array,state:int)->Array:
	var seed:int=e[2]
	match volume(e):
		0:
			var trail=[str(_number(seed,0))]
			for k in 4:
				for n in 4:
					if _identity(seed,n)==k and state&(1<<n):trail.append(str(_number(seed,k+1)))
			return ["Цепь улик   ·   "+str(trail.size()-1)+" / 4","    →    ".join(trail)]
		1:
			var light:=_beam(seed,floori(state/10.))
			var next:=_beam(seed,floori(state/10.)+1)
			return ["Отряд   %d / 9      ·      свет на %d, %d"%[state%10,light,light+1],"Затем свет на %d, %d"%[next,next+1]]
		2:return ["Нужно по два узла","I   %d             II   %d             III   %d"%_split(state)]
		3:return ["Выведено   %d / 4"%[4-_souls(state&15).size()],"Огонь   %d / 4"%(state>>4)]
		4:
			var turn:=floori(state/1000.)
			var raids:=[]
			for k in range(turn,5):raids.append(WALLS[WAVES[seed%5][k]])
			return ["Удары −2    ·    "+"  ›  ".join(raids),"Ворота  %d        Башня  %d        Свод  %d"%_split(state)]
		5:return ["Порядок запалов","        %d          %d          %d          %d        "%_pins(state)]
		6:
			var picked:=state>>6
			var places:=7 if picked==0 else 7-_family(seed,picked-1)
			var done:=0
			for i in 6:done+=int(bool(state&(1<<i)))
			return ["На том берегу   %d / 6"%done,"Свободно   %d мест"%places]
		7:
			var hands:=_split(state).map(func(a):return MOON[a])
			return ["Циферблат    ·    0    3    6    9    0","I    %s            II    %s            III    %s"%hands]
		8:
			var turn:=floori(state/100.)
			return ["Сигнал   %d / 3    ·    %s"%[turn+1,str(SIGNAL[seed%7])],"Такты   %d / %d       ·       %s"%[state%10,_bells(seed,turn),["Начало","Короткий","Долгий"][floori(state/10.)%10]]]
	return []

func move(e:Array,state:int,n:int)->int:
	var seed:int=e[2]
	var v:=volume(e)
	if n<0 or n>=[4,3,3,5,3,3,6,3,2][v]:return BLOCKED
	match v:
		0:
			if state&(1<<n):return BLOCKED
			var done:=0
			for k in 4:done+=int(bool(state&(1<<k)))
			var k:=_identity(seed,n)
			if _number(seed,k)!=_number(seed,done):return BLOCKED
			return WON if done==3 else state|(1<<n)
		1:
			var t:=floori(state/10.)
			var dest:=state%10+n
			var beam:=_beam(seed,t)
			if dest>=9:return WON
			if dest==beam or dest==beam+1:return BLOCKED
			return ((t+1)%7)*10+dest
		2:
			var web:=_split(state)
			if web[n]==0:return BLOCKED
			web[n]-=1
			web[(n+1)%3]+=1
			return WON if web==[2,2,2] else _three(web)
		3:
			var fire:=state>>4
			var mask:=state&15
			if n==4:return (64+mask) if _souls(mask).size()==2 and fire<4 else BLOCKED
			if mask&(1<<n) or fire<EMBERS[seed%5][n]:return BLOCKED
			fire-=EMBERS[seed%5][n]
			mask|=1<<n
			return WON if mask==15 else fire*16+mask
		4:
			var turn:=floori(state/1000.)
			var wall:=_split(state)
			var target:int=WAVES[seed%5][turn]
			wall[n]=mini(5,wall[n]+2)
			wall[target]-=2
			if wall[target]<=0:return BLOCKED
			return WON if turn==4 else (turn+1)*1000+_three(wall)
		5:
			var pins:=_pins(state)
			var tmp:int=pins[n]
			pins[n]=pins[n+1]
			pins[n+1]=tmp
			return WON if _trap(pins)==1234 else _trap(pins)
		6:
			var paired:=state&63
			if paired&(1<<n):return BLOCKED
			var first:=(state>>6)-1
			if first<0:return paired|((n+1)<<6)
			if first==n or _family(seed,first)+_family(seed,n)>7:return BLOCKED
			paired|=(1<<first)|(1<<n)
			return WON if paired==63 else paired
		7:
			var rings:=_split(state)
			rings[n]=(rings[n]+1)%4
			rings[(n+1)%3]=posmod(rings[(n+1)%3]+(-1 if n==2 else 1),4)
			return WON if _three(rings)==0 else _three(rings)
		8:
			var turn:=floori(state/100.)
			var last:=floori(state/10.)%10
			var length:=state%10+1+2*n
			if last==n+1 or length>_bells(seed,turn):return BLOCKED
			if length==_bells(seed,turn):return WON if turn==2 else (turn+1)*100
			return turn*100+(n+1)*10+length
	return BLOCKED

# Index only reachable positions. Reverse search allows guarding against a
# dead end (e.g. stranding a large family) without erasing any previous moves.
var routes:={}
func hint(e:Array,state:int)->int:
	var key:=Vector2i(volume(e),e[2])
	if not routes.has(key):
		var start:=initial(e)
		var queue:=[start]
		var incoming:={start:[],WON:[]}
		var pos:=0
		while pos<queue.size():
			var here:int=queue[pos]
			pos+=1
			for n in 6:
				var to:=move(e,here,n)
				if to==BLOCKED:continue
				if not incoming.has(to):
					incoming[to]=[]
					queue.append(to)
				incoming[to].append([here,n])
		queue=[WON]
		var first:={WON:BLOCKED}
		pos=0
		while pos<queue.size():
			for step in incoming[queue[pos]]:
				if not first.has(step[0]):
					first[step[0]]=step[1]
					queue.append(step[0])
			pos+=1
		routes[key]=first
	return routes[key].get(state,BLOCKED)
