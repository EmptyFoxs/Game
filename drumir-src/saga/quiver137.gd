extends RefCounted

const ID:=137
const REGION:=18
const RECORD:=548
const TRACE:=549
const FIT:=275
const SITES:=["string137_knot","string137_flag"]
const POSITIONS:=[Vector2(-9.,16.),Vector2(9.,18.)]
const TITLES:=["Спустить тетиву у дороги","Поднять ложное знамя"]
const AFTER:=["Залп ушёл в пустое знамя. Руата расправляет целое письмо на колене.","Стрелки пали. Руата узнаёт руку Лазаря по двум уцелевшим буквам."]
const TRACE_AFTER:=["Руата сняла шёлк целиком. На нём остался след второй печати.","Руата освободила обрывок приказа. Под узлом проступил вчерашний пароль."]

static func applies(s)->bool:return s.current()==ID and not s.tracing and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready()
static func phase(s)->int:return s.witness.progress.get(RECORD,0)
static func envoy(s)->bool:return s.witness.history.get(s.witness.Edge.KEY,[12,"city",0])[2]==1

static func anchor(w)->Vector2:
	var center:Vector2=w.center(REGION)
	for i in 17:
		var at:=center+Vector2(-10.,27.).rotated(.19*i)
		if w.region(at)==REGION and w.data.land(at) and w.valid(at,.65) and at.distance_to(w.packs.lair(REGION))>14.:return at
	return center+Vector2(-10.,27.)

static func target(w)->Vector2:
	var s=w.g.saga
	if phase(s)==2:return anchor(w)
	return w.center(REGION)+POSITIONS[int(phase(s)==0 and envoy(s))]

static func hint(s)->String:
	if phase(s)==2:return "Разбей засаду за дорогой или отведи стрелков ложным знаменем."
	if phase(s)==1:return "Знамя на месте. Дёрни шёлк на западной рогатке."
	return ("Посол показал восточный шест. " if envoy(s) else "Кремень нашёл западный спуск. ")+"Подними знамя до спуска или прими бой."

static func anchors(w,k:Vector2i,center:Vector2,spots:Array,objects:Array):
	if k!=w.data.CELLS[REGION]:return
	for i in SITES.size():
		spots.append(POSITIONS[i])
		objects.append({"key":SITES[i],"kind":"string137","title":TITLES[i],"pos":center+POSITIONS[i],"job":i})

static func visible(s,item:Dictionary)->bool:
	return live(s) or s.witness.history.get(RECORD,[18,"city",-1])[2]==1-item.job

static func create(w,item:Dictionary,holder:Node3D):
	var marker:=MeshInstance3D.new()
	marker.mesh=Art.new().post(item.job)
	marker.material_override=w.scenery._style(false)
	marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(marker)

static func conclude(s,result:int):
	s.witness.history[RECORD]=[REGION,"city",result]
	s.signal_event("kill",REGION,SITES[1-result])
	s.g.trail.speech.say(s.g.trail,AFTER[result],"Руата")
	s.g.save_game()

static func credit(s,group:String):
	if s.current()!=ID or s.receipt or phase(s)!=2 or s.witness.history.has(RECORD):return
	var packs=s.g.wild.packs
	if packs._ambushes.has(group) or group!=packs._quest_key(anchor(s.g.wild)):return
	if live(s):conclude(s,1)
	else:
		# The player may have switched to the underground lead mid-fight.
		s.witness.history[RECORD]=[REGION,"city",1]
		s.main_count=1
		s.g.save_game()

static func use(w,item:Dictionary):
	var s=w.g.saga
	if not live(s):
		if visible(s,item):w.g.note(AFTER[1-item.job],5.)
		return
	if item.job==1 and phase(s)==2:
		w.packs.pacify(anchor(w))
		conclude(s,0)
	elif item.job==0 and phase(s)==1:conclude(s,0)
	else:
		if item.job==1:s.witness.progress[RECORD]=1
		else:
			s.witness.progress[RECORD]=2
			w.packs.ambush(anchor(w),["archer","guard"])
		w.g.note(hint(s),6.)
		w.g.save_game()
		return
	if s.ready():s.open()

static func start(s)->int:return int(s.witness.history.get(RECORD,[18,"city",0])[2])

static func trace_work(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"left137","right137":
			if a[1]>=3:return
			if int(cmd=="right137")==((start(s)+a[1])%2):a[1]+=1
			else:
				a[1]=0
				f.notice="Шёлк затянулся. Начни снова с наружной петли."
		"silk137","paper137":
			if a[1]!=3:f.notice="Петли держат письмо. Сними все три."
			else:
				var mode:=int(cmd=="paper137")
				s.witness.history[TRACE]=[REGION,"dungeon",mode]
				f.finish(s,s.g.locals,a)
				s.g.trail.speech.say(s.g.trail,TRACE_AFTER[mode],"Руата")
				return
		_:return
	f.work[FIT]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func trace_draw(f,h,s,o:Vector2,a:Array):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Узел лучника",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Три петли затянуты восьмёркой. Освободи верхнюю и смени сторону. Успеешь вынуть только шёлк или письмо.",o+Vector2(43,74),575,100)
	var face:String=["слева","справа"][(start(s)+a[1])%2]
	r._paragraph(h,"Узел распущен. Что сохранить?" if a[1]==3 else "Снято %d из 3. Верхняя нить %s."%[a[1],face],o+Vector2(43,178),575,81)
	f.btn(h,m,0,2,"left137","Тянуть слева",290)
	f.btn(h,m,1,2,"right137","Тянуть справа",290)
	f.btn(h,m,0,2,"silk137","Смотать шёлк",372)
	f.btn(h,m,1,2,"paper137","Вынуть письмо",372)
	r._fit(h,f.notice,m.x,m.y+432,582,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func arrows():
		for i in 5:
			var top:=Vector3(-.31+i*.155,1.19-.07*(i%3),.09)
			rod(Vector3(0.,.16,0.),top,.022,OAK,WOOD,6)
			rod(top-Vector3(.02,.17,0.),top,.052,IVORY,CLOTH,5)

	func quiver(mode:int)->Mesh:
		rng.seed=1371
		arrows()
		rod(Vector3.ZERO,Vector3(0.,.69,0.),.24,BEAM,WOOD,10)
		for i in 3:band(0.,0.,.32+i*.11,.26,.04,BRASS,METAL,10)
		if mode!=1:box(0.,.39,.28,.26,.33,.03,IVORY,CLOTH)
		return finish()

	func post(part:int)->Mesh:
		rng.seed=1372+part
		ashlar(Vector3(0.,.12,0.),Vector3(.45,.19,.37),.04,STONE_GREY,STONE)
		if part:
			rod(Vector3.ZERO,Vector3(0.,2.,0.),.057,OAK,WOOD,8)
			for i in 6:box(.074+i*.137,1.55+.05*sin(i),.09*cos(i),.15,.58-i*.043,.05,Color("ad3533"),CLOTH)
		else:
			arrows()
			for x:float in [-.54,.54]:rod(Vector3(0.,.17,0.),Vector3(x,.95,0.),.077,OAK,WOOD,7)
			rod(Vector3(-.54,.95,0.),Vector3(.54,.95,0.),.027,IVORY,CLOTH,6)
		return finish()
