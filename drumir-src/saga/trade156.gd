extends RefCounted

const ID:=156
const KEY:=625
const REGION:=3
const SITES:=["trade156_cage","trade156_bales","trade156_buyer","trade156_store","trade156_blind"]
const SPOTS:=[Vector2(-3.15,2.38),Vector2(-3.35,-2.4),Vector2(-.16,1.03),Vector2(3.08,-3.48),Vector2(2.58,.38)]
const AFTER:=[
	"За решёткой тюк. Пленник на воле, а покупатель унёс адрес.",
	"Склад полка у Северных ворот. Пленник в клетке."
]
const RED:=1
const BLUE:=2
const FOLLOW:=3
const HIDDEN:=4
const DELIVERED:=5
const COLOURS:=["","алый","синий"]

static func valid(n:int)->bool:return n>=0 and n<=DELIVERED
static func live(s)->bool:
	return s.active and s.current()==ID and s.tracing and not s.receipt and not s.ready() and not s.witness.history.has(KEY)
static func stage(s)->int:return s.witness.progress.get(KEY,0)
static func _here(l)->bool:return l.active and l.kind=="market" and l.region==REGION and l.sites.has("market")
static func _ribbon(s)->int:return BLUE if s.witness.history.get(620)==[REGION,"city",1] else RED

static func hint(s)->String:
	match stage(s):
		RED,BLUE:
			if stage(s)==_ribbon(s):return "Ленты совпали. Подмени пленника у клетки."
			return "Нужен "+COLOURS[_ribbon(s)]+" тюк. Перебери товар слева."
		FOLLOW:return "За покупателем! Укройся за ширмой справа."
		HIDDEN:return "Оставайся за ширмой, пока покупатель идёт к складу."
		DELIVERED:return "Покупатель ушёл. Сними адрес с ящика на складе."
	return "Слева тюки для подмены. Или проследи за покупателем."

static func route(l)->String:
	if not _here(l) or not live(l.g.saga):return ""
	var n:=stage(l.g.saga)
	if n==DELIVERED:return SITES[3]
	if n>=FOLLOW:return SITES[4]
	if n==_ribbon(l.g.saga):return SITES[0]
	return SITES[1]

static func _title(i:int,n:int,side:int)->String:
	if side==0:return ["Тюк в клетке","Остатки ткани","Пустой прилавок","Закрытый склад","Ширма"][i]
	if side==1:return ["Пленник","Тюки","Пустой прилавок","Адрес полка","Ширма"][i]
	match i:
		0:return "Подменить" if n in [RED,BLUE] else "Осмотреть ленту"
		1:return ["Взять алый тюк","Сменить на синий","Вернуть тюк"][n] if n<FOLLOW else "Тюки"
		2:return "Прервать слежку" if n>=FOLLOW else "Проследить"
		3:return "Снять адрес" if n==DELIVERED else "Склад"
	return "Укрыться" if n==FOLLOW else "Ширма"

# Only the last completed leg survives a save. The buyer retraces the
# unfinished leg on entry, never skipping the player's stop at the screen.
static func _move(site:Dictionary,n:int,t:float):
	var actor:Node3D=site.subject34
	var p:Vector2=SPOTS[2]
	var to:=p
	if n==FOLLOW:to=SPOTS[4]+Vector2(.45,-.54)
	if n==HIDDEN:
		p=SPOTS[4]+Vector2(.45,-.54)
		to=SPOTS[3]+Vector2(.38,0.)
	var rel:Vector2=p.lerp(to,t)-SPOTS[2]
	actor.position=Vector3(rel.x,0.,rel.y)
	actor.rotation.y=(to-p).angle_to(Vector2.DOWN) if p!=to else 0.
	actor.walking(t<1. and p!=to)
	site.travel=t

static func install(l):
	if not _here(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"market",-1])[2]
	var n:=stage(s)
	if side<0 and not live(s):
		for key in SITES:
			if not l.sites.has(key):continue
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	for i in SITES.size():
		var key:String=SITES[i]
		var p:Vector2=SPOTS[i]
		if not l.sites.has(key):
			var part:=MeshInstance3D.new()
			part.name=key
			part.material_override=l.streets._material._material
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			part.position=Vector3(p.x,0.,p.y)
			l.root.add_child(part)
			l.sites[key]={"key":key,"node":part,"pos":p,"mark":-1}
			if i==0 or i==2:
				var npc:Node3D=l.streets._actor("citizen" if i==0 else "merchant",p)
				npc.reparent(part,false)
				npc.position=Vector3.ZERO
				l.sites[key].subject34=npc
				l.sites[key].aim34=1.
		var item:Dictionary=l.sites[key]
		var mark:=n if side<0 else DELIVERED+1+side
		if item.mark==mark:continue
		item.title=_title(i,n,side)
		item.mark=mark
		item.node.mesh=Art.new().build(i,n,side,_ribbon(s))
		if i==0:
			item.subject34.scale=Vector3.ONE*.85
			item.subject34.position=Vector3(1.6,0.,1.84) if side==0 else Vector3.UP*.12
		if i==2:
			item.waiting=false
			item.subject34.visible=side<0 and n!=DELIVERED
			_move(item,n,0.)

static func _save(l,n:int,msg:=""):
	var s=l.g.saga
	if n:s.witness.progress[KEY]=n
	else:s.witness.progress.erase(KEY)
	install(l)
	var line:String=hint(s) if msg.is_empty() else msg
	l.g.note(line,5.)
	l.g.trail.speech.say(l.g.trail,line,"Стас")
	l.g.save_game()

static func tick(l,dt:float):
	if not _here(l) or not l.sites.has(SITES[2]) or l.g.page!="":return
	var n:=stage(l.g.saga)
	if n not in [FOLLOW,HIDDEN] or not live(l.g.saga):return
	var buyer:Dictionary=l.sites[SITES[2]]
	if l.near(SITES[3],1.85):
		_save(l,0,"Покупатель заметил тебя у склада. Начни у прилавка.")
		return
	if n==HIDDEN and not l.near(SITES[4]):
		_save(l,0,"Ты вышел из укрытия. Покупатель вернулся к прилавку.")
		return
	if buyer.travel<1.:_move(buyer,n,minf(1.,buyer.travel+dt/2.6))
	# A quick walker can duck behind the screen before the buyer passes.
	if n==FOLLOW and buyer.waiting:
		if not l.near(SITES[4]):buyer.waiting=false
		elif buyer.travel>=1.:_save(l,HIDDEN)
	elif n==HIDDEN and buyer.travel>=1.:_save(l,DELIVERED)

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not _here(l) or not l.near(key):return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],6.)
		return
	if not live(s):return
	var n:=stage(s)
	match i:
		0:
			if n!=_ribbon(s):
				l.g.note("На решётке лента. Нужен "+COLOURS[_ribbon(s)]+" тюк с такой же лентой.",5.)
				return
		1:
			if n>=FOLLOW:l.g.note("Прерви слежку у прилавка, чтобы взять тюк.",5.)
			else:_save(l,(n+1)%3)
			return
		2:
			_save(l,0 if n>=FOLLOW else FOLLOW)
			return
		3:
			if n!=DELIVERED:
				l.g.note("Нет накладной. Проследи за покупателем у прилавка.",5.)
				return
		4:
			if n==FOLLOW and l.sites[SITES[2]].travel>=1.:_save(l,HIDDEN)
			elif n==FOLLOW:
				l.sites[SITES[2]].waiting=true
				l.g.note("Тише. Пережди за ширмой, пока он пройдёт.",4.)
			else:l.g.note(hint(s),5.)
			return
	var side:=int(i==3)
	s.witness.history[KEY]=[REGION,"market",side]
	s.witness.progress.erase(KEY)
	s.signal_event("room",REGION,"market")
	install(l)
	l.g.note(AFTER[side],6.)
	l.g.trail.speech.say(l.g.trail,AFTER[side],"Стас")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	const SKY:=Color("4793ff")
	func bale(x:float,y:float,c:Color):
		rod(Vector3(x-.4,y,0.),Vector3(x+.4,y,0.),.24,IVORY,CLOTH,9)
		for d:float in S:rod(Vector3(x+d*.22,y,0.),Vector3(x+d*.34,y,0.),.25,c,CLOTH,9)

	func build(i:int,n:int,side:int,ribbon:int)->Mesh:
		rng.seed=1560+i
		match i:
			0:
				box(0.,.06,0.,1.34,.12,1.15,BEAM,WOOD)
				for d:float in S:
					for j in range(-2,3):
						var p:=X*j*.31+Z*d*.53
						if side!=0 or d<0 or absi(j)==2:rod(p,p+U*1.83,.033,IRON,METAL,5)
					box(0.,1.8,d*.53,1.34,.11,.09,OAK,WOOD)
					box(d*.62,1.8,0.,.1,.11,1.14,OAK,WOOD)
				var c:=ROSE if ribbon==RED else SKY
				box(.5,1.5,.59,.22,.68,.05,c,CLOTH)
				if side==0:bale(0.,.37,c)
			1:
				box(0.,.29,0.,1.36,.58,.68,BEAM,WOOD)
				if n!=RED and not (side==0 and ribbon==RED):bale(-.2,.82,ROSE)
				if n!=BLUE and not (side==0 and ribbon==BLUE):bale(.17,1.32 if n!=RED and side!=0 else .82,SKY)
			2:
				box(-.6,.39,0.,.46,.78,.56,OAK,WOOD)
				band(-.6,0.,.84,.15,.18,BRASS,METAL,9)
			3:
				ashlar(U*.47,Vector3(.57,.47,.42),.04,OAK,WOOD)
				for d:float in S:box(.38*d,.47,0.,.1,.96,.87,IRON,METAL)
				if n==DELIVERED or side==1:
					box(0.,.65,.44,.46,.5,.035,IVORY,CLOTH)
					jewel(.08,.56,.49,.074,ROSE)
			4:
				for d:float in S:rod(X*d*.54,X*d*.54+U*1.48,.045,BRASS,METAL,7)
				for j in range(-3,4):box(j*.148,.8,.04*(j&1),.16,1.21,.062,PINE if j&1 else WATER_BLUE,CLOTH)
		return finish()
