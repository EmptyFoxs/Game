extends RefCounted

const ID:=100
const KEY:=402
const REGION:=17
const GUIDE:="arch100_guide"
const AFTER:=[
	"Анунах оставил верёвку у настоящей кромки. Проводники держатся за неё, пока не видят плиты.",
	"В последнем доме светит закрытый фонарь. По его чистой стороне путники узнают край жилого настила."
]
const LABELS:=["Проводник у троса","Окно с верной отметиной"]

static func live(s)->bool:
	return s.current()==ID and s.active and s.oath and not s.tracing and not s.receipt and not s.ready()

static func record(s)->int:return s.witness.history.get(KEY,[REGION,"city",-1])[2]

static func install(l):
	if l.kind!="city" or l.region!=REGION or not l.sites.has("landmark"):return
	var s=l.g.saga
	var after:=record(s)==0
	var play:bool=live(s) and s.promise(ID)==0
	if l.sites.has(GUIDE):
		if play==l.sites[GUIDE].working and after==l.sites[GUIDE].done:return
		if l.target==GUIDE:l.stop()
		l.sites[GUIDE].node.queue_free()
		l.sites.erase(GUIDE)
	if not play and not after:return
	var used:Array[Vector2]=[]
	var at:Vector2=s.witness.Palms80.place(l,l.sites.landmark.pos,3,used,[GUIDE])
	var node:Node3D=l.g.castbook.spawn(l.root,"Анунах",at)
	var marker:=MeshInstance3D.new()
	marker.mesh=Art.new().fixture(0,after)
	marker.material_override=l.streets._material._material
	marker.position=Vector3(1.03,0.,.46)
	marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(marker)
	l.sites[GUIDE]={"key":GUIDE,"pos":at,"title":LABELS[0],"node":node,"working":play,"done":after}

static func near(s)->bool:
	var l=s.g.locals
	return live(s) and s.promise(ID)==0 and l.active and l.kind=="city" and l.region==REGION and l.sites.has(GUIDE) and l.near(GUIDE)

static func start(l,key:String)->bool:
	if key!=GUIDE:return false
	var s=l.g.saga
	if near(s):
		s.open()
		s.g.trail.speech.say(s.g.trail,"Я держу свободный конец. Проверь натяжение, прежде чем ступить на плиту.","Анунах")
	elif record(s)==0:l.g.note(AFTER[0],6.)
	return true

static func guide(w,s,command:String):
	if not near(s):return
	w.notice=""
	match command:
		"pulse":
			w.progress[KEY]=1
		"stone","echo":
			if w.progress.get(KEY,0)!=1:
				w.notice="Сначала приложи руку к натянутому концу."
			elif command=="stone":
				w.progress.erase(KEY)
				w.history[KEY]=[REGION,"city",0]
				s.signal_event("meet",REGION,s.speaker())
				install(s.g.locals)
				return
			else:w.notice="Отражённый трос дрожит, но к настилу не ведёт."
		_:return
	s.g.save_game()
	s.g.hud.queue_redraw()

static func window(w,s,command:String):
	var state:int=w.progress.get(KEY,0)
	w.notice=""
	match command:
		"soot":
			state=1
		"lit","clean":
			if state!=1:
				w.notice="Сперва найди стёртую полосу на раме."
			elif command=="clean":
				w.Night.close(w,s,1)
				return
			else:w.notice="Копоть скрывает край. Чистая сторона видна от жилой плиты."
		_:return
	w.progress[KEY]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var r=s.reader
	var side:int=s.promise(ID)
	var seen:bool=w.progress.get(KEY,0)>0
	r._fit(h,LABELS[side],m.x,m.y+42,581,h.GOLD,h.TITLE,31)
	var line:String=[
		"Анунах даёт два конца. Один связан с камнем и натянут, другой повторяет колебание в зеркале.",
		"У последнего окна одна сторона рамы закопчена. Проверь край, откуда жилой свет падает на плиту."
	][side]
	r._paragraph(h,line,p+Vector2(42,75),572,108)
	var clue:String=["Под пальцем натянутый трос держит вес.","Полоса без копоти ведёт к открытому окну."][side]
	r._fit(h,clue if seen else "Опора ещё не осмотрена",m.x,m.y+211,571,h.IVORY,h.BODY,20)
	w.button(h,m,"pulse" if side==0 else "soot","Проверить натяжение" if side==0 else "Осмотреть раму",0,266,434,seen)
	w.button(h,m,"stone" if side==0 else "clean","Натянутый конец" if side==0 else "Чистая сторона",-145,360,273)
	w.button(h,m,"echo" if side==0 else "lit","Отражение" if side==0 else "Сторона с копотью",145,360,273)
	r._fit(h,w.notice,m.x,m.y+430,578,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func fixture(side:int,done:bool)->Mesh:
		rng.seed=1002+side
		ashlar(Vector3(0.,.139,.04),Vector3(.90,.27,.57),.039,STONE_GREY,STONE)
		for x:float in [-.34,.34]:rod(Vector3(x,.21,-.02),Vector3(x,1.08,-.02),.054,OAK,WOOD,10)
		if side==0:
			rod(Vector3(-.33,.91,.031),Vector3(.34,.83,.09),.039,IVORY if done else BEAM,CLOTH,11)
		else:
			ashlar(Vector3(0.,.75,-.016),Vector3(.61,.41,.135),.033,BEAM,WOOD)
			ashlar(Vector3(0.,.75,.122),Vector3(.41,.31,.091),.023,Color("a89265") if done else SOOT,GLASS)
			for x:float in [-.20,.20]:rod(Vector3(x,.53,.22),Vector3(x,.96,.22),.035,IRON,METAL,9)
		return finish()
