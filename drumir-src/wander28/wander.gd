extends RefCounted

const Props=preload("res://wander28/set.gd")
const Survey=preload("res://wander28/survey.gd")
const Visitors=preload("res://wander28/visitors.gd")
const Reunion=preload("res://wander28/reunion.gd")
const PAGE="wander28"
const POINTS=[Vector2(-16,7),Vector2(-27,2),Vector2(-45,1)]
const SIGNS=["Синяя лента","Старая пошлина","Бронзовый колокол"]
const TALK=[
	"Мёрзлую верёвку не режь. Отогрей в ладонях, и узел сам покажет, куда тянули.",
	"[Мел ставит две кружки рядом. Под одну прячет уголёк. Издалека обе кажутся тёплыми.]",
	"Две ложки вырезал один мастер. На второй пропил под левый палец. Я сыну такую делал.",
	"Они уходили не вместе. В одной чашке молоко с плёнкой. В другой давно пророс овёс.",
	"Слышишь, как ложка стучит о котелок? Если ответят, дай им закончить. Там всё ещё ждут смену."]
var g
var w
var visitors:=Visitors.new()
var reunion:=Reunion.new()
var grotto=preload("res://wander28/grotto.gd").new()
var pier=preload("res://wander28/pier.gd").new()
var village=preload("res://wander28/village.gd").new()
var _reunited:=false
var _on_duty:=false
var _clue_told:=false
var _hidden_hero:Node3D
var _hidden_mount:Node3D
var survey:=Survey.new()
var clues:=0
var result:=0
var last_meal:=-1
var scene:=-1
var note:=""
var fire:Node3D
var companion:=-1
var _meshes:={}
var _sign_material:ShaderMaterial
var _before:Transform3D
var _night:=false

func fresh():
	survey.fresh()
	reunion.reset()
	grotto.reset()
	village.reset()
	pier.reset()
	_reunited=false
	_on_duty=false
	clues=0
	result=0
	last_meal=-1
	clear()

func clear():
	if scene==3:
		g.trail.company.vows.close(self)
		g.trail.company.mercy.close(self)
		g.trail.company.embers.close(self)
	if scene in [9,10,11,12]:village.close(self)
	if scene>=pier.DOCK and w.active:w.places.set_focus(w.pos())
	if scene==8 and grotto.channel_at(self)!=null:
		var actor=grotto.channel_at(self).get_node("Domna")
		actor.attend(0.,false,false,"market")
		actor.distant=true
	if is_instance_valid(_hidden_hero):_hidden_hero.show()
	_hidden_hero=null
	if is_instance_valid(_hidden_mount):_hidden_mount.show()
	_hidden_mount=null
	if scene in [0,1] and reunion.audience(self):cue(-1)
	reunion.close()
	grotto.close()
	if is_instance_valid(fire):
		fire.hide()
		fire.queue_free()
	fire=null
	scene=-1
	note=""
	companion=-1
	_clue_told=false

func read_save(cfg:ConfigFile):
	fresh()
	survey.read_save(cfg)
	for i in w.known:
		if i is int and i>=0 and i<w.count() and w.visited(i):
			survey.reveal(w.data.pixel(w.center(i)),false)
	clues=clampi(int(cfg.get_value("explore","ferry28",0)),0,3)
	var lamp=cfg.get_value("explore","light28",0)
	if lamp is int and lamp in [1,2]:result=lamp
	reunion.read_save(cfg,result)
	grotto.read_save(cfg)
	village.read_save(cfg)
	pier.read_save(cfg,village.ending)
	village.fourth.read_save(cfg,village,pier)
	last_meal=clampi(int(cfg.get_value("explore","stew28",-1)),-1,1000000000)

func write(cfg:ConfigFile):
	survey.write(cfg)
	reunion.write(cfg)
	grotto.write(cfg)
	village.write(cfg)
	pier.write(cfg)
	cfg.set_value("explore","ferry28",clues)
	cfg.set_value("explore","light28",result)
	cfg.set_value("explore","stew28",last_meal)

func anchors(k:Vector2i,c:Vector2,specials:Array,items:Array):
	grotto.anchors(w,k,items)
	village.anchors(w,k,items)
	pier.anchors(w,k,items)
	for i in POINTS.size():
		var p:Vector2=POINTS[i]
		if w.cell(p)!=k:continue
		specials.append(p-c)
		items.append({"key":"ferry28_"+str(i),"pos":p,"kind":"ferry28","title":SIGNS[i],"site":i})

func prop(parent:Node3D,id:int,lit:=false):
	var key:=2*id+int(lit)
	if not _meshes.has(key):_meshes[key]=Props.new().build(id,lit)
	var mesh:=MeshInstance3D.new()
	mesh.mesh=_meshes[key]
	# The town wall shader normally cuts a hole between the eye and the
	# rider. Tiny signs and evidence should remain legible at arm's length.
	if id>=5:
		if not _sign_material:
			_sign_material=w.places._material.duplicate()
			_sign_material.set_shader_parameter("focus",Vector2(10000.,10000.))
		mesh.material_override=_sign_material
	else:mesh.material_override=w.places._material
	mesh.visibility_range_end=42.
	parent.add_child(mesh)
	return mesh

func build(item:Dictionary,parent:Node3D):
	var i:int=item.site
	prop(parent,i,i==2 and lit())
	if i==1 and result==1:prop(parent,4).position=Vector3(-1,0,1)
	if i==0 and result==2:prop(parent,4).position=Vector3(1.48,0,-.17)

	if grotto.choice and i==2-grotto.choice:
		var channel=prop(parent,10+grotto.choice)
		channel.name="Spring28"
		channel.position=Vector3(1.95,0.,.54) if i==1 else Vector3(-1.38,0.,.83)
		grotto.plant(w,channel)
	if village.ending and i==village.site(self):
		village.family.build(w,parent,grotto.choice,village.ending,village.reunited(self))
	if not reunion.ready(self):return
	if i==2-result:
		visitors.build(w,parent,result)
		if reunion.tied:
			var id:int=5+result*2+reunion.request-1
			var detail=prop(parent,id)
			detail.name="Aftermath28"
			detail.position=[Vector3(0,.76,-.85),Vector3(-1.6,.1,-.38),Vector3(-1.8,0,-.32),Vector3(-1.58,0,.4)][id-7]
	elif i==result-1 and reunion.tied:
		var marker=prop(parent,4+reunion.request,i==1)
		marker.name="Knot28"
		marker.position=Vector3(1.48,0,.51) if i==1 else Vector3(-.84,0,.29)

func rebuild():
	_reunited=village.reunited(self)
	_on_duty=reunion.ready(self)
	_night=lit()
	for i in POINTS.size():
		var item=w.objs.get("ferry28_"+str(i))
		if item==null:continue
		for child in item.node.get_children():
			item.node.remove_child(child)
			child.queue_free()
		build(item,item.node)

func lit()->bool:
	return result==0 and (g.watch.night() or w.climate._rain>.35)

func tick(p:Vector2):
	survey.reveal(w.data.pixel(p))
	if _night!=lit() or _on_duty!=reunion.ready(self) or _reunited!=village.reunited(self):
		rebuild()

func camp_reason()->String:
	if village.Site.inside(w.pos()):return "Выйди из дома, чтобы развести костёр."
	if w.sail() or not w.data.land(w.pos()):return "Выбери сухой берег."
	if g.stable.is_mounted():return "Сначала спешься."
	if w.danger() or g.state in ["attack","dodge","block"]:
		if w.pos().distance_to(POINTS[1])<6.:return "Погоня! Отойди к веслу и вернись с востока."
		return "Сначала выйди из боя."
	if w.pos().distance_to(w.center(w.region(w.pos())))<14.:return "Выйди за ворота, хотя бы на 14 м от площади."
	if not campsite().is_finite():return "Здесь тесно для костра. Отойди на пару шагов."
	return ""

func campsite()->Vector2:
	var company=g.trail.company
	var room:bool=company.embers.can_open(company) or company.mercy.can_open(self) or company.vows.can_open(company)
	var fallback:=Vector2.INF
	for i in 12:
		var p:Vector2=w.pos()+Vector2(-1.28,-.43).rotated(i*TAU/12.)
		if not w.data.land(p) or not w.valid(p,.91) or w.scenery.slope(p).length()>.35:continue
		var open:=true
		for item in w.objs.values():
			if item.node.visible and item.pos.distance_squared_to(p)<1.9:open=false;break
		if not open:continue
		if not room:return p
		if not fallback.is_finite():fallback=p
		# Leave the table and side rails of the toll house clear for the cast.
		if p.distance_to(POINTS[1]+Vector2(0,-.82))<3.32:continue
		if p.distance_to(POINTS[0])<2.26 or p.distance_to(POINTS[2])<2.3:continue
		if w.valid(p,1.8):return p
	return fallback

func hint()->String:
	if scene in [3,4]:
		if village.paid and village.fourth.state==village.fourth.PACKED:return village.hint(self)
		if w.pos().distance_squared_to(pier.ORIGIN)<32.*32. or (pier.found or pier.story or pier.repair) and not pier.paid:return pier.hint(self)
		if village.paid and not pier.paid:return pier.TRAIL
	if scene in [3,4] and (village.ending or village.evidence or w.pos().distance_to(village.Site.HOME)<10.):return village.hint(self)
	if grotto.choice and (not result or reunion.tied) and scene in [3,4]:return grotto.outcome()
	if grotto.opened and not grotto.choice and scene in [3,4]:return "За водопадом у западных ворот открыт проход. Осмотри ларец в глубине грота."
	if reunion.ready(self):return reunion.hint(self)
	if result==1:return "В будке можно отдохнуть. Вернись завтра, когда к огню выйдут лодочники."
	if result==2:return "Фонарь открыл окрестности на карте. Вернись завтра к веслу с синей лентой."
	if clues&2:return "От будки пройди ещё 18 м на запад. Ночью или в дождь внутри колокола видно зелёное стекло."
	if clues&1:return "Примерно в 12 м к западу от весла стоит будка сборщика пошлины. На столе две чашки."
	return "За западными воротами Ясного города к веслу привязана синяя лента. Ищи чуть южнее дороги."

func arrive(id:int):
	if g.hp<=0 or not w.active:return
	if id>=pier.DOCK:
		if not pier.reaches(w,id):return
		if g.stable.is_mounted():
			g.note("Спешься у пристани.",2.)
			return
	elif id>=9:
		if not village.reaches(w,id):return
		if g.stable.is_mounted():
			g.note("Спешься у дома.",2.)
			return
	if id in [6,7]:
		if not grotto.reaches(w,id):return
		if g.stable.is_mounted():
			g.note("Спешься у воды.",2.)
			return
	w.stop_walk()
	scene=id
	note=""
	_before=g.camera.transform
	if id==3:
		var reason:=camp_reason()
		if not reason.is_empty():
			scene=4
			note=reason
		else:
			var p:=campsite()
			fire=Node3D.new()
			fire.name="TrailHearth"
			w.root.add_child(fire)
			fire.position=g.floor_pos(p)
			w.places.prop("hearth",fire)
			prop(fire,3)
			var party:Array=g.trail.company.party
			companion=party[0] if not party.is_empty() else -1
			_focus(g.hero.position.lerp(fire.position,.5),false)
	elif id<3:
		_focus(g.floor_pos(POINTS[id]),false)
		if id<2:
			clues|=1<<id
			g.save_game()
	g.panel(PAGE)
	if scene>=pier.DOCK:
		pier.open(self)
		return
	if scene>=9:
		village.open(self)
		return
	if scene in [6,7]:
		hide_rider()
		grotto.begin(self)
		return
	if reunion.audience(self) or reunion.errand(self):
		# Keep both speakers in the left part of the frame on a narrow phone.
		var at:Vector3=g.floor_pos(POINTS[id])
		at+=Vector3(.1,1.17,.03) if id==1 else Vector3(-.06,1.04,.65)
		hide_rider()
		if reunion.errand(self):
			at=g.floor_pos(POINTS[id])+Vector3(.87 if id==1 else -.41,1.09,.32)
		g.camera.position=at+(Vector3(1.48,1.38,4.76) if reunion.audience(self) else Vector3(1.15,1.24,4.12))
		g.camera.look_at(at)
		g.camera.translate_object_local(Vector3(1.15,0.,0.))
		if reunion.audience(self):reunion.begin(self)

func hide_rider():
	if g.hero.visible:
		_hidden_hero=g.hero
		g.hero.hide()
	var steed=g.stable.steed
	if steed and is_instance_valid(steed.mount) and steed.mount.visible:
		_hidden_mount=steed.mount
		_hidden_mount.hide()

func cue(who:int):
	var site=w.objs.get("ferry28_"+str(scene))
	if site and is_instance_valid(site.node):
		var cast=site.node.get_node_or_null("Visitors28")
		if cast:visitors.speak(cast,who)

func _focus(at:Vector3,portrait:bool):
	var away:=Vector3(sin(g.hero.rotation.y),0,cos(g.hero.rotation.y))*(-1.)
	var right:=Vector3.UP.cross(away)
	var center:=at+Vector3.UP*(1.55 if portrait else .85)
	var offset:=away*2.12+right*.57+Vector3.UP*.15 if portrait else Vector3(3.88,3.8,5.15)
	g.camera.position=center+offset
	g.camera.look_at(center)
	g.camera.translate_object_local(Vector3(.0 if portrait else .92,-.13 if portrait else -.12,0))

func leave():
	g.camera.transform=_before
	clear()
	g.panel("")
	w.refresh()

func back():
	if scene==3 and g.trail.company.vows.opened:
		g.trail.company.vows.command(self,"wander28_back")
		return
	if scene==3 and g.trail.company.mercy.beat>=0:
		g.trail.company.mercy.close(self)
		g.hud.queue_redraw()
		return
	if scene==3 and g.trail.company.embers.beat>=0:
		g.trail.company.embers.close(self)
		g.hud.queue_redraw()
		return
	if scene in [4,5]:
		g.camera.transform=_before
		clear()
		g.panel("atlas")
	else:leave()

func _choose(n:int):
	if n not in [1,2] or scene!=2 or result!=0 or not lit() or not (clues&2) or w.pos().distance_to(POINTS[2])>w.DIST:return
	result=n
	reunion.lit_day=g.watch.day()
	rebuild()
	if n==2:
		for dx in range(-4,5):
			for dy in range(-3,4):
				var at:Vector2=POINTS[0]+Vector2(dx*38,dy*38)
				if at.distance_to(POINTS[0])<130.:survey.reveal(w.data.pixel(at),false)
	g.sound.play("rune")
	w.gain(18,0,[0,0,0,0,1])
	note="В жестяной коробке нашёлся кристалл. "+hint()

func _wait():
	var now:float=g.watch.hour()
	g.watch.elapsed+=(6.-now if now<6. else (30.-now if now>=18. else 18.-now))*20.+.01
	g.watch.streets.refresh=true
	w.climate._forecast(0.,true)
	tick(w.pos())
	g.save_game()
	note=("Гаснут угли. Наступил рассвет." if not g.watch.night() else "На западе между деревьями качнулся зелёный огонёк." if w.region(w.pos())==0 and not result else "Стемнело. Часовой сменился.")

func _meal():
	if w.danger():note="Сначала оторвись от погони.";return
	if last_meal==g.watch.day():note="На сегодня котелок пуст.";return
	if g.hp>=g.max_hp and g.mana>=g.max_mana:note="Ты полон сил. Дрова пригодятся позже.";return
	if g.gear.stock(1)<1:note="Для котелка с походной крупой нужна древесина.";return
	g.gear.materials[1]-=1
	last_meal=g.watch.day()
	g.hp=minf(g.max_hp,g.hp+g.max_hp*.35)
	g.mana=g.max_mana
	note="Каша с лесным луком. Мана восстановлена, раны затянулись."
	g.save_game()

func command(cmd:String)->bool:
	if not cmd.begins_with("wander28_"):return false
	if g.page=="atlas" and not w.atlas._confirm and cmd=="wander28_open":
		arrive(4)
		return true
	if g.page!=PAGE:return true
	if scene==3 and is_instance_valid(fire):
		if g.trail.company.vows.opened:return g.trail.company.vows.command(self,cmd)
		if g.trail.company.mercy.beat>=0:return g.trail.company.mercy.command(self,cmd)
		if g.trail.company.embers.command(self,cmd):return true
		if g.trail.company.mercy.command(self,cmd):return true
		if g.trail.company.vows.command(self,cmd):return true
	if cmd=="wander28_back":back();return true
	if scene>=pier.DOCK:
		pier.command(self,cmd)
		return true
	if scene>=9:
		village.command(self,cmd)
		return true
	if cmd=="wander28_family":
		village.start_family(self)
		return true
	if cmd=="wander28_source":
		grotto.meet(self)
		return true
	if scene==8:
		grotto.collect(self,cmd)
		return true
	if scene in [6,7]:
		grotto.command(self,cmd)
		return true
	if scene==4:
		match cmd:
			"wander28_mist":survey.enabled=not survey.enabled;g.save_game()
			"wander28_fire":arrive(3)
			"wander28_face":
				if w.sail() or g.stable.is_mounted():note="Для портрета встань на землю.";return true
				scene=5
				_focus(g.hero.position,true)
			"wander28_walk":
				var start:Vector2=w.center(0)+Vector2(-12,6)
				leave()
				w.waypoint=start
				w.navigate(start,true)
	elif scene==3:
		match cmd:
			"wander28_wait":_wait()
			"wander28_meal":_meal()
			"wander28_talk":
				var party:Array=g.trail.company.party
				if not _clue_told and w.pos().distance_to(grotto.ORIGIN)<28. and not grotto.opened:
					_clue_told=true
					var speaker:String=g.trail.company.name_of(companion) if companion>=0 else "Записи"
					var clue:="На северо-западе от весла, за отмелью, вода течёт по меди. В дождь или к ночи."
					note=speaker+"  ·  "+("[Рисует три чаши над рекой к северо-западу от весла, рядом луну и каплю.]" if companion==1 else clue)
					if companion>=0 and companion!=1:g.trail.speech.say(g.trail,clue,speaker)
				elif companion<0:note=hint()
				else:
					var speaker:String=g.trail.company.name_of(companion)
					note=speaker+"  ·  "+TALK[companion]
					if companion!=1:g.trail.speech.say(g.trail,TALK[companion],speaker)
					companion=party[(party.find(companion)+1)%party.size()]
	elif scene==1 and result==1 and cmd=="wander28_rest":
		if w.pos().distance_to(POINTS[1])>w.DIST:return true
		if w.danger():
			note="Погоня! Отойди к веслу и вернись с востока."
		elif last_meal!=g.watch.day() and g.hp>=g.max_hp and g.mana>=g.max_mana:
			note="Ты полон сил. Отдохнёшь позже."
		elif last_meal!=g.watch.day():
			last_meal=g.watch.day()
			g.hp=g.max_hp
			g.mana=g.max_mana
			g.save_game()
			note="Здоровье и мана восстановлены."
		else:note="Сегодня ты уже ел у огня. Приходи завтра."
	elif scene in [0,1]:
		reunion.command(self,cmd)
	elif scene==2:
		if cmd=="wander28_inn":_choose(1)
		if cmd=="wander28_road":_choose(2)
	return true

func draw(h):
	var a=w.atlas
	var mid:Vector2=h.size*.5
	if scene==5:
		h.button("wander28_back","К карте",Vector2(h.size.x-150,h.size.y-71),232,false,65)
		return
	var c:=Vector2(h.size.x-301,mid.y)
	if scene==4:
		h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("06121bd2"))
		c=mid
	a._badge(h,Rect2(c-Vector2(276,318),Vector2(552,636)),Color("08151ef5"))
	if scene==3 and g.trail.company.vows.opened:
		g.trail.company.vows.draw(self,h,c)
		return
	if scene==3 and g.trail.company.mercy.beat>=0:
		g.trail.company.mercy.draw(self,h,c)
		return
	if scene==3 and g.trail.company.embers.beat>=0:
		g.trail.company.embers.draw(self,h,c)
		return
	if scene>=pier.DOCK:
		pier.draw(self,h,c)
		return
	if scene>=9:
		village.draw(self,h,c)
		return
	if scene==8:
		grotto.draw_spring(self,h,c)
		return
	if scene in [6,7]:
		grotto.draw(self,h,c)
		return
	if reunion.audience(self) or reunion.errand(self):
		reunion.draw(self,h,c)
		return
	var headline:String=[SIGNS[0],SIGNS[1],SIGNS[2],"У костра","В пути"][scene]
	h.words("ЗЕМЛИ НЕИЗВЕДАННОГО     /     "+g.watch.clock(),c+Vector2(0,-277),18,h.GOLD)
	a._fit(h,headline,c+Vector2(0,-221),492.,47,h.IVORY,true)
	a._divider(h,c-Vector2(0,177),222.)
	var text:=hint()
	var second:=""
	match scene:
		0:
			text="На весле ножом вырезано «Пока горит фонарь, я жду тебя на старой пошлине»."
			second=hint()
		1:
			text="Одна чашка полна дождя. В другой записка. «Папа, я спрятала огонь в колоколе. Днём он слепой»."
			second=hint()
			if result==1:
				text="Теперь над столом горит зелёный фонарь. На дощатой скамье можно выспаться."
				h.button("wander28_rest","Отдохнуть",c+Vector2(0,130),450,true,66)
		2:
			if not result and clues&2 and lit():
				text="Вместо языка в бронзе спрятан фонарь. В его свете проступают слова на крышке тайника."
				second="«Для тех, кто ждёт, или для тех, кто ищет?» Где оставить единственный огонь?"
				h.button("wander28_inn","В будке  ·  ночлег",c+Vector2(0,72),450,true,65)
				h.button("wander28_road","У дороги  ·  открыть карту",c+Vector2(0,155),450,false,65)
			elif not result:
				text="На бронзе две чашки. Под ободом прячется что-то стеклянное."
				second=hint()
		3:
			text=hint()
			var who:String=g.trail.company.name_of(companion) if companion>=0 else "Записи"
			var company=g.trail.company
			if company.embers.can_open(company):
				h.button("wander28_talk",who,c+Vector2(-116,-10),215,false,63)
				h.button("wander28_debate",company.embers.title(),c+Vector2(116,-10),215,true,63)
			else:
				h.button("wander28_talk",who,c+Vector2(0,-10),450,false,63)
			if company.vows.can_open(company):
				h.button("wander28_meal","Каша  ·  1 древесина",c+Vector2(-116,66),215,false,63)
				h.button("wander28_vows","Личные главы",c+Vector2(116,66),215,true,63)
			else:
				h.button("wander28_meal","Каша  ·  1 древесина",c+Vector2(0,66),450,false,63)
			if company.mercy.can_open(self):
				h.button("wander28_wait","До рассвета" if g.watch.night() else "До сумерек",c+Vector2(-116,142),215,false,63)
				h.button("wander28_mercy","Лекарство",c+Vector2(116,142),215,true,63)
			else:
				h.button("wander28_wait","До рассвета" if g.watch.night() else "До сумерек",c+Vector2(0,142),450,true,63)
		4:
			second=pier.TRAIL if village.ending and not village.paid else village.TRAIL if grotto.opened else "От весла на северо-запад, через мелководье. Ищи три медные чаши у водопада."
			h.button("wander28_walk","Идти к воротам",c+Vector2(0,2),450,false,62)
			h.button("wander28_fire","Разбить лагерь",c+Vector2(0,78),450,true,62)
			h.button("wander28_face","Портрет",c+Vector2(-116,155),215,false,62)
			h.button("wander28_mist","Туман  ·  "+("да" if survey.enabled else "нет"),c+Vector2(116,155),215,false,62)
	if note!="":
		text=note
		second=""
	a._two_lines(h,text,c+Vector2(0,-121),490.,19,h.IVORY)
	if second!="":a._two_lines(h,second,c+Vector2(0,-56),490.,19,h.BLUE)
	grotto.bottom(self,h,c)
