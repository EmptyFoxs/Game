extends RefCounted

const ID:=82
const CITY:=35
const ORDER:=329
const SITES:=["dana82_supper","dana82_marker"]
const TITLES:=["Стол принцессы","Знак ложного следа"]
const WORDS:=[
	"Дана сама открыла двор для гостей. Анунах поставил кувшин на стол. Караул отвёл охотников от лестницы.",
	"В переулке осталась пустая петля для метки. Охотники ушли за ней, а Дана поговорила с Анунахом наедине."
]
const BEFORE:=[
	"За тихой лестницей догорела свеча. Дана узнала шаги Анунаха и ждёт ответа за столом.",
	"За караульным створом ещё спорят о награде. Дана хочет решить, кого пускать на лестницу."
]
const NAME:="Указ под личной печатью"
const LETTER:="Дата на обороте старше списка погибших. Полоса сургуча закрывает имя того, кому приказано принимать прошения."
const REPORT:=[
	"Дана вернула себе право помилования. Указ остался раскрыт, рядом принимают первые прошения.",
	"Писарь исправил дату. Карандашная копия висит отдельно, чтобы её могли сверить родственники."
]

static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and not s.tracing and s.goal()[0]=="meet"

static func way(s)->int:
	var entry:Array=s.witness.history.get(s.plaza.Formation81.KEY,[])
	return entry[2] if not entry.is_empty() else 0

static func visit(l)->Vector2:
	if not live(l.g.saga):return Vector2.INF
	var key:String=l.g.saga.plaza.Formation81.SITES[way(l.g.saga)]
	if not l.sites.has(key):return Vector2.INF
	var anchor:Vector2=l.sites[key].pos
	for radius:float in [2.9,3.7,4.5]:
		for j in 12:
			var at:=anchor+Vector2.RIGHT.rotated(j*TAU/12.)*radius
			if not l.valid(at,.55) or not l.clear_path(l.data.start,at,.38):continue
			var clear:=true
			for item in l.sites:
				if item!="companion" and at.distance_squared_to(l.sites[item].pos)<5.52:
					clear=false
					break
			if clear:return at
	return Vector2.INF

static func install(l):
	if not l.active or l.kind!="city" or l.region!=CITY:return
	var s=l.g.saga
	var side:int=s.answers[ID] if s.answers.size()>ID else -1
	for i in SITES.size():
		var key:String=SITES[i]
		if l.sites.has(key) or side!=i:continue
		var positions:Array[Vector2]=[]
		var at:Vector2=s.witness.Palms80.place(l,l.sites.landmark.pos,2+i,positions)
		var prop:=MeshInstance3D.new()
		prop.name=key
		prop.mesh=Art.new().aftermath(i)
		prop.material_override=l.streets._material._material
		prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(prop)
		prop.position=Vector3(at.x,0.,at.y)
		l.sites[key]={"key":key,"title":TITLES[i],"node":prop,"pos":at}

static func use(l,key:String)->bool:
	var side:=SITES.find(key)
	if side<0:return false
	l.g.note(WORDS[side],5.)
	return true

static func work(w,s,command:String):
	if command=="read":
		w.progress[ORDER]=1
		w.notice=LETTER
		s.g.save_game()
	elif command=="compare" and int(w.progress.get(ORDER,0))==1:
		w.history[ORDER]=[CITY,"castle",0]
		s.signal_event("room",CITY,"castle")
		w.notice=""
	else:
		w.notice="Сначала переверни указ и посмотри на дату."
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var read:=int(w.progress.get(ORDER,0))==1
	var r=s.reader
	r._fit(h,NAME,m.x,m.y+43,590,h.GOLD,h.TITLE,28)
	r._paragraph(h,LETTER if read else "На лицевой стороне печать Даны и награда за её голову. Сравни начало приказа с датой на обороте.",p+Vector2(45,88),560,176)
	w.button(h,m,"read","Перевернуть указ",-132,315,243,read)
	w.button(h,m,"compare","Сверить дату",132,315,244,read)
	if not read:r._fit(h,w.notice,m.x,m.y+421,570,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func aftermath(which:int)->Mesh:
		rng.seed=820+which
		if which==0:
			for x:float in [-.68,.68]:
				for z:float in [-.32,.32]:
					box(x,.46,z,.137,.91,.144,OAK,WOOD)
			box(0.,.93,0.,1.67,.11,.92,BEAM,WOOD)
			box(.21,1.004,0.,.68,.043,.92,Color("8ca59c"),CLOTH)
			stone(Vector3(-.31,1.08,-.06),Vector3(.24,.106,.18),Color("bc8a53"),WOOD,12,.031)
			stone(Vector3(.39,1.19,.10),Vector3(.127,.174,.121),Color("d1b99b"),STONE,12,.035)
			rod(Vector3(.39,1.12,.213),Vector3(.39,1.29,.199),.044,Color("d1b99b"),STONE,8)
		else:
			ashlar(Vector3(0.,.19,0.),Vector3(.54,.34,.62),.07,Color("68717b"),STONE)
			box(0.,.87,0.,.144,1.52,.155,OAK,WOOD)
			for j in 8:
				var t:=TAU*j/8.
				var v:=TAU*(j+1)/8.
				rod(Vector3(cos(t)*.12,1.38+sin(t)*.14,.08),Vector3(cos(v)*.12,1.38+sin(v)*.14,.08),.027,Color("bb967b"),CLOTH,6)
			flag(.15,.76,.1,.33,.37,Color("566f7f"))
		return finish()
	func order(side:int)->Mesh:
		rng.seed=829
		for x:float in [-.57,.57]:box(x,.42,0.,.12,.84,.50,OAK,WOOD)
		box(0.,.87,0.,1.43,.132,.66,BEAM,WOOD)
		for i in (2 if side>=0 else 1):
			var x:=-.31+.62*i
			box(x,.956,.009,.51,.037,.46,IVORY,CLOTH)
			for j in 4:
				box(x,.979,-.138+.07*j,.37 if j<2 else .28,.012,.015,DARK,STONE)
			jewel(x+.14,1.02,.16,.074,ROSE)
		return finish()
