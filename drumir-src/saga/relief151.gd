extends RefCounted

# Time here is a cost per order. Walking, reading, and saving are free.
const KEY:=604
const SITES:=["relief151_block","relief151_shield","relief151_shift"]
const LABEL:=["Взять ручной блок","Поднять щит","Провести смену"]
const AFTER:=[
	"Щит принял первый залп. Под бронёй бойницы уцелел старый расчёт. На меди до сих пор видны обломки стрел.",
	"Смена успела к баллисте. Перед бойницей стоят запасные копья, в ров спущен спасательный трос."
]

static func live(s)->bool:
	return s.active and s.current()==151 and not s.oath and not s.tracing and not s.receipt and not s.ready()

static func stage(s)->int:return s.witness.progress.get(KEY,0)

static func valid(n:int)->bool:return n in [0,1,3,5,7,9,11,21,25]

static func left(n:int)->int:
	return 90-50*int(bool(n&4))-60*int(bool(n&8))+20*int(bool(n&16))

static func hint(s)->String:
	var n:=stage(s)
	if not n:return "В Костяной крепости прими командование у Тянь-Луна. Ходьба и чтение не отнимают время."
	var tool:="Возьми блок у тележки, он сбережёт 20 с."
	if n&2:tool="Блок в руках. Ближайший приказ займёт на 20 с меньше."
	if n&16:tool="Блок остался на первой позиции."
	var task:="Щит — 50 с, смена — 60 с."
	if n&4:task="Проведи смену к бойнице."
	if n&8:task="Подними щит над расчётом."
	return "В запасе %d с. %s %s"%[left(n),task,tool]

static func route(l)->String:
	if not l.active or l.kind!="city" or l.region!=2:return ""
	var s=l.g.saga
	if not live(s):return ""
	var n:=stage(s)
	if not n:return "companion"
	if n&12 and not n&18:return SITES[0]
	if n&4:return SITES[2]
	if n&8:return SITES[1]
	return SITES[1+int(s.witness.history.get(600)==[20,"dungeon",1])]

static func begin(l):
	var s=l.g.saga
	if not l.siege_briefing() or not live(s) or l.region!=2:return
	l.back()
	if not stage(s):s.witness.progress[KEY]=1
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func install(l):
	if not l.active or l.region!=2 or l.kind!="city" or not l.sites.has("landmark"):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[2,"city",-1])[2]
	var n:=stage(s)
	var visible:=side>=0 or (live(s) and n>0)
	var anchors:Array[Vector2]=[]
	for i in 3:
		var key:String=SITES[i]
		if not visible:
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		var point:Vector2=s.witness.Palms80.place(l,l.sites.landmark.pos,i,anchors,SITES)
		anchors.append(point)
		var mark:=n+32*(1+side)
		if l.sites.has(key):
			if l.sites[key].mark==mark:continue
			l.sites[key].node.queue_free()
		var model:=MeshInstance3D.new()
		model.name=key
		model.mesh=Art.new().build(i,n,side)
		model.material_override=l.streets._material._material
		model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		model.position=Vector3(point.x,0.,point.y)
		l.root.add_child(model)
		var title:String=LABEL[i]
		if side>=0:title=["Тележка расчёта","Избитый щит" if not side else "Створка бойницы","Спасённый расчёт" if not side else "Запасные копья"][i]
		elif i==0:
			if n&2:title="Вернуть блок"
			elif n&16:title="Пустая тележка"
		elif n&(2<<i):title="Щит поднят" if i==1 else "Смена на месте"
		else:title+=" · %d с"%[(50 if i==1 else 60)-20*int(bool(n&2))]
		l.sites[key]={"key":key,"node":model,"title":title,"mark":mark,"pos":point}

static func use(l,key:String):
	if not l.active or l.region!=2 or l.kind!="city" or not l.near(key):return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],6.)
		return
	var n:=stage(s)
	if not live(s) or not n:return
	var i:=SITES.find(key)
	if i==0:
		if n&16:
			l.g.note(hint(s),6.)
			return
		n^=2
	else:
		var flag:=2<<i
		if n&flag or left(n)<(50 if i==1 else 60)-20*int(bool(n&2)):
			l.g.note(hint(s),6.)
			return
		n|=flag
		if n&2:n=(n&~2)|16
	if (n&12)==12:
		var side:=int(i==1)
		s.witness.history[KEY]=[2,"city",side]
		s.witness.progress.erase(KEY)
		s.signal_event("siege",2,"defend")
		install(l)
		l.g.trail.speech.say(l.g.trail,AFTER[side],"Тянь-Лун")
		l.g.save_game()
		if s.ready():s.open()
		return
	s.witness.progress[KEY]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

class Art extends "res://craft24/geometry.gd":
	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=1510+i
		var done:=side>=0 or bool(n&(2<<i))
		if i==0:
			for j in 4:box(0,.38,.21*j-.315,1.32,.11,.195,OAK,WOOD)
			for x:float in S:
				rod(Vector3(.38*x,.32,-.51),Vector3(.38*x,.32,.51),.06,IRON,METAL,6)
				for z:float in S:
					var hub:=Vector3(.38*x,.31,z*.51)
					rod(hub-.06*Z,hub+.06*Z,.31,BEAM,WOOD,10)
					rod(hub-.085*Z,hub+.085*Z,.09,BRASS,METAL,7)
			if not n&18 and side<0:
				band(0,0,.44,.18,.37,BRASS,METAL,12)
				rod(.62*U-.26*Z,.62*U+.26*Z,.087,IRON,METAL,8)
		elif i==1:
			for x:float in S:
				ashlar(Vector3(.67*x,.2,0),Vector3(.17,.21,.25),.04,STONE_GREY,STONE)
				box(.67*x,.96,0,.12,1.58,.16,BEAM,WOOD)
			var y:=1.25 if done else .53
			for j in 7:
				var h:=1.-absf(3-j)*.085
				box(.175*(j-3),y,0,.171,h,.13,IRON if j%2 else BRONZE,METAL)
			for dy:float in S:box(0,y+.27*dy,.085,1.31,.073,.06,BRASS,METAL)
			rod(Vector3(0,y,0),Vector3(0,y,.22),.215,BRASS,METAL,12,.09)
			if side==0:
				for j in 4:
					var a:=Vector3(.23*j-.48,y+.12*(j%2),.1)
					rod(a,a+.44*Z-.16*X+.07*U,.022,OAK,WOOD,5)
		else:
			for x:float in S:box(.52*x,.61,0,.12,1.2,.16,BEAM,WOOD)
			for h:float in [.32,.93]:box(0,h,0,1.24,.12,.18,OAK,WOOD)
			for j in range(5 if done else 2):
				var p:=Vector3(.21*j-.42,0,.12)
				rod(p,p+1.47*U,.034,BEAM,WOOD,6)
				rod(p+1.47*U,p+1.83*U,.089,IVORY,METAL,6,.002)
				if done:box(p.x+.085,1.31,.13,.19,.26,.026,ROSE if side!=1 else PINE,CLOTH)
			if side==1:
				for j in 4:band(0,.43,.049*j,.045,.31,BRASS,WOOD,12)
		return finish()
