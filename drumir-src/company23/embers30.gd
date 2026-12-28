extends RefCounted
## A promise by the fire belongs to one hero. Travelling alone leaves it pending.
const MEL=1
const SMITH=2
const CHOICE="waning30"
var verdict:=-1
var absent:=-1
const March=preload("march.gd")
var cast:=March.new()
var beat:=-1
var came_back:=false

func stage(a,ids:Array):
	var g=a.g
	var t=g.trail
	var at:Vector2=g.xz(a.fire.position)
	var here:Vector2=a.w.pos()
	var axis:=here.direction_to(at)
	for j in ids.size():
		var id:int=ids[j]
		var sign_side:float=-1. if j==0 else 1.
		for deg in [58,76,95,115,137,153,179]:
			var seat:Vector2=at+axis.rotated(deg*sign_side)*1.32
			if not a.w.data.land(seat) or not a.w.valid(seat,.43) or a.w.scenery.slope(seat).length()>.37:continue
			if seat.distance_to(here)<1.08:continue
			if Rect2(a.POINTS[1]-Vector2(2.07,2.24),Vector2(4.14,2.43)).has_point(seat):continue
			if seat.distance_to(a.POINTS[0])<.72 or seat.distance_to(a.POINTS[2])<1.04:continue
			if cast.members.has(MEL) and g.xz(cast.members[MEL].node.position).distance_to(seat)<1.23:continue
			cast._spawn(t,id,seat)
			var m:Dictionary=cast.members[id]
			var look:=seat.direction_to(at)
			m.node.rotation.y=atan2(look.x,look.y)+(PI if id==MEL else 0.)
			m.node.position=g.floor_pos(seat)
			m.look=look
			m.spoken=t.choice(5)>=0
			break
	if not cast.members.is_empty():
		var target:Vector3=a.fire.position+Vector3.UP*.96
		# The hero speaks from behind the camera. Center the two listeners in the free area.
		a.hide_rider()
		if ids.size()==1:target=target.lerp(cast.members[ids[0]].node.position+Vector3.UP*1.06,.52)
		g.camera.position=target+Vector3(-axis.x*5.34,2.54,-axis.y*5.34)
		g.camera.look_at(target)
		g.camera.translate_object_local(Vector3(1.34,-.07,0))
	animate(.016)

func animate(dt:float):
	for i in cast.members:
		var m:Dictionary=cast.members[i]
		if not is_instance_valid(m.node):continue
		m.act=maxf(0.,m.act-dt)
		if i==MEL:March.Signals.animate(m,i,dt,false)
		else:March.Relief.animate(m,i,dt,false)

func fresh():
	cast.clear()
	verdict=-1
	absent=-1
	beat=-1
	came_back=false

func write(cfg:ConfigFile):
	if verdict<0:return
	cfg.set_value("chronicle",CHOICE,verdict)
	cfg.set_value("chronicle","returned30",int(came_back))

func read_save(cfg:ConfigFile,known:bool):
	fresh()
	if not known:return
	var v=cfg.get_value("chronicle",CHOICE,-1)
	if not v is int or v not in [0,1,2]:return
	verdict=v
	if verdict==2:return
	came_back=is_same(cfg.get_value("chronicle","returned30",0),1)
	if not came_back:absent=[SMITH,MEL][verdict]

func can_open(c)->bool:
	return verdict>=0 or (c.has(MEL) and c.has(SMITH))

func marker()->String:
	return "у будки старой пошлины" if absent==SMITH else "у весла с синей лентой"

func title()->String:
	if verdict<0:return "Спор"
	return "Поиски" if absent>=0 else "Память"

func near(a)->bool:
	if absent<0:return false
	return a.w.pos().distance_to(a.POINTS[1 if absent==SMITH else 0])<=5.

func release(a):
	a.g.trail.speech.stop()
	cast.clear()
	if is_instance_valid(a._hidden_hero):
		a._hidden_hero.show()
		a._hidden_hero=null
	if is_instance_valid(a.fire):a._focus(a.g.hero.position.lerp(a.fire.position,.5),false)

func close(a):
	if beat>=0:release(a)
	beat=-1

func _lines(a)->Array:
	var t=a.g.trail
	var mute:bool=t.choice(5)<0
	var safe:bool=a.g.locals.marks.has("bell29/rescue")
	if absent>=0:
		if not near(a):return [[-1,"На золе начерчена дорога к западным воротам Ясного города.","Разбей лагерь "+marker()+"."]]
		if absent==SMITH:return [[SMITH,"Нашёл в колее сынов гвоздь. Узнал по сбитой шляпке.","У меня дрогнули руки. Возьми второй конец оси."]]
		return [[MEL,"[Мел показывает треснувшую доску с отпечатком детской пятки.]" if mute else "Снял его с настила. Смотри, сапожок в щели остался.","[Протягивает тебе конец страховочной верёвки.]"]]
	if verdict>=0:
		var s:String=["Кузнец вернулся с гвоздём сына. Теперь проверяем каждую ось.","На весле висит башмачок. Мел вывел мальчика за руку.","Под пустой тележкой сломались две доски. Мы их заменили."][verdict]
		return [[-1,s,"Никто из детей не вышел на мост первым." if verdict!=1 else "С тех пор к перилам привязана верёвка."]]
	var first:String="Тот мальчишка из семерых говорит, что знает настил." if safe else "Мальчишка с переправы хочет провести нас по настилу."
	return [
		[SMITH,first,"Мой сын ждёт лекарство на другом берегу."],
		[MEL,"[Мел ставит на щепку детский башмачок. Щепка ломается.]" if mute else "Ива тоже знала дорогу. А доски не знают, кто по ним идёт.","[Прячет башмачок за спину.]"],
		[SMITH,"Сам бы пошёл. Но подо мной и под телегой мост просядет.","Кто первым проверит настил?"]]

func cue(a,id:int):
	if not cast.members.has(id):return
	var m:Dictionary=cast.members[id]
	var at:Vector2=a.g.xz(a.fire.position)
	if id==MEL:March.Signals.cue(m,at,true)
	else:March.Relief.cue(m,at,true)

func _speak(a):
	var t=a.g.trail
	t.speech.stop()
	var row:Array=_lines(a)[beat]
	cue(a,row[0])
	if row[0]<0 or (row[0]==MEL and t.choice(5)<0):return
	t.speech.say(t,row[1],t.company.name_of(row[0]))

func _decide(a,n:int):
	var c=a.g.trail.company
	verdict=n
	close(a)
	if n<2:
		absent=[SMITH,MEL][n]
		c.detach(absent)
		a.companion=c.party[0] if not c.party.is_empty() else -1
		a.note=c.name_of(absent)+" ушёл "+("искать путь для сына." if n==0 else "вслед за ребёнком.")+" Ищи его "+marker()+"."
	else:
		a.note="Под пустой тележкой хрустнула доска. Кузнец достал молоток. Мел принёс гвозди."
	a.g.save_game()

func command(a,key:String)->bool:
	if a.scene!=3 or not is_instance_valid(a.fire):return false
	var c=a.g.trail.company
	if beat<0:
		if key!="wander28_debate" or not can_open(c):return false
		a.note=""
		beat=0
		stage(a,[MEL,SMITH] if verdict<0 else ([absent] if near(a) else []))
		_speak(a)
	elif key=="wander28_back":close(a)
	elif verdict<0 and can_open(c):
		if beat<2 and key=="wander28_fireline"+str(beat):
			beat+=1
			_speak(a)
		elif beat==2:
			for i in 3:
				if key=="wander28_fate"+str(i):
					_decide(a,i)
					break
	elif key=="wander28_rejoin" and near(a):
		close(a)
		a.note=c.name_of(absent)+" снова ждёт в лагере. Выбери его в разделе «Спутники»."
		absent=-1
		came_back=true
		a.g.save_game()
	a.g.hud.queue_redraw()
	return true

func draw(a,h,c:Vector2):
	var atlas=a.w.atlas
	var row:Array=_lines(a)[beat]
	var person:String=a.g.trail.company.name_of(row[0]) if row[0]>=0 else "Угли"
	h.words("ПЕРВЫЙ ШАГ    /    "+a.g.watch.clock(),c+Vector2(0,-274),18,h.GOLD)
	atlas._fit(h,person,c+Vector2(0,-217),484.,42,h.IVORY,true)
	atlas._divider(h,c-Vector2(0,177),216.)
	atlas._two_lines(h,row[1],c+Vector2(0,-125),485.,22,h.IVORY)
	atlas._two_lines(h,row[2],c+Vector2(0,-58),484.,19,h.BLUE)
	if verdict<0:
		if beat<2:h.button("wander28_fireline"+str(beat),"Дальше",c+Vector2(0,89),450,true,65)
		else:
			for i in 3:
				h.button("wander28_fate"+str(i),["Взрослые пойдут в обход","Позвать мальчика первым","Пустить пустую тележку"][i],c+Vector2(0,11+i*74),460,i==2,62)
	elif near(a):
		h.button("wander28_rejoin","Вместе поднимем ось" if absent==SMITH else "Привязать верёвку",c+Vector2(0,82),450,true,65)
	h.button("wander28_back","К костру",c+Vector2(0,255),450,false,65)
