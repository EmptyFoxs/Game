extends RefCounted

# All three activities are local. Neither the atlas nor the campaign journal
# gets a destination. The natural shoreline remains the embarkation boundary.
const Deck=preload("res://wander28/pier_deck.gd")
const Hamlet=preload("res://wander28/pier_hamlet.gd")
const Boy=preload("res://wander28/pier_cast.gd")
const PierPanel=preload("res://wander28/pier_panel.gd")
const ORIGIN=Vector2(-246,12)
const PARCEL=Vector3(1.45,.382,.008)
const DOCK=13
const BOY=14
const NEST=15
const POS=[Vector2(-241.25,15.5),Vector2(-232.22,8.),Vector2(-238,8.48)]
const KEYS=["pier28_dock","pier28_lenka","pier28_swallow"]
const LABELS=["Старая пристань","Лёнька","Под гнездом"]
const ROUTES=["","Парус Стеши","Медные штыри","Спасательный трос"]
const TRAIL="От Медного Лога иди на запад, в обход леса с юга. На берегу ищи белые рубашки."
const ROCKS=[0,2,1,0,2]
var repair:=0
var work:=0
var left:=0
var right:=0
var pins:=0
var lane:=1
var step:=0
var story:=0
var found:=false
var answer:=0
var day:=0
var paid:=false
var beat:=0
var keepsake:MeshInstance3D
var deck
var hamlet
var boy
var _base:Node3D
var _quality:=-1
var _last:=-1
var _panel:=PierPanel.new()

func reset():
	repair=0
	story=0
	found=false
	answer=0
	day=0
	paid=false
	beat=0
	_clear_work()

func _clear_work():
	work=0
	left=0
	right=0
	pins=0
	lane=1
	step=0

func write(cfg:ConfigFile):
	for key in ["repair","work","left","right","pins","lane","step","story","found","answer","day","paid"]:
		cfg.set_value("explore","pier28_"+key,get(key))

func _value(cfg:ConfigFile,key:String,hi:int,fallback:=0)->int:
	var x=cfg.get_value("explore","pier28_"+key,fallback)
	return x if x is int and x>=0 and x<=hi else fallback

func read_save(cfg:ConfigFile,signal_id:int):
	reset()
	repair=_value(cfg,"repair",3)
	# A rope crossing made before the signal remains a rope crossing.
	if repair in [1,2] and signal_id!=repair:repair=0
	if not repair:
		work=_value(cfg,"work",3)
		if work in [1,2] and work!=signal_id:work=0
		match work:
			1:
				left=_value(cfg,"left",5)
				right=_value(cfg,"right",5)
			2:pins=_value(cfg,"pins",7)
			3:
				lane=_value(cfg,"lane",2,1)
				step=_value(cfg,"step",ROCKS.size()-1)
	story=_value(cfg,"story",2)
	found=is_same(cfg.get_value("explore","pier28_found",false),true)
	if not found or not repair:return
	var when:=_value(cfg,"day",999999999)
	if when<1:return
	answer=_value(cfg,"answer",2)
	if answer:
		day=when
		paid=is_same(cfg.get_value("explore","pier28_paid",false),true)

func anchors(w,k:Vector2i,items:Array):
	if k!=w.cell(ORIGIN):return
	for i in 3:
		items.append({"kind":"pier28","key":KEYS[i],"title":LABELS[i],"site":DOCK+i,"pos":POS[i]})

func plant(w,k:Vector2i,section:Node3D,solid:Array):
	if k!=w.cell(ORIGIN):return
	_base=Node3D.new()
	_base.name="NetYards28"
	section.add_child(_base)
	_base.global_position=Vector3(ORIGIN.x,0.,ORIGIN.y)
	_quality=w.g.detail_quality()
	deck=Deck.new()
	hamlet=Hamlet.new()
	deck.build(w,_base,solid,_quality,repair)
	keepsake=MeshInstance3D.new()
	keepsake.name="AtTheLanding28"
	keepsake.visibility_range_end=32.
	_base.add_child(keepsake)
	keepsake.hide()
	hamlet.build(w,_base,solid,_quality,repair,found)
	solid.append(Vector3(Boy.SPOT.x,Boy.SPOT.y,.35))
	solid.append(Vector3(Boy.NINA.x,Boy.NINA.y,.30))
	_last=-1
	_cast(w)
	update(w,0.)

func _cast(w):
	var prev:=_base.get_node_or_null("Fisher")
	if prev:
		_base.remove_child(prev)
		prev.queue_free()
	var cast:=Node3D.new()
	cast.name="Fisher"
	_base.add_child(cast)
	boy=Boy.new()
	boy.build(w,cast,_quality)

func update(w,dt:float):
	if not is_instance_valid(_base) or not _base.is_visible_in_tree():return
	var quality:int=w.g.detail_quality()
	if quality!=_quality:
		_quality=quality
		_cast(w)
	var v=w.wander.village
	var delivered:bool=v.fourth.state==v.fourth.SENT
	if delivered and not keepsake.visible:
		keepsake.mesh=v.House.keepsake(v.ending)
		keepsake.material_override=v.House.make_finish()
		var shirt:bool=v.ending==1
		var centre:Vector3=v.House.Trade.SHIRT_AT if shirt else v.House.Trade.PINS_AT
		keepsake.scale=Vector3.ONE*1.5
		keepsake.position=Deck.OFFSET+PARCEL-Vector3(centre.x,keepsake.mesh.get_aabb().position.y,centre.z)*1.5
	keepsake.visible=delivered
	var morning:=dawn(w.wander)
	var state:=(_quality<<6)|(repair<<4)|(answer<<2)|(int(found)<<1)|int(morning)
	if _last!=state:
		deck.set_state(_quality,repair)
		hamlet.set_state(_quality,repair,found,answer!=0)
		deck.fourth(answer==1)
		boy.pair(answer==2)
		boy.dawn(answer if morning else 0)
		_last=state
	if w.pos().distance_squared_to(ORIGIN)>44.*44.:return
	deck.tick(dt)
	boy.tick(dt,w.pos(),w.wander.scene==BOY,repair,found,delivered)

func reaches(w,id:int)->bool:
	if id<DOCK or id>NEST or not w.active or w.sail():return false
	var i:=id-DOCK
	if not w.objs.has(KEYS[i]) or not is_instance_valid(_base):return false
	var p:Vector2=w.pos()
	return p.distance_squared_to(POS[i])<=w.DIST*w.DIST and w.data.land(p) and w.clear(p,POS[i])

func hint(a)->String:
	if answer:
		if paid:return "Лёнька и Нина встречают лодки вместе. Мастерская работает." if a.village.paid else "В Сетных Дворах дети встречают лодки вместе."
		return "Вернись к Лёньке после рассвета. На суше можно разбить лагерь."
	if not repair:return "Сломана сходня под тремя рубашками. От домов иди к воде на юго-запад."
	if not found:return "К северо-востоку от сходни две перевёрнутые лодки. Под гнездом спрятано письмо."
	return "Отдай письмо Лёньке. У гнезда посмотри на восток. Рыжая шапка, синяя куртка."

func _aim(a,center:Vector3,offset:Vector3):
	var camera:Camera3D=a.g.camera
	camera.position=center+offset
	camera.look_at(center)
	camera.translate_object_local(Vector3(2.*tan(deg_to_rad(camera.fov*.5))*offset.length()*.405,0.,0.))

func open(a):
	a.hide_rider()
	a.w.places.set_focus(Vector2(10000.,10000.))
	beat=0
	update(a.w,0.)
	match a.scene:
		DOCK:
			if keepsake.visible:parcel_view(a)
			else:_aim(a,Vector3(-246,2.05,16.2),Vector3(-4.1,3.75,11.75))
		BOY:
			_frame(a)
			_speak(a)
		NEST:_nest(a)

func parcel_view(a):
	_aim(a,_base.global_position+Deck.OFFSET+PARCEL+Vector3.UP*.12,Vector3(-.28,2.05,1.10))

func _frame(a):
	if dawn(a):
		_aim(a,boy.actor.global_position+Vector3(.43,1.07,.01),Vector3(.11,.19,3.43))
		return
	var close_up:=story>0 or found
	_aim(a,boy.actor.global_position+Vector3(-.05,1.10 if close_up else .91,0.),Vector3(-.33 if beat%2 else .29,.22,2.42 if close_up else 3.56))

func _nest(a):
	if found:_aim(a,Vector3(-238.04,1.38,7.96),Vector3(.44,.34,1.98))
	else:_aim(a,Vector3(-238,1.89,7.55),Vector3(1.58,1.54,5.75))

func _sunrise(a)->int:
	return maxi(1,a.g.watch.day()-int(a.g.watch.hour()<6.))

func dawn(a)->bool:
	return answer!=0 and (paid or _sunrise(a)>day)

func line(a)->Array:
	if answer:
		if dawn(a):
			if a.village.fourth.state==a.village.fourth.SENT:
				return ["Мы с Нинкой уговорились. Я считаю тех, кто в лодке, она — тех, кто ждёт.",
					"Моё имя на рукаве. Теперь я и своё место считаю." if answer==1 else "Две ласточки у нас. Теперь для каждого на берегу место держим."]
			return ["Нинка меня в пять утра растолкала. «Считать будем!» Мы теперь каждую лодку вдвоём встречаем.",
				"Она нашила на четвёртый рукав моё имя." if answer==1 else "На её куртке моя птица. На моей — её. Видишь?"]
		return ["Нина увидит из окна, как я подниму четвёртую рубашку. А если спросит, я всё расскажу." if answer==1 else "Свою ей отдам. А её ласточку вот сюда пришью. Сердце колотится, будто она уже летит.",
			"[Он расправляет рукав.]" if answer==1 else "[Лёнька прикладывает птицу к сердцу.]"]
	if found and repair:
		return ["«Я нас четверых считала». А я думал, она спала в лодке. Как же мне ей ответить?",
			"[Он читает записку второй раз. Смотрит на три рубашки над сходней.]"]
	if story:
		if beat==1:
			if a.village.promised==1:return ["Домна учит Нинку шить. На первом стежке говорит «Держи конец». И не отпускает.",hint(a)]
			if a.village.promised==2:return ["Стеша с мамой вдвоём мостки мерили. А я-то думал, взрослые на руках друг друга не носят.",hint(a)]
			return ["Стеша вернулась за мной в темноте. Я всю ночь свистел, как ласточка. Теперь горло болит.",hint(a)]
		return ["Нас было четверо. Я сказал «трое». В лодке больше мест не было. Нинка села, а я остался." if story==1 else "Сестре вырезал. Пока она спала, я её в лодку отнёс. Сам ещё ночь просидел на острове.",
			"Нинка прячет письма под гнездом. Потяни за перо. Вдруг и мне там что-нибудь есть?" if not found else hint(a)]
	return ["Видишь три рубашки на мачте? Когда горела верфь, Стеша спросила, сколько нас на острове.",
		"[Паренёк крутит за ножку деревянную ласточку.]" if not found else "[Лёнька узнаёт почерк на свёртке.]"]

func _speak(a):
	boy.begin_line()
	a.g.trail.speech.say(a.g.trail,line(a)[0],"Лёнька")

func command(a,cmd:String):
	if not reaches(a.w,a.scene) or a.g.hp<=0 or a.g.stable.is_mounted():return
	if not cmd.begins_with("wander28_pier_"):return
	var op:=cmd.trim_prefix("wander28_pier_")
	a.note=""
	match a.scene:
		DOCK:
			if repair:
				var job=a.village.fourth
				if op=="deliver" and job.state==job.PACKED:
					job.state=job.SENT
					update(a.w,0.)
					parcel_view(a)
					a.g.save_game()
					a.g.sound.play("chime")
				return
			if not work:
				if op=="cloth" and a.village.ending==1:work=1
				elif op=="iron" and a.village.ending==2:work=2
				elif op=="rope":work=3
				else:return
			elif op=="undo":_clear_work()
			elif advance(op):
				repair=work
				_clear_work()
				a.g.sound.play("chime")
				a.note="Сходня на месте. Пристань открыта."
		NEST:
			if found or op!="feather":return
			found=true
			_nest(a)
			a.g.sound.play("loot")
		BOY:
			if answer:
				if op!="gift" or paid or not dawn(a):return
				paid=true
				a.w.gain(20,8,[0,0,0,0,1])
				a.note="20 опыта, 8 серебра и речной кристалл."
				return
			if found and repair and op in ["flag","pair"]:
				answer=1 if op=="flag" else 2
				day=_sunrise(a)
			elif not (found and repair) and not story and op in ["count","bird"]:
				story=1 if op=="count" else 2
			elif story and not (found and repair) and op=="next" and not beat:beat=1
			else:return
			_frame(a)
			_speak(a)
	update(a.w,0.)
	a.g.save_game()

# Tension transfers between two sheets. A clamp changes adjacent pins.
# The raft instead has to pick a course across five rows of rocks.
func advance(op:String)->bool:
	match work:
		1:
			if op=="port":
				left=mini(5,left+2)
				right=maxi(0,right-1)
			elif op=="starboard":
				right=mini(5,right+2)
				left=maxi(0,left-1)
			return left==4 and right==4
		2:
			match op:
				"pin0":pins^=3
				"pin1":pins^=7
				"pin2":pins^=6
			return pins==5
		3:
			var dir:=["west","ahead","east"].find(op)
			if dir==-1:return false
			if lane+dir-1 not in [0,1,2]:return false
			lane+=dir-1
			if lane==ROCKS[step]:
				step=0
				lane=1
				return false
			step+=1
			return step==ROCKS.size()
	return false

func draw(a,h,c:Vector2):
	_panel.draw(self,a,h,c)
