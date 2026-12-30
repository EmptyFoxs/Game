extends RefCounted

const ID:=89
const KEY:=356
const CITY:=10
const SITES:=["heart89_span","heart89_window"]
const LABELS:=["Штифт под грузом","Пластина у тяги"]
const OBSERVED:=[
	"У распорки короткий штифт. Вставлять его можно только в узкий паз.",
	"На пластине есть косая черта. Она должна совпасть с засечкой на тяге."
]
const TITLE:="Стыковка осколка"
const AFTER:=["Сердце на короткой распорке","Сердце на отводной тяге"]
const REPORT:=[
	"Короткий упор удерживает осколок. Седой убрал носилки с деревянного настила на камень.",
	"Дрожь ушла по косой тяге в стену. Разведчики оставили проход свободным."
]
const SCENE:=["read","Позвать Седого","Седой дождался, пока затихнет бронза, и попросил обе стороны подойти к Сердцу. На плите лежит свиток с незнакомыми письменами."]

static func side(s)->int:
	return s.witness.history.get(s.witness.Bell88.KEY,[3,"temple",s.witness.Bell88.side(s)])[2]

static func open(s)->bool:
	return s.current()==ID and s.active and not s.tracing and not s.oath and not s.scout and not s.receipt and not s.ready()

static func hints(s)->int:return s.witness.progress.get(KEY,0)&3

static func install(l):
	if l.region!=CITY or l.kind!="dungeon" or l.level!=0 or l.vault or l.annex:return
	var s=l.g.saga
	var work:=open(s)
	var used:Array[Vector2]=[]
	for i in 2:
		var key:String=SITES[i]
		var state:=int(bool(hints(s)&(1<<i))) if work else -1
		var at:=Vector2.INF
		if l.sites.has(key):
			at=l.sites[key].pos
			if l.sites[key].state==state:
				used.append(l.sites[key].pos)
				continue
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		if state<0:continue
		if not at.is_finite():at=anchor(l,i,used)
		used.append(at)
		var model:=MeshInstance3D.new()
		model.name=key
		model.position=Vector3(at.x,0.,at.y)
		model.mesh=Art.new().build(i,state)
		model.material_override=l.hollows._material
		model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(model)
		l.sites[key]={"key":key,"title":LABELS[i],"pos":at,"node":model,"state":state}

static func anchor(l,slot:int,used:Array[Vector2])->Vector2:
	var start:Vector2=l.data.start
	var best:=start
	var room:=-INF
	for i in 16:
		var direction:=Vector2.RIGHT.rotated((i*5+slot*8)*TAU/16.)
		for radius:float in [6.3,8.4,4.9,10.2]:
			var pos:=start+direction*radius
			if not l.valid(pos,.54) or l.nav.plan(start,pos).is_empty():continue
			var gap:=radius*radius
			for site in l.sites:
				if site not in SITES:gap=minf(gap,pos.distance_squared_to(l.sites[site].pos))
			for trap:Vector2 in l.data.traps:gap=minf(gap,pos.distance_squared_to(trap))
			for other in used:gap=minf(gap,pos.distance_squared_to(other))
			if gap>=9.:return pos
			if gap>room:
				room=gap
				best=pos
	return best

static func use(l,key:String)->bool:
	var slot:=SITES.find(key)
	if slot<0:return false
	var s=l.g.saga
	if not open(s) or not l.near(key) or l.danger():return true
	s.witness.progress[KEY]=hints(s)|(1<<slot)
	l.g.save_game()
	l.g.note(OBSERVED[slot],5.)
	if hints(s)==3:l.g.trail.speech.say(l.g.trail,"Два пути держат нагрузку по-разному. Вспомни, что помогло у колокола.","Седой")
	install(l)
	return true

static func act(w,s,cmd:String):
	if cmd not in ["strut","rod"]:return
	var choice:=int(cmd=="rod")
	if hints(s)!=3:
		w.notice="Сначала осмотри распорку и тягу на первом ярусе."
	elif choice!=side(s):
		w.notice="Осколок качнулся. Вспомни, куда уходила дрожь под колоколом."
	else:
		w.history[KEY]=[CITY,"dungeon",choice]
		w.progress.erase(KEY)
		s.signal_event("dungeon",CITY,"0")
		w.install(s.g.locals)
		s.g.note(REPORT[choice],5.)
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var r=s.reader
	var found:=hints(s)
	r._fit(h,TITLE,m.x,m.y+40,585,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Послы ждут у белого платка. Закрепи осколок, чтобы он держался без света и без отклика колокола.",p+Vector2(42,70),570,98)
	for i in 2:
		r._paragraph(h,OBSERVED[i] if found&(1<<i) else LABELS[i]+" · ещё не осмотрено",p+Vector2(42,172+66*i),578,66)
	r._fit(h,["Из храма помнишь мягкий упор.","Из храма помнишь отвод по канату."][side(s)],m.x,m.y+320,576,h.IVORY,h.BODY,21)
	w.button(h,m,"strut","Поставить распорку",-144,388,268)
	w.button(h,m,"rod","Закрепить тягу",144,388,268)
	r._fit(h,w.notice,m.x,m.y+441,585,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func build(kind:int,state:int)->Mesh:
		rng.seed=890+kind
		ashlar(Vector3(0.,.183,.03),Vector3(1.0,.34,.6),.065,STONE_GREY,STONE)
		ashlar(Vector3(0.,.36,.03),Vector3(1.14,.13,.69),.039,BEAM,STONE)
		if kind==0:
			rod(Vector3(-.32,.445,-.12),Vector3(.30,.60,.15),.079,OAK,WOOD,12)
			rod(Vector3(.19,.51,.107),Vector3(.32,.58,.16),.083,BRASS,METAL,12)
		elif kind==1:
			box(.02,.471,.03,.57,.091,.36,Color("95816a"),METAL)
			rod(Vector3(-.23,.534,-.12),Vector3(.26,.53,.17),.025,IVORY,METAL,8)
		else:
			stone(Vector3(0.,.743,.01),Vector3(.31,.62,.19),Color("568781"),STONE,12,.018)
			if state<1:
				box(-.34,.54,.04,.34,.16,.25,Color("8c7057"),WOOD)
				if state==0:rod(Vector3(-.37,.49,.085),Vector3(-.13,.69,.06),.06,OAK,WOOD,10)
			if state!=0:rod(Vector3(.12,.66,.04),Vector3(.52,.42,.06),.055,BRASS,METAL,10)
		if state==1 and kind<2:box(0.,.425,-.27,.47,.04,.12,Color("5e8e81"),CLOTH)
		return finish()
