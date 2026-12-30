extends RefCounted

const ID:=142
const PLAN:=preload("res://saga/portal70.gd")
const RESCUE:=285
const ANSWERED:=286
const ROADS:=[Vector2(-8.,-27.),Vector2(25.,15.),Vector2(-23.,-14.),Vector2(12.,-27.)]
const WHISTLE:="arena71_whistle"
const WORDS:=["Бомба перекрыла ложную тропу. Погонщики искали пленников у дальней скалы, пока Умка вывела людей вдоль стены.","Свист привёл погонщиков к сухому руслу. Умка удержала дорогу для пленников."]
const MARK:=["Бомба оставила ворота открытыми до конца переклички. Рядом лежит деревянный башмак затвора.","Сигнал разоблачил погонщиков. Умка закрепила сломанную цепь у задней створки."]

static func lever(s)->bool:
	return s.witness.history.get(PLAN.KEY,[7,"city",0])[2]==0

static func act(board,s,a:Array,cmd:String):
	match cmd:
		"wedge":
			a[1]=1
		"chain":
			if a[1]==1 and lever(s):a[1]=2
			else:board.notice="Подопри створку, прежде чем ослабить цепь."
		"counter":
			if a[1]==1 and not lever(s):a[1]=2
			else:board.notice="Эту тягу можно снять только после упора по знаку Умки."
		"open":
			if a[1]==2:
				board.finish(s,s.g.locals,a)
				s.g.save_game()
				return
			board.notice="Сначала освободи тягу. Бомба держит створку снаружи."
		"reset":
			a[1]=0
	board.work[ID]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(board,h,s,p:Vector2,a:Array):
	var m:=p+Vector2(329,0)
	var direct:=lever(s)
	s.reader._fit(h,"Задняя створка",m.x,m.y+42,586,h.HIGHLIGHT,h.TITLE,33)
	var description:="Путь для носилок свободен. Подопри створку деревянным башмаком, ослабь цепь и проверь, что створка поднялась."
	if not direct:description="После ложного отбоя цепь натянута. Подопри створку, затем освободи тягу отвесом, который Умка принесла со стойки."
	s.reader._paragraph(h,description,p+Vector2(42,71),574,105)
	var words:=["Створка давит на тягу","Башмак держит створку","Тяга свободна"]
	s.reader._fit(h,words[a[1]],m.x,m.y+210,570,h.IVORY,h.BODY,25)
	board.btn(h,m,0,3,"wedge","Подпереть")
	board.btn(h,m,1,3,"chain" if direct else "counter","Ослабить цепь" if direct else "Снять тягу")
	board.btn(h,m,2,3,"open","Открыть створку")
	s.reader._fit(h,board.notice,m.x,m.y+418,590,h.GOLD,h.BODY,21)

static func applies(s)->bool:
	return s.active and s.current()==71 and s.tracing and not s.receipt and not s.ready()

static func approach(s)->Vector2:
	var w=s.g.wild
	var hub:Vector2=w.center(7)
	var initial:int=int(not lever(s))
	for i in [initial,initial+2,1-initial,3-initial]:
		var at:Vector2=hub+ROADS[i]
		if w.region(at)==7 and w.data.land(at):return at
	return Vector2.INF

static func install(l):
	if l.kind!="city" or l.region!=7:return
	var s=l.g.saga
	var key:=WHISTLE
	var report:int=s.traces.get(71,-1)
	var started:int=s.witness.progress.get(RESCUE,0)
	if not applies(s) and report<0:
		if l.sites.has(key):
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	var rev:=32+report if report>=0 else started
	if l.sites.has(key) and l.sites[key].rev==rev:return
	var at:Vector2=l.sites[key].pos if l.sites.has(key) else s.plaza.Landing.station(l,1)
	if not at.is_finite():return
	if l.sites.has(key):l.sites[key].node.queue_free()
	var node:=MeshInstance3D.new()
	node.name="Arena71Trail"+str(rev)
	node.position=Vector3(at.x,0,at.y)
	node.mesh=Art.new().build(2+int(report==1))
	node.material_override=l.streets._material._material
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	l.root.add_child(node)
	var title:="Свисток Бомбы" if report<0 else ("Открытый путь для пленников" if report==0 else "Донесение из русла")
	l.sites[key]={"key":key,"pos":at,"title":title,"node":node,"rev":rev}

static func use(l,key:String)->bool:
	if key!=WHISTLE:return false
	var s=l.g.saga
	if s.traces.has(71):
		l.g.note(WORDS[s.traces[71]],5.)
		return true
	if not applies(s):return true
	s.open()
	s.g.trail.speech.say(s.g.trail,"У задних ворот ждут люди. Выбери, как отвести погонщиков от прохода.","Бомба")
	return true

static func here(s)->bool:
	var l=s.g.locals
	return applies(s) and l.active and l.kind=="city" and l.region==7 and l.near(WHISTLE)

static func alarm(s,cmd:String):
	if not here(s):return
	var w=s.witness
	if w.progress.has(RESCUE):
		s.g.panel("")
		return
	if cmd=="signal":
		w.progress[RESCUE]=1
		s.g.note("Погонщики услышат длинный свист за стенами. Ищи их в сухом русле.",4.)
	elif cmd=="mark":
		w.progress[RESCUE]=2
		s.g.note("Покажи людям безопасный обход и проверь его за воротами.",4.)
	else:return
	install(s.g.locals)
	s.g.panel("")
	s.g.save_game()

static func draw_alarm(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	s.reader._fit(h,"У задних ворот",m.x,m.y+44,590,h.GOLD,h.TITLE,31)
	s.reader._paragraph(h,"Собери людей у створки. Свист выманит погонщиков к руслу. Синие метки вдоль стены дадут вывести людей в обход.",p+Vector2(42,89),574,114)
	var step:int=s.witness.progress.get(RESCUE,0)
	if step==0:
		s.plaza.button(h,m,"arena_signal","Позвать погонщиков",0,265,423.)
		s.plaza.button(h,m,"arena_mark","Отметить обход",0,366,423.)
	else:
		s.plaza.button(h,m,"arena_resume","Продолжить у русла" if step==1 else "Продолжить вдоль стены",0,317,423.)

static func walk_out(s)->bool:
	if not applies(s) or not s.g.wild.active:return false
	var w=s.g.wild
	var phase:int=s.witness.progress.get(RESCUE,0)
	var where:=approach(s)
	if not where.is_finite():return false
	if phase==0:where=w.center(7)+s.g.locals.DOOR
	w.navigate(where,true)
	return true

static func step_out(s):
	if not applies(s) or not s.g.wild.active:return
	var phase:int=s.witness.progress.get(RESCUE,0)
	if phase not in [1,2]:return
	var at:=approach(s)
	if not at.is_finite():return
	var distance:float=s.g.wild.pos().distance_squared_to(at)
	if phase==1 and distance<26.*26. and not s.witness.progress.has(ANSWERED):
		s.witness.progress[ANSWERED]=1
		s.g.wild.packs.ambush(at,["guard","scout"])
	if phase==2 and distance<3. and not s.g.wild.danger():
		s.trace_count=s.trace_needed()
		s.g.note("Пленники вышли за стену по меткам Бомбы.",4.)
		s.g.save_game()

static func credit(s,group:String,remaining:bool):
	if not applies(s) or s.witness.progress.get(RESCUE,0)!=1 or not s.g.wild.active:return
	var at:=approach(s)
	if not at.is_finite() or group!=s.g.wild.packs._quest_key(at):return
	if remaining:
		s.trace_count=mini(s.trace_needed()-1,s.trace_count+1)
	else:s.trace_count=s.trace_needed()
	s.g.note("Погонщик у сухого русла отступил.",3.)
	s.g.save_game()

class Art extends "res://wild/places/atelier.gd":
	func build(mode:int)->Mesh:
		rng.seed=714+mode
		for x:float in [-.67,.67]:
			box(x,.87,0,.167,1.74,.24,BEAM,WOOD)
			box(x,1.31,.055,.216,.22,.27,IRON,METAL)
		box(0,1.71,0,1.62,.192,.24,BEAM,WOOD)
		var raised:=.57 if mode>=0 else .0
		for j in 5:
			var x:=(j-2)*.215
			var point:=Vector3(x,.149+raised,.094)
			rod(point,point+Vector3(.015,1.3,0),.038,IRON,METAL,8,.028)
		if mode in [0,2]:
			box(.52,.145,.18,.31,.288,.38,BRASS,WOOD)
			if mode==2:flag(-.46,1.36,.19,.73,.48,WATER_BLUE)
		else:
			for j in 3:
				var y:=1.22-j*.168
				rod(Vector3(-.58,y,.144),Vector3(-.45,y-.14,.22),.04,IRON,METAL,8)
		return finish()
