extends RefCounted

const ID:=140
const REGION:=18
const KEY:=560
const TRACE:=561
const FIT:=281
const AFTER:=["Оба дозорных свободны. Щиты у Руаты.", "Ткач в сети. На дороге его веретено."]
const BELOW:=["Западный груз поднял нити над носилками.", "Восточный груз открыл Оркусу бойницу."]

# Thread is a physical tether, not a series of dialogue advances.
# The arm is on the north (river) side of the west/east stake.
const SITES:=["loom140_spindle","loom140_west","loom140_east"]
const OFFSETS:=[Vector2(0,-17),Vector2(-11,-17),Vector2(11,-17)]
const IN_HAND:=1
const ROUND_WEST:=2
const ROUND_EAST:=3
const HUNT:=4
const SLACK:=15.7

static func applies(s)->bool:
	return s.current()==ID and not s.tracing and not s.oath and not s.scout

static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready()

static func stage(s)->int:return s.witness.progress.get(KEY,0)

static func signs(s)->int:
	if s.witness.history.has(TRACE):return s.witness.history[TRACE][2]
	return s.witness.history.get(s.witness.Slope.KEY,[18,"city",0])[2]

static func anchor(w)->Vector2:return w.center(REGION)+OFFSETS[0]
static func den(w)->Vector2:return w.center(REGION)+Vector2(0,-29)

static func target(w)->Vector2:
	var s=w.g.saga
	var n:=stage(s)
	if n==IN_HAND:return w.center(REGION)+OFFSETS[1+signs(s)]+Vector2(0,-1.55)
	if n in [ROUND_WEST,ROUND_EAST]:return w.center(REGION)+OFFSETS[n-1]+Vector2(0,1.55)
	if n==HUNT:
		for f in w.g.foes:
			if not f.dead and f.has("pack") and f.pack.group==w.packs._quest_key(den(w)):return w.g.xz(f.node.position)
		return den(w)
	return anchor(w)

static func hint(s)->String:
	var arm:String="восточной" if signs(s) else "западной"
	match stage(s):
		IN_HAND:return "Обойди с севера у "+arm+" стойки. Не отходи от катушки дальше 15 шагов."
		ROUND_WEST,ROUND_EAST:return "Обведи нить вокруг стойки. Закрепи её с южной стороны."
		HUNT:return "Ткач и страж вышли на треск нити. Ищи их за северной стеной."
	return "Возьми нить у катушки на севере или тронь боковую стойку, чтобы выманить ткача."

static func anchors(w,k:Vector2i,c:Vector2,spots:Array,objects:Array):
	if k!=w.data.CELLS[REGION]:return
	for i in 3:
		spots.append(OFFSETS[i])
		objects.append({"key":SITES[i],"kind":"loom140","title":"Паутина на стене","pos":c+OFFSETS[i],"job":i})

static func visible(s,item:Dictionary)->bool:
	return live(s) or (item.job==0 and s.witness.history.has(KEY))

static func create(w,item:Dictionary,node:Node3D):
	var model:=MeshInstance3D.new()
	model.name="Threads"
	model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	model.material_override=w.scenery._style(false)
	node.add_child(model)
	if item.job==0:
		var thread:=MeshInstance3D.new()
		thread.name="Tether"
		thread.mesh=Art.new().strand()
		thread.material_override=model.material_override
		thread.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		thread.hide()
		node.add_child(thread)

static func refresh(s,item:Dictionary):
	var tag:int=6+s.witness.history[KEY][2] if s.witness.history.has(KEY) else stage(s)
	var lit:bool=item.job==1+signs(s)
	if item.get("model_id",-1)==tag*2+int(lit):return
	item.model_id=tag*2+int(lit)
	item.node.get_node("Threads").mesh=Art.new().frame_at(item.job,tag,lit)
	if item.job==0:
		item.title="Взять конец нити" if tag==0 else ("Отпустить нить" if tag<HUNT else "След ткача")
		if tag>=6:item.title="Щиты дозорных" if tag==6 else "Сломанное веретено"
	elif tag==0:item.title="Выманить ткача"
	elif tag==HUNT:item.title="Сеть дрожит"
	elif not lit:item.title="Оборванная скоба"
	else:item.title="Обвести с севера" if tag==IN_HAND else "Затянуть с юга"

static func tick(w,p:Vector2):
	var s=w.g.saga
	if not w.objs.has(SITES[0]):return
	var reel:Dictionary=w.objs[SITES[0]]
	var rope:MeshInstance3D=reel.node.get_node("Tether")
	var n:=stage(s)
	rope.visible=false
	if n not in [IN_HAND,ROUND_WEST,ROUND_EAST]:return
	var d:Vector2=p-reel.pos
	if d.length()>SLACK:
		s.witness.progress.erase(KEY)
		w.g.note("Слишком далеко. Конец нити вернулся на катушку.",3.)
		w.g.save_game()
		return
	if not live(s) or d.length()<.23:return
	rope.visible=true
	rope.position=Vector3(0,1.04,0)
	rope.rotation.y=-atan2(d.y,d.x)
	rope.scale.x=d.length()

static func settle(s,result:int):
	s.witness.history[KEY]=[REGION,"city",result]
	s.witness.progress.erase(KEY)
	if live(s):s.signal_event("kill",REGION,SITES[0])
	else:s.main_count=1
	s.g.trail.speech.say(s.g.trail,AFTER[result],"Руата")
	s.g.save_game()

static func credit(s,group:String):
	if s.current()!=ID or s.receipt or stage(s)!=HUNT:return
	var w=s.g.wild
	if group==w.packs._quest_key(den(w)) and not w.packs._ambushes.has(group):settle(s,1)

static func use(w,item:Dictionary):
	var s=w.g.saga
	if not live(s):
		if s.witness.history.has(KEY):w.g.note(AFTER[s.witness.history[KEY][2]],5.)
		return
	var n:=stage(s)
	var z:float=w.pos().y-item.pos.y
	var note:=""
	if n==HUNT:note=hint(s)
	elif item.job==0:
		if n==0:s.witness.progress[KEY]=IN_HAND
		else:s.witness.progress.erase(KEY)
	elif n==0:
		s.witness.progress[KEY]=HUNT
		w.packs.ambush(den(w),["weaver","guard"])
	elif item.job!=1+signs(s):note="Здесь скоба вырвана. Найди бронзовую скобу напротив."
	elif n==IN_HAND:
		if z>-.52:note="Обойди стойку с севера. Скоба смотрит к реке."
		else:s.witness.progress[KEY]=item.job+1
	elif z<.52:note="Отведи нить к югу, в сторону ворот."
	else:
		settle(s,0)
		w.refresh()
		if s.ready():s.open()
		return
	w.refresh()
	w.g.note(hint(s) if note.is_empty() else note,4.)
	w.g.save_game()

# Both weights hang from the same beam. Shifting the fulcrum changes
# the side lifted. Sliding the single iron collar changes its moment.
static func load_units(s)->int:
	return 2+int(s.witness.history.get(s.witness.Ward.KEY,[18,"city",0])[2])

static func adjust(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"in140":a[1]=maxi(0,a[1]-1)
		"out140":a[1]=mini(4,a[1]+1)
		"flip140":a[2]=1-(a[2]%2)
		"release140":
			var units:=load_units(s)
			if a[1]!=units:
				f.notice="Скоба тянет вниз. Придвинь груз." if a[1]>units else "Ещё натянуто. Отодвинь груз от оси."
			else:
				var side:int=a[2]%2
				s.witness.history[TRACE]=[REGION,"dungeon",side]
				# Changing the pulley after wrapping releases the old loop.
				if stage(s) in [ROUND_WEST,ROUND_EAST]:s.witness.progress.erase(KEY)
				f.finish(s,s.g.locals,a)
				s.g.trail.speech.say(s.g.trail,BELOW[side],"Оркус")
				return
		_:return
	f.work[FIT]=a
	if s.g.locals.sites.has(f.PLACE):s.g.locals.sites[f.PLACE].node.mesh=Art.new().balance(-1,a[1],a[2]%2)
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(f,h,s,p:Vector2,a:Array):
	var m:=p+Vector2(329,0)
	var r=s.reader
	var east:=bool(a[2]%2)
	r._fit(h,"Противовес у решётки",m.x,m.y+38,570,h.GOLD,h.TITLE,30)
	r._paragraph(h,"Сдвинь груз до равновесия. Разверни коромысло к носилкам на западе или к бойнице на востоке.",p+Vector2(44,68),575,89)
	var arm:=Vector2(201.,(a[1]-load_units(s))*14.)
	if not east:arm.x=-arm.x
	var at:=m+Vector2(0,196)
	h.draw_line(at-arm,at+arm,h.BRASS,6.)
	h.draw_circle(at,10,h.GOLD)
	for i in 5:
		h.draw_circle(at+arm*i*.25,6.,h.IVORY)
	h.draw_circle(at+arm*a[1]*.25,15.,r.JADE)
	r._fit(h,"Бойница" if east else "Носилки",m.x,m.y+251,440,h.IVORY,h.BODY,21)
	f.btn(h,m,0,2,"in140","К оси",303)
	f.btn(h,m,1,2,"out140","От оси",303)
	f.btn(h,m,0,2,"flip140","Развернуть",377)
	f.btn(h,m,1,2,"release140","Отпустить",377)
	r._fit(h,f.notice,m.x,m.y+439,580,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func strand()->Mesh:
		for i in 6:
			var a:=i/6.
			var b:=(i+1)/6.
			rod(Vector3(a,-.52*a*(1.-a),0.),Vector3(b,-.52*b*(1.-b),0.),.025,IVORY,CLOTH,5)
		return finish()
	func frame_at(job:int,tag:int,lit:bool)->Mesh:
		rng.seed=1400+job
		if job:
			box(0.,.77,0.,.18,1.54,.18,BEAM,WOOD)
			for y:float in [.19,1.04,1.34]:box(0.,y,0.,.26,.105,.27,BRASS if lit else IRON,METAL)
			if lit:rod(Vector3(0,.9,-.15),Vector3(0,1.34,-.26),.072,BRASS,METAL,8)
			if tag==job+1:box(0.,1.16,0.,.35,.079,.52,IVORY,CLOTH)
		else:
			for x:float in [-.85,.85]:
				box(x,.84,0.,.125,1.68,.16,BEAM,WOOD)
				box(x,1.58,0.,.21,.135,.22,BRASS,METAL)
				if tag==6:stone(Vector3(x*.72,.4,.18),Vector3(.34,.42,.13),BRONZE,METAL,10)
			if tag<6:
				for i in 10:
					var v:=Vector3(.84*cos(i*TAU/10.),.65*sin(i*TAU/10.),0.)
					rod(Vector3(0,1.,0),Vector3(0,1.,0)+v,.018,IVORY,CLOTH,4)
					for j in [1,2]:
						var u:=Vector3(.84*cos((i+1)*TAU/10.),.65*sin((i+1)*TAU/10.),0.)
						rod(Vector3(0,1.,0)+v*j*.4,Vector3(0,1.,0)+u*j*.4,.014,IVORY,CLOTH,4)
			var y:=.19 if tag==7 else 1.04
			rod(Vector3(-.29,y,.08),Vector3(.29,y,.08),.13,BRASS,METAL,9)
			for x:float in [-.21,.21]:rod(Vector3(x,y,.08),Vector3(x+.06,y,.08),.23,BRONZE,METAL,10)
		return finish()
	func balance(result:int,units:int,side:int)->Mesh:
		rng.seed=1401
		ashlar(Vector3(0.,.19,0.),Vector3(.58,.17,.42),.038,STONE_GREY,STONE)
		box(0.,.74,0.,.15,1.13,.18,BEAM,WOOD)
		var lever:=Vector3(.73 if side else -.73,(.28 if result>=0 else .0),0)
		var pin:=Vector3(0.,1.22,0.)
		rod(pin-lever,pin+lever,.071,BRONZE,METAL,8)
		var collar:=pin+lever*.25*units
		rod(collar,collar-Vector3.UP*.43,.022,IVORY,CLOTH,5)
		stone(collar-Vector3.UP*.48,Vector3(.15,.16,.15),IRON,METAL,9)
		rod(pin-lever,pin-lever-Vector3.UP*.55,.026,IVORY,CLOTH,6)
		box(-lever.x,.67-lever.y,0.,.24,.19,.16,BRASS,METAL)
		return finish()
