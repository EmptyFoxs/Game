extends "res://chronicle/minepiece34.gd"
# The hearing is in the passable forecourt. The dossier, witnesses and
# consequences are shared with the desk in the old Throne Halls.
const Props=preload("res://imprint24/props.gd")
const INTRO="Во дворе прошений или через старый проход"
const WORDS=["Принять прошение","За стол менялы","Заглянуть под обод","К боковой створке"]
const TOPICS=["Чей на листе кораблик?","Залог у менялы","Медь под зеленью","Вход в палату"]
const ROLES=["citizen","merchant","priest","guard"]
const NAMES=["Вдова","Свидетель","Хранительница","Служитель"]
const CORE=Vector3(0,.988,0)
enum {LISTEN=1,WORK,CHOICE,END}
var act:int
var OFFER:String
var hold:=-1
var before:Vector2
var delta:=Vector2.ZERO
var drag_slot:=0

func _init(i:int):
	act=i
	OFFER=WORDS[i-12]
	reset()

func reset():
	stage=0
	data={"said":0,"side":0}
	note=""
	hold=-1

func opening(t)->int:
	return CHOICE if t.imprint.solved(act) else LISTEN

func validate(t):
	data.said=clampi(data.said,0,3)
	data.side=clampi(data.side,0,1)
	if t.imprint.solved(act):stage=CHOICE
	elif stage not in [LISTEN,WORK]:stage=LISTEN

func marker()->String:return "passage"+str(act)

func title(t)->String:
	if stage==END:return t.Story.JOURNEYS[act].answers[t.choice(act)][0]
	if stage==CHOICE:return ["Сшить или прочесть?","Что вшить в пояс?","Что сохранить?","Под забралом"][act-12]
	return TOPICS[act-12]

func hint()->String:return ["Вдова ждёт у окна подачи. Петлю ищи на просвет.","Сверь клеймо с отпечатком, потом прокати ребро по воску.","На бархате отпечаток. Поверни обруч прежде чем выбрать инструмент.","Слова часового меняют путь к наместнику."][act-12]

func coda(t)->Array:
	return [t.Story.JOURNEYS[act].answers[t.choice(act)][2],t.imprint.result(t,act),[t.imprint.widow(),"На короне такая же насечка.","Наместник носит чужие латы.","Береста ведёт к броду."][act-12]]

func speak(t):
	var ink=t.imprint
	ink.chapter=act
	if stage==LISTEN:
		ink._say(t,NAMES[act-12],ink.cue(t,act))
	elif stage==END:t.speech.say(t,coda(t)[0],NAMES[act-12])
	elif stage==CHOICE:ink._say(t,NAMES[act-12],ink.result(t,act))
	elif note.is_empty():ink._say(t,NAMES[act-12],_hint(t))

func _hint(t)->String:
	var ink=t.imprint
	ink.chapter=act
	if act==12 and ink.lamp.found&6==6:
		return "Есть обе подписи. Для копии подними свет на два часа." if ink.lamp.found!=7 else "Кому доверишь подлинник?"
	if act==13 and ink.coin==2:return "Протяни монету слева направо вдоль желобка."
	if act==14:
		if data.side==0:return "Потяни обруч вверх. Загляни под него."
		return "Острая царапина рядом с круглой точкой. Чем писец прижал лист?"
	return ink.hint(t,true)

func press(t,key:String):
	var ink=t.imprint
	ink.chapter=act
	if stage==LISTEN:
		if key in ["ask","reply"]:
			var which:=int(key=="reply")
			data.said|=1<<which
			if act==12 and which and ink.mel(t):
				ink.asked|=2
				if ink.lamp.custody==0:ink.lamp.fragment=1
				note="Мел сдвигает лист на одну риску. Указывает на правый нижний угол."
			else:
				ink._ask(t,which)
				note=ink.line
		if key=="desk":
			t.mines.start(t,WORK)
		return
	if stage==CHOICE:
		if key not in ["a","b"] or not ink.solved(act):return
		ink.record|=1<<(act-12)
		t.mines.resolve(t,int(key=="b"))
		return
	if stage!=WORK:return
	if key=="help":
		note=_hint(t)
		return
	if key=="turn_rim" and act==14:
		data.side=1
		note=_hint(t)
		pose(t)
		return
	if key=="roll" and act==13:key="edge"
	if act==14 and data.side==0:return
	if key not in [["left","right","up","push","pull","find","copy","mel","hall"],["wax","turn","edge"],["heel","nib","knife"],["lift","left","right","beam","porter","reed","tap","beat"]][act-12]:return
	ink.line=""
	ink._inspect(t,key)
	note=ink.line
	if ink.solved(act):
		t.mines.start(t,CHOICE)
	else:
		pose(t)

func rim(slot:int)->Vector3:
	var a:=TAU*slot/12.
	return CORE+Vector3(.78*sin(a),.108,-.68*cos(a))

func grab(t,p:Vector2)->bool:
	if stage!=WORK:return false
	if act==12:
		if p.distance_to(point(t,rim(t.imprint.lamp.slot)))>89.:return false
		drag_slot=t.imprint.lamp.slot
	elif act==13 and t.imprint.coin==2:
		if p.distance_to(point(t,Vector3(-.48,1.12,.08)))>72.:return false
	elif act==14 and not data.side:
		if p.distance_to(point(t,CORE))>116.:return false
	else:return false
	hold=act
	before=p
	delta=Vector2.ZERO
	return true

func drag(t,p:Vector2):
	if hold<0:return
	delta=p-before
	if hold==12:
		var best:=INF
		for i in 12:
			var d:=point(t,rim(i)).distance_squared_to(p)
			if d<best:
				best=d
				drag_slot=i
		var light=site(t).get_node("Lamp")
		light.position=rim(drag_slot)
	elif hold==13:
		var token=site(t).get_node("Edge")
		token.position.x=clampf(-.48+delta.x/152.,-.48,.53)
		token.rotation.z=-token.position.x*8.
	else:site(t).get_node("Crown").rotation.x=PI*clampf(-delta.y/104.,0.,1.)

func cancel(t):
	hold=-1
	if is_instance_valid(site(t)):pose(t)

func release(t):
	var action:=hold
	hold=-1
	if action==12:
		t.imprint.lamp.turn(drag_slot-t.imprint.lamp.slot)
		note=""
	elif action==13:
		if delta.x>76. and absf(delta.y)<58.:press(t,"edge")
		else:note="Монета соскочила. Веди по прямой вправо."
	elif action==14 and delta.y< -48.:press(t,"turn_rim")
	if stage==WORK:pose(t)

func _piece(t,n,key:String,label:String,p:=Vector3.ZERO):
	var a:=Props.new()
	a.build(key)
	return t.weigh.scenery.part(n,a,label,p)

func _hand(t,n):
	var tool=t.weigh.scenery
	var a:=Props.new()
	for j in 4:
		var x:float=(j-1.5)*.038
		a.rod(Vector3(x,0,0),Vector3(x,0,-.102+.011*absf(j-1.5)),.012,a.TEAL,a.CLOTH,7)
	a.band(0,0,-.01,.078,.014,a.TEAL,a.CLOTH,16)
	a.rod(Vector3(.044,0,.02),Vector3(.114,0,-.049),.017,a.TEAL,a.CLOTH)
	tool.part(n,a,"Hand",Vector3(-.119,1.046,.138))
	var b:=Props.new()
	b.face([Vector3(-.115,0,.0),Vector3(.025,0,.0),Vector3(.025,0,-.156)],b.WINE,b.CLOTH)
	b.face([Vector3(-.127,0,.009),Vector3(-.079,0,.055),Vector3(.083,0,.055),Vector3(.152,0,.009)],b.WINE,b.CLOTH)
	tool.part(n,b,"Sail",Vector3(.118,1.049,-.061))

func setup(t,n):
	var tool=t.weigh.scenery
	tool.actor(n,ROLES[act-12],"Witness",-1.03,-.58)
	if act!=15:_piece(t,n,"table24","Desk")
	match act:
		12:
			_piece(t,n,"pages24","Paper",Vector3(0,.969,0)).scale=Vector3.ONE*1.49
			_hand(t,n)
			var a:=Props.new()
			a._light(0.,0.,0.)
			tool.part(n,a,"Lamp")
			var dots:=Props.new()
			for j in 12:
				var v:=rim(j)
				dots.band(v.x,v.z,.925,.025 if j%3 else .05,.043,dots.BRASS,dots.METAL)
			tool.part(n,dots,"Hours")
		13:
			var a:=Props.new()
			a.box(0,.96,.08,1.48,.067,.387,a.CLAY,a.CLOTH)
			for s in [-1,1]:a.box(0,1.,.08+.168*s,1.43,.038,.036,a.BRONZE,a.METAL)
			tool.part(n,a,"Wax")
			var coin:=Props.new()
			coin.band(0,0,-.035,.146,.07,coin.BRASS,coin.METAL,32)
			for j in 7:coin.jewel(.086*cos(j*TAU/7.),.045,.086*sin(j*TAU/7.),.021,coin.WINE)
			tool.part(n,coin,"Edge")
		14:
			_piece(t,n,"crown24","Crown",Vector3(0,1.094,0)).scale=Vector3.ONE*1.37
			var p:=Props.new()
			for j in 3:p.rod(Vector3(-.28+j*.066,.948,.0),Vector3(.086+j*.066,.948,.193),.012,p.EBONY,p.CLOTH)
			p.band(.27,.167,.94,.05,.013,p.WINE,p.CLOTH)
			tool.part(n,p,"Blot")
		15:
			var a:=Props.new()
			for side in a.S:
				var x:float=side*.957
				a.box(x,1.31,-.82,.32,2.62,.32,a.SLATE)
				a.box(x,2.43,-.82,.529,.238,.522,a.BRASS,a.METAL)
				a.box(x*.49,1.133,-.82,.914,2.28,.123,a.BEAM,a.WOOD)
				for j in 4:a.box(x*.49,.36+j*.53,-.744,.882,.056,.078,a.BRONZE,a.METAL)
			tool.part(n,a,"Doors")
			_piece(t,n,"warrant24","Decree",Vector3(0,1.148,-.47))
			var disk:=Props.new()
			disk.band(0,0,0,.354,.054,disk.IRON,disk.METAL,24)
			disk.box(0,.072,0,.61,.049,.037,disk.BRASS,disk.METAL)
			disk.jewel(.284,.111,0,.053,disk.FIRE)
			tool.part(n,disk,"Mirror",Vector3(.39,.754,.25)).rotation.x=PI*.5
	_pose(t,n)

func pose(t):
	var n=site(t)
	if n!=null:_pose(t,n)

func _pose(t,n):
	var ink=t.imprint
	if act==12:
		var l=ink.lamp
		n.get_node("Lamp").position=rim(l.slot)
		n.get_node("Lamp").rotation.z=.0 if l.raised else -.76
		n.get_node("Hand").visible=l.contrast(4)>.7 or bool(l.found&4)
		n.get_node("Sail").visible=l.contrast(2)>.7 or bool(l.found&2)
		n.get_node("Paper").position.x=.092*(l.fragment-1)
	elif act==13:
		n.get_node("Edge").position=Vector3(-.48 if ink.coin<3 else .49,1.144 if ink.coin>=2 else 1.043,.08)
		n.get_node("Edge").rotation=Vector3(PI*.5 if ink.coin>=2 else .0,0.,0.)
	elif act==14:
		n.get_node("Crown").rotation.x=PI if data.side else 0.
		n.get_node("Crown").position.y=1.46 if data.side else .965
		n.get_node("Blot").visible=bool(data.side)
	elif act==15:n.get_node("Mirror").rotation=Vector3(PI*.5,TAU*ink.mirror/8.,0.)

func outcome(t,n):
	var tool=t.weigh.scenery
	var answer:int=t.choice(act)
	match act:
		12:
			_piece(t,n,"bench24","Queue")
			if t.imprint.lamp.returned_ticket:_piece(t,n,"ticket24","Number",Vector3(0,.48,0)).scale=Vector3.ONE*1.66
			else:tool.actor(n,"citizen","Waiting",.143,.33)
			if t.imprint.lamp.copied:_piece(t,n,"pages24","Copy",Vector3(-.59,.49,.0))
			if answer==1:tool.actor(n,"herald","Reader",1.27,-.35)
		13:
			_piece(t,n,"table24","Bench")
			if answer==1:tool.actor(n,"guard","Confiscated",.72,-.47)
			var a:=Props.new()
			a.band(0,0,.931,.261,.052,a.CLAY if answer else a.BRASS,a.CLOTH if answer else a.METAL,26)
			for j in 7:a.box((j-3.)*.044,.99,0.,.024,.016,.181,a.IRON,a.METAL)
			tool.part(n,a,"Cast" if answer else "Silver")
		14:
			_piece(t,n,"set14","Band")
			if t.imprint.identified:tool.actor(n,"herald","Scribe",.93,-.669)
			var s:=Props.new()
			for j in 5:s.box(0,.965,j*.057,.36-j*.044,.017,.015,s.CLAY if answer else s.TEAL,s.CLOTH)
			tool.part(n,s,"Wax" if answer else "Writing",Vector3(.58,0.,-.119))
		15:
			tool.actor(n,"guard","Erd",-.727,-.357)
			if answer==0:
				_piece(t,n,"warrant24","Order",Vector3(-.51,1.06,.157))
			else:
				var ash:=Props.new()
				ash.rng.seed=12241
				for j in 22:
					var sh:=ash.start(Vector3(ash.rng.randf_range(-.36,1.15),.182+j*.076,ash.rng.randf_range(-.44,.52)),j*.93)
					ash.box(0,0,0,.15,.05,.018,ash.CHALK if j%3 else ash.CLAY,ash.CLOTH)
					ash.frame=sh
				tool.part(n,ash,"Fragments")

func camera(_t)->Array:
	if stage in [LISTEN,END] or act==15:return [Vector3(0,1.02,0),Vector3(.21,.47,1.),6.68]
	return [CORE,Vector3(.05,1.,.372),4.25]

func _row(h,c:Vector2,w:float,y:float,keys:Array,names:Array):
	var stride:=w/keys.size()
	for j in keys.size():
		h.button("mines34_"+keys[j],names[j],c+Vector2((j-(keys.size()-1)*.5)*stride,y),stride-8.,true,59.)

func wrap34(h,paragraphs:Array,w:float,px:int)->Array:
	var lines:=[]
	for paragraph in paragraphs:
		var line:=""
		for word in str(paragraph).split(" ",false):
			var candidate:String=word if line.is_empty() else line+" "+word
			if not line.is_empty() and h.BODY.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>w-8:
				lines.append(line)
				line=word
			else:line=candidate
		if not line.is_empty():lines.append(line)
	return lines

func controls(t,h,c:Vector2,w:float):
	var ink=t.imprint
	var j=t.journal
	if stage==LISTEN:
		j.fit(h,NAMES[act-12],c+Vector2(0,-113),23,w,h.GOLD,h.BODY)
		j._lines(h,wrap34(h,[note if note!="" else ink.cue(t,act)],w,21),c+Vector2(0,-74),w,21)
		pair(h,c,w,96,["ask","reply"],["Спросить","Выслушать"])
		h.button("mines34_desk",["К лампе","К монете","К короне","Открыть створку"][act-12],c+Vector2(0,197),w,true,64)
	elif stage==CHOICE:
		j._lines(h,wrap34(h,[ink.result(t,act),ink.widow() if act==12 else ""],w,20),c+Vector2(0,-103),w,20)
		var answers:Array=t.Story.JOURNEYS[act].answers
		for k in 2:h.button("mines34_"+["a","b"][k],answers[k][0],c+Vector2(0,93+k*91),w,true,65)
	else:
		var msg:=note if note!="" else _hint(t)
		t.g.wild.atlas._two_lines(h,msg,c+Vector2(0,-76),w,21,h.IVORY)
		match act:
			12:
				var l=ink.lamp
				j.fit(h,"%02d ч.   ·   Сдвиг %+d   ·   Найдено %d/3"%[12 if not l.slot else l.slot,l.fragment,int(bool(l.found&1))+int(bool(l.found&2))+int(bool(l.found&4))],c+Vector2(0,4),21,w,h.GOLD,h.BODY)
				_row(h,c,w,66,["left","up","right"],["−1 час","Набок" if l.raised else "Поднять","+1 час"])
				_row(h,c,w,140,["pull","find","push"],["Сдвиг −","Проявить","Сдвиг +"])
				var keys:=[]
				var labels:=[]
				for k in l.options():
					keys.append(["","mel","hall","copy"][k])
					labels.append(["","Мелу","На площадь","Копия"][k])
				if keys.size()>0:_row(h,c,w,217,keys,labels)
			13:_row(h,c,w,107,["wax","turn","roll"],["В воск","Оборот","Ребром"])
			14:
				if data.side:_row(h,c,w,113,["nib","heel","knife"],["Остриём","Колпачком","Ножом"])
				else:h.button("mines34_turn_rim","Перевернуть корону",c+Vector2(0,106),w,true,62)
			15:
				match t.living.ending(t):
					-1:h.button("mines34_lift","Поднять лист",c+Vector2(0,118),w,true,60)
					0:_row(h,c,w,117,["left","beam","right"],["Влево","Поймать луч","Вправо"])
					1:pair(h,c,w,117,["reed","porter"],["Позвать писца","Двое справа"])
					2:pair(h,c,w,117,["tap","beat"],["Короткий","Долгий"])
		if act!=12:h.button("mines34_help","Подсказка",c+Vector2(0,209),w,false,55)
