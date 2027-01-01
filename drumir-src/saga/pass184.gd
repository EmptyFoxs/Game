extends RefCounted

const ID:=184
const REGION:=31
const KEY:=736
const TRACE:=737
const SITES:=["pass184_tray","pass184_prism","pass184_card","pass184_cup","pass184_coal","pass184_coin"]
const BENCHES:=[Vector2(-2.1,3.5),Vector2(2.1,3.5),Vector2(0.,1.1)]
const AFTER:=[
	"Угол подошёл. На пропуске имя Януша Бжениского.",
	"Призма высветила под глиной имя Януша Бжениского."
]
const SIGNS:=[
	"Клеймо на жетоне ускоряет очистку допуска.",
	"По угольному оттиску легче поймать луч."
]
const CLUES:=[
	"В таверне возьми воду слева или уголь справа.",
	"Смочи жетон гонца на стойке в центре.",
	"Верни чистый жетон гонцу у кружки.",
	"У стойки наложи бумагу на жетон и заштрихуй её.",
	"Уголь размазывается. Прижми край кружкой слева.",
	"Сними оттиск с жетона на стойке."
]

static func valid(k:int,n:int)->bool:
	return n>=0 and ((k==KEY and n<=6) or (k==TRACE and n<=5))

static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func job(s)->int:return TRACE if s.tracing else KEY
static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and (s.tracing or not s.oath) and not s.scout and not s.ready() and not s.witness.history.has(job(s))

static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="inn":return TRACE
	if l.kind=="dungeon" and not l.level and not l.vault and not l.annex and l.sites.has("chest"):return KEY
	return -1

static func hint(s)->String:
	var n:=stage(s,job(s))
	if s.tracing:return CLUES[n]
	var l=s.g.locals
	if room(l)!=KEY or not l.done("chest"):return "Открой сундук первого яруса под Южным замком."
	return ["Возьми воду из лотка или направь призму на угол.",
		"Смочи глину на обломке у стола с пропуском.",
		"Дождись у стола, пока глина отмокнет. Сними угол.",
		"Сполосни угол в лотке и соедини половинки.",
		"Поставь обломок ребром на столе с пропуском.",
		"Останови луч призмы между двумя зубцами.",
		"Прочти имя сквозь глину на столе с пропуском."][n]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	if l.kind=="city":return "inn" if s.tracing else "dungeon"
	if room(l)!=job(s):return "exit"
	var n:=stage(s,job(s))
	if s.tracing:return SITES[[3,5,3,5,3,5][n]]
	if not l.done("chest"):return "chest"
	return SITES[[0,2,2,0,2,1,2][n]]

static func labels(k:int,n:int,side:int)->Array:
	if k==TRACE:
		if side>=0:return ["Кружка","Уголь","Чистый жетон" if side==0 else "Оттиск"]
		return [["Взять кружку","Кружка взята","Вернуть жетон","Кружка","Прижать край","Бумага натянута"][n],
			"Взять уголь" if n<3 else "Уголь",
			["Жетон","Смыть грязь","Клеймо","Штриховать","Бумага","Снять оттиск"][n]]
	if side>=0:return ["Лоток","Призма","Целый пропуск" if not side else "Имя на просвет"]
	return ["Сполоснуть" if n==3 else "Взять воду",
		"Ждать луча" if n==5 else "Призма",
		["Пропуск","Смочить","Глина мокнет","Часть снята","Поставить угол","Свет","Прочесть имя"][n]]

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var side:int=s.witness.history.get(k,[REGION,l.kind,-1])[2]
	var n:=stage(s,k)
	var keys:=SITES.slice(0,3) if k==KEY else SITES.slice(3)
	var points:Array=BENCHES
	if k==KEY and not l.sites.has_all(keys):
		if side<0 and (s.current()!=ID or not s.active):return
		points=s.witness.Lock148.around(l,[l.sites.chest.pos,l.data.start,l.sites.exit.pos],SITES)
		if points.size()!=3:return
	var names:=labels(k,n,side)
	for j in 3:
		var key:String=keys[j]
		var i:=j if k==KEY else j+3
		if side<0 and (s.current()!=ID or not s.active or (s.oath and k==KEY)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=points[j]
			var obj:=MeshInstance3D.new()
			obj.name=key
			obj.position=Vector3(p.x,0.,p.y)
			obj.material_override=l.streets._material._material if k==TRACE else l.hollows._material
			obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(obj)
			l.sites[key]={"node":obj,"pos":p,"key":key,"state":-1}
			if i==3:
				var courier:Node3D=l.streets._actor("citizen",p+Vector2(-.65,-.54),.72)
				courier.reparent(obj)
			if i==1:
				var ray:=MeshInstance3D.new()
				obj.add_child(ray)
				ray.mesh=Art.new().ray()
				ray.material_override=obj.material_override
				ray.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				l.sites[key].ray=ray
		var item:Dictionary=l.sites[key]
		var mark:=n+(side+1)*10
		if item.state==mark:continue
		item.state=mark
		item.title=names[j]
		item.node.mesh=Art.new().build(i,n,side)
		if i==2:item.soak=0.
		if i==1:
			item.phase=0.
			item.aligned=false
			item.ray.position.y=1.09
			item.ray.visible=n in [5,6] or side==1
			item.ray.rotation.z=-.87 if n==5 else 0.

static func advance(l,n:int):
	var s=l.g.saga
	s.witness.progress[job(s)]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==KEY:s.signal_event("chest",REGION,"")
	else:s.signal_event("room",REGION,"inn")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Стас")
	l.g.save_game()
	if s.ready():s.open()

# Wet clay dries if the player leaves. Only the completed work survives a load.
static func tick(l,dt:float):
	if room(l)!=KEY or l.g.page!="" or not l.done("chest"):return
	var s=l.g.saga
	if not live(s) or s.tracing or not l.sites.has(SITES[2]):return
	var help:int=s.witness.history.get(TRACE,[REGION,"inn",-1])[2]
	if stage(s)==2:
		var card:Dictionary=l.sites[SITES[2]]
		if l.near(SITES[2]) and not l.danger():card.soak=minf(1.,card.soak+dt*(1.6 if help==0 else .62))
		else:card.soak=0.
		card.title="Отделить угол" if card.soak>=1. else "Глина · %d%%"%int(card.soak*100)
	elif stage(s)==5:
		var prism:Dictionary=l.sites[SITES[1]]
		prism.phase=fmod(prism.phase+dt,5.)
		prism.ray.rotation.z=-.87*cos(prism.phase*TAU/5.)
		prism.aligned=absf(prism.ray.rotation.z)<(.65 if help==1 else .39)
		prism.title="Закрепить!" if prism.aligned else "Ждать луча"

static func use(l,key:String):
	var i:=SITES.find(key)
	var k:=room(l)
	if i<0 or k<0 or (i>=3)!=(k==TRACE) or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if s.witness.history.has(k):
		var side:int=s.witness.history[k][2]
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	if k==TRACE:
		if i==3 and n==2:finish_job(l,0)
		elif i==3 and n==4:advance(l,5)
		elif i==3 and n in [0,3]:advance(l,1)
		elif i==4 and n in [0,1]:advance(l,3)
		elif i==5 and n in [1,3]:advance(l,n+1)
		elif i==5 and n==5:finish_job(l,1)
		else:l.g.note(hint(s),6.)
	elif not l.done("chest"):l.g.note(hint(s),6.)
	elif i==0 and n==3:finish_job(l,0)
	elif i==0 and n in [0,4]:advance(l,1)
	elif i==1 and n in [0,1]:advance(l,4)
	elif i==2 and n in [1,4]:advance(l,n+1)
	elif i==2 and n==2 and l.sites[key].soak>=1.:advance(l,3)
	elif i==1 and n==5 and l.sites[key].aligned:advance(l,6)
	elif i==2 and n==6:finish_job(l,1)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func ray()->Mesh:
		rod(Vector3.ZERO,U*1.0,.05,BRASS,GLASS,7)
		jewel(0.,1.,0.,.13,BRASS)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=1840+i
		for d:float in S:box(d*.37,.4,0.,.14,.8,.52,BEAM,WOOD)
		box(0.,.76,0.,1.17,.14,.73,OAK,WOOD)
		match i:
			0:
				band(0.,0.,.83,.38,.17,IRON,METAL)
				band(0.,0.,1.,.34,.035,WATER_BLUE,GLASS)
			1:
				for d:float in S:rod(X*.44*d+U*.82,X*.44*d+U*1.97,.052,BRONZE,METAL,7)
				jewel(0.,1.08,0.,.26,WATER_BLUE)
			2,5:
				box(0.,1.23,0.,.84,.76,.11,BRONZE,METAL)
				box(-.11,1.24,.09,.52,.64,.06,BRASS,METAL)
				box(.27,1.09,.09,.24,.34,.06,BRASS,METAL)
				var col:=OAK if side<0 else (IVORY if not side else WATER_BLUE)
				box(.27,1.41,.09,.24,.31,.06,col,METAL)
				if side>=0 or i==5 and n>=4:
					for j in 4:box(0.,1.07+.092*j,.14,.55,.032,.02,SOOT,CLOTH)
					jewel(.25,1.47,.14,.094,ROSE)
			3:
				band(0.,0.,.85,.21,.41,BRONZE,METAL)
				band(0.,0.,1.26,.24,.055,BRASS,METAL)
				band(0.,0.,1.32,.21,.025,WATER_BLUE,GLASS)
			4:
				for j in 3:rod(X*.2*(j-1)+U*.84,X*.2*(j-1)+U*1.29+Z*.18,.09,SOOT,WOOD,6)
		return finish()
