extends RefCounted

# All three routes use the ordinary lever. A previous vow changes the
# approach and the counterweight. One decision belongs to Lait, the other
# to the unseen prisoner. A save after the signal must preserve both.
const Figure=preload("res://portraits/figure.gd")
const STOPS=[Vector2(-7,-13)]
const LABELS=["Лаит у ручья"]
const TITLES=["Тихий берег","Первый приказ"]
const LORE=[
	"«Гумунгус, ко мне». Медведь впервые отвернулся от стрел. Лаит всё ещё держит его лапу обеими руками.",
	"«Гумунгус, голос». От рёва ловчие бросили луки. Медведь замолк ещё до того, как Лаит опустил руку."
]
const RACK="roar34_hearth"
const ECHO="roar34_echo"
const PLATES=["Медная","Каменная","Костяная"]
var witness:=false
var opened:=false
var levels:=[0,0,0]
var held:=-1
var reply:=-1
var introduced:=false

func reset():
	witness=false
	opened=false
	levels=[0,0,0]
	held=-1
	reply=-1
	introduced=false

func write(cfg):
	cfg.set_value("saga","roar34",[witness,opened,levels.duplicate(),held,reply,introduced])

func read_save(s,cfg):
	if s.current()!=14 or not s.field.step or s.receipt:return
	var a=cfg.get_value("saga","roar34",[])
	if not a is Array or a.size()!=6:return
	witness=s.oath and is_same(a[0],true)
	if s.oath and not witness:return
	if not is_same(a[1],true) or not a[2] is Array or a[2].size()!=3:return
	var total:=0
	for n in a[2]:
		if not n is int or n not in range(7):return
		total+=n
	if total!=9:return
	opened=true
	levels=a[2].duplicate()
	if levels!=[3,3,3]:
		if a[3] is int and a[3] in range(3) and levels[a[3]]>0:held=a[3]
		return
	if not a[4] is int or a[4] not in [0,1]:return
	reply=a[4]
	introduced=(s.field.bits&1)!=0 and is_same(a[5],true)

func task(s)->String:
	if s.oath and not witness:return RACK if s.promise(14)==0 else "landmark"
	if not opened:return "secret"
	return ECHO if reply<0 else "forest34"

func hint(s)->String:
	match task(s):
		RACK:return "Таверна · проводник у печи"
		"landmark":return "Площадь · белые метки на камне"
		"secret":return "Первый ярус · рычаг решётки"
		ECHO:return "Засов · стук за стеной" if levels==[3,3,3] else "Засов · уравняй отзвук"
	return LABELS[0]+" · первый приказ"

func route(l)->String:
	var key:=task(l.g.saga)
	var cave:=key in ["secret",ECHO]
	if l.g.in_city:return "gate"
	if l.w.active:return "forest34" if key=="forest34" else "depth" if cave else "door"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.region!=4 or l.vault or l.level!=0:return "exit"
	if l.sites.has(key):return key
	if l.kind=="city":
		if key==RACK:return "inn"
		if cave:return "dungeon"
	return "exit"

func target(s)->Vector2:
	var w=s.g.wild
	var l=s.g.locals
	if task(s)=="forest34":
		var key:String=s.field.id(14,0)
		return w.objs[key].pos if w.objs.has(key) else w.center(4)+STOPS[0]
	return w.center(4)+(l.DEPTH if task(s) in ["secret",ECHO] else l.DOOR)

func _awake(l)->bool:
	var s=l.g.saga
	return l.active and l.region==4 and l.level==0 and not l.annex and not l.vault and s.current()==14 and s.field.playing(s)

func _near(s)->bool:
	var l=s.g.locals
	var key:=task(s)
	if key=="forest34":return s.field.nearby(s)==0 and (s.field.bits&1)!=0 and not s.g.wild.danger()
	return _awake(l) and l.near(key) and not l.danger()

func _weights(s)->Array:
	var values:=[6,2,1]
	if witness:values=[5,3,1] if s.promise(14)==0 else [5,2,2]
	if s.traces.get(13)==1:values.reverse()
	return values

func install(l):
	if not l.active or l.region!=4:return
	var s=l.g.saga
	if l.kind=="inn":
		var old:Node=l.root.get_node_or_null(RACK)
		if old:old.free()
		l.sites.erase(RACK)
		if not _awake(l) or task(s)!=RACK:return
		var actor=l.w.Npc.new()
		actor.name=RACK
		l.root.add_child(actor)
		actor.setup("citizen")
		actor.position=Vector3(-5.63,0,-3.46)
		actor.rotation.y=1.07
		l.sites[RACK]={"key":RACK,"title":"Проводник у печи","pos":Vector2(-5.04,-2.83)}
		return
	if l.kind!="dungeon":return
	l.sites.erase(ECHO)
	if not _awake(l) or not l.done("secret") or task(s) not in ["secret",ECHO]:return
	# The latch may have been raised by free exploration before the chapter.
	# The sounding plates are on its handle, never behind the grille.
	if not opened:
		opened=true
		levels=_weights(s)
	l.sites[ECHO]={"key":ECHO,"title":"Пластины у засова","pos":l.sites.secret.pos}

func use(l,key:String)->bool:
	if not _awake(l) or key!=task(l.g.saga) or key not in [RACK,"landmark",ECHO]:return false
	if not _near(l.g.saga):return false
	if key=="landmark":l.g.emit_event("landmark",4)
	if key==RACK:l.g.emit_event("talk",4,"Проводник")
	l.g.saga.field.note=""
	l.g.saga.open()
	return true

func _sound(s,key:String):
	if key=="reset":
		levels=_weights(s)
		held=-1
		return
	if key not in ["plate0","plate1","plate2"]:return
	var n:=int(key.right(1))
	if held<0:
		if levels[n]==0:s.field.note="Пластина уже молчит. Выбери другую."
		else:held=n
	elif held==n:held=-1
	elif levels[n]==6:s.field.note="Сильнее она не выдержит."
	else:
		levels[held]-=1
		levels[n]+=1
		held=-1

func act(s,key:String):
	var l=s.g.locals
	var f=s.field
	if not _near(s):return
	f.note=""
	match task(s):
		RACK,"landmark":
			if key not in ["high","low"]:return
			var raised:bool=s.promise(14)==1
			if (key=="high")!=raised:
				f.note="Эта нить ведёт в петлю. Найди метку над ней." if raised else "Проводник  ·  Тогда вы бы их задушили."
				return
			witness=true
		ECHO:
			if levels!=[3,3,3]:
				_sound(s,key)
				s.g.save_game()
				return
			if key not in ["knock","coin"]:return
			reply=int(key=="coin")
		"forest34":
			if not introduced:
				if key!="listen":return
				introduced=true
				s.g.emit_event("meet",4,"Лаит")
				s.g.emit_event("talk",4,"Лаит")
				s.g.save_game()
				return
			if key not in ["home","roar"]:return
			var side:=int(key=="roar")
			if s.decision not in [-1,side] or reply<0:return
			f.choice[14]=side
			s.trace_count=s.trace_needed()
			s.decision=side
			s.deeds[14]=reply
			f.reset()
			s._resolve()
			s.g.wild.refresh()
			return
		_:return
	install(l)
	s.g.panel("")
	s.g.note(hint(s),4.)
	s.g.save_game()

func button(h,m:Vector2,key:String,label:String,x:int,width:int,y:=286,accent:=true):
	h.button("saga_field_"+key,label,m+Vector2(x,y),width,accent,66)

func _plates(h,s,m:Vector2):
	for i in 3:
		var x:=(i-1)*191
		var tint:Color=Color("86dfc7") if levels[i]==3 else h.GOLD if levels[i]>3 else Color("9ab5e1")
		for n in 6:
			var p:=m+Vector2(x+(n-2.5)*21,192)
			h.draw_rect(Rect2(p-Vector2(8,15),Vector2(16,30)),tint if n<levels[i] else Color("3b444a"))
		s.reader._fit(h,str(levels[i])+" / 3",m.x+x,m.y+229,174,tint,h.BODY,22)
		button(h,m,"plate"+str(i),PLATES[i],x,179,288,held==i)

func draw(h,s,p:Vector2):
	var r=s.reader
	var m:=p+Vector2(329,0)
	var title:=hint(s)
	var body:=""
	var height:=153
	var key:=task(s)
	var puzzle:=false
	if key=="secret" or not _near(s):
		match key:
			RACK:body="Силок снят. У печи в таверне Зелёного леса сушит сапоги проводник. Покажи ему оставшийся обрывок тетивы."
			"landmark":body="В Зелёном лесу на площади у камня остались белые нити. Найди там продолжение тропы Таали."
			"secret":body="Спустись на первый ярус под Зелёным лесом. У рычага отгони стражу и подними решётку. После этого коснись пластин у засова."
			ECHO:body="Пластины на ручке всё ещё дрожат. Вернись к рычагу на первом ярусе, за ним слышны удары."
			_:body="У ручья за воротами лежит Красный Медведь. Подойди к Лаиту, когда вокруг станет безопасно."
	elif key==RACK:
		body="Проводник  ·  Левое ухо белое, правое рыжее. У меня дочка их с зимы кормит. Как ты их вынул? Скажешь — дам клин для засова."
		button(h,m,"low","Дал петлям слабину",-145,280)
		button(h,m,"high","Затянул узел",145,280)
	elif key=="landmark":
		body="На камне белые нити. Одна запуталась в петле. Другая привязана к ветке над ней. Таали показала, как пройти в сумерках. Какую взять на засов?"
		button(h,m,"low","Из петли",-145,280)
		button(h,m,"high","С ветки",145,280)
	elif key==ECHO and levels!=[3,3,3]:
		height=104
		puzzle=true
		title="Дрожь в стене" if not witness else "Клин от проводника" if s.promise(14)==0 else "Белая нить на рычаге"
		body="Коснись двух пластин подряд, чтобы передать удар от первой ко второй. Выведи на каждой по три деления." if held<0 else PLATES[held]+" дрожит. Выбери, куда передать один удар. Повторное касание отменяет выбор."
		_plates(h,s,m)
	elif key==ECHO:
		body="Тишина. С той стороны два раза быстро стучат. Пауза. Снова два удара. Лаит не двигается. Кто же там остался?"
		button(h,m,"knock","Выстучать имя",-145,280)
		button(h,m,"coin","Просунуть жетон",145,280)
	elif not introduced:
		title="Тридцать шестой уровень"
		body="Глеб смотрит на лапу. «Мама всегда говорила, что я не умею слушать. А я просто быстро отвечал». Из камня доносится стук." if s.answers[1]==0 else "Лаит  ·  Я скрыл свой номер, чтобы меня не звали чужим именем. А у него даже имени не спросил. Подожди."
		r._fit(h,"За жердями шевельнулись лучники." if s.traces.get(13)==0 else "Вдалеке звякнуло пустое стремя.",m.x,m.y+217,594,h.GOLD,h.BODY,21)
		button(h,m,"listen","Прислушаться вместе",0,412)
	else:
		title="Первый вдох"
		body="Лаит  ·  Гумунгус. Ты ведь так просил тебя звать? Медведь первым наклоняется к ладони. Воздуха хватит на один приказ."
		for n in 2:
			if s.decision in [-1,n]:button(h,m,"roar" if n else "home","Отпугнуть ловчих" if n else "Увести от стрел",(n*2-1)*145,277)
	r._fit(h,title,m.x,p.y+37,609,h.HIGHLIGHT,h.TITLE,29)
	r._paragraph(h,body,p+Vector2(34,62),590,height)
	if s.field.note!="":r._fit(h,s.field.note,m.x,m.y+354,607,h.GOLD,h.BODY,18)
	button(h,m,"resume","К герою",-202,176,416,false)
	if s.g.wild.active and not s.g.wild.danger():button(h,m,"map","К цели",-14,166,416)
	if puzzle:button(h,m,"reset","Сначала",186,218,416,false)
	elif not witness and not opened:button(h,m,"battle","Обычный путь",186,218,416,false)

func visible(s,item:Dictionary,done:int)->bool:
	if done<0 and reply<0:return false
	var version:=done+2 if done>=0 else int(introduced)
	var root:Node3D=item.node
	if item.get("revision",-1)==version:
		if s.g.wild.pos().distance_squared_to(item.pos)<144.:
			var now:float=s.g.wild.travel_time
			var dt:=clampf(now-item.get("pulse",now),0.,.2)
			item.pulse=now
			if dt>0.:
				root.get_node("Cast_Лаит").animate(dt)
				if version:root.get_node("Cast_Гумунгус").animate(dt)
		return true
	item.revision=version
	item.title=TITLES[done] if done>=0 else LABELS[0]
	for child in root.get_children():child.free()
	var props:=MeshInstance3D.new()
	props.name="RiverReeds"
	props.material_override=s.g.wild.places._material
	props.mesh=Bank.new().make(version)
	root.add_child(props)
	var lait:=Figure.new()
	root.add_child(lait)
	lait.make("Лаит")
	lait.position=Vector3(-.94,0,-.512)
	lait.rotation.y=1.06
	var bear:=Figure.new()
	root.add_child(bear)
	bear.make("Гумунгус")
	bear.position=Vector3(.88,0,-.71)
	bear.rotation.y=2.38 if done==1 else -.62
	if version==0:
		bear.rotation.z=-PI*.5
		bear.position+=Vector3(-.652,.581,-.574)
	elif done==1:bear.head.rotation.x=-.34
	return true

class Bank extends "res://wild/places/atelier.gd":
	func make(version:int)->Mesh:
		rng.seed=34140
		for i in 10:
			var offset:=-1.211+i*.273
			var delta:=Vector3(offset,.032,-1.632+.166*sin(i*1.14))
			var q:=delta+Vector3(.276,0,.166*(sin((i+1)*1.14)-sin(i*1.14)))
			for j in 3:
				var a:=delta+Vector3(.0,0,-j*.14)
				var b:=q+Vector3(.0,0,-j*.14)
				face([a,b,b+Vector3.FORWARD*.14,a+Vector3.FORWARD*.14],vary(WATER_BLUE),WATER)
			if i in [0,1,9]:
				for j in 4:
					var at:=delta+Vector3(.055*j,0,.031*j)
					rod(at,at+Vector3(-.083+.044*j,.41+.067*sin(j),.02),.018,PINE,CLOTH,5,.006)
		band(0,-.231,.041,.211,.134,BRASS,METAL,11)
		jewel(0,.213,-.231,.159,IVORY if version==0 else WATER_BLUE,LIGHT)
		if version==2:lantern(-1.472,-1.618,.041,.74)
		for i in 4:
			var base:=Vector3(-1.306,.056,-1.256+i*.221)
			var arrow:=Vector3(.134,.687,.136) if version!=3 else Vector3(.512,.084,.062)
			rod(base,base+arrow,.026,OAK,WOOD,6)
			rod(base+arrow*.8,base+arrow,.059,ROSE,CLOTH,6,.028)
		return finish()
