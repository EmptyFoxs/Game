extends RefCounted

const ID:=210
const REGION:=19
const KEY:=840
const TRACE:=841
const SITES:=["names210_roll","names210_copper","names210_silver","names210_stone","names210_guard","names210_runner"]
const TEMPLE:=[Vector2(0.,1.05),Vector2(-2.95,3.95),Vector2(3.65,3.97)]
const SLAB:=Vector2(1.14,.14)
const AFTER:=[
	"На зов Оркуса вышла тень гонца с Фронтира.",
	"Печати совпали. На пустой строке тёплый след пера."
]
const SIGNS:=[
	"Обе бирки на камне. У караула снова есть имена.",
	"Позывной гонца — медь, серебро, медь."
]

# 1..3 count notes in the call. 4 is a blank roll, then one bit per impression.
static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=7) or (k==TRACE and n<=3))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func hint(s)->String:
	if s.tracing:return [
		"Найди две бирки или постой на синей плите у камня.",
		"Осталась бирка гонца. Её оставили у дорожной сумки.",
		"Осталась бирка стража у щита.",
		"Верни обе бирки к памятному камню."
	][stage(s,TRACE)]
	return [
		"Храм. Медь, серебро, медь. Или возьми список у Оркуса.",
		"Теперь ударь в серебро. Чтобы сменить путь, возьми список.",
		"Замкни зов ударом в медь. Или возьми список.",
		"В книге Оркуса проступило имя. Назови его.",
		"Сними печати с колоколов или верни лист Оркусу.",
		"Сними серебряную печать.",
		"Сними медную печать.",
		"Сверь оба оттиска с книгой Оркуса."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if s.tracing:return SITES[[3,5,4,3][stage(s,TRACE)]] if l.kind=="city" else "exit"
	if l.kind=="city":return "temple"
	return SITES[[1,2,1,0,1,2,1,0][stage(s)]] if l.kind=="temple" else "exit"

static func title(i:int,n:int,side:int)->String:
	if side>=0:return ["Тень гонца" if side==0 else "Пустая строка","Медь","Серебро","Имена" if side==0 else "Силуэт","Щит","Сумка"][i]
	if i==0:
		if n==3:return "Назвать имя"
		if n==7:return "Сверить список"
		if n>=4:return "Вернуть лист" if n==4 else "Книга Оркуса"
		return "Взять список"
	if i<3:
		if n>=4:return "Оттиск снят" if n&i else ("Медная печать" if i==1 else "Серебряная печать")
		return "Медный звон" if i==1 else "Серебряный звон"
	if i==3:return "Вернуть бирки" if n==3 else "Прорезь в камне"
	return ("Щит" if i==4 else "Сумка") if n&(i-3) else ("Бирка стража" if i==4 else "Бирка гонца")

static func install(l):
	if not l.active or l.region!=REGION or not l.sites.has("exit") or l.kind not in ["city","temple"]:return
	var s=l.g.saga
	var k:=KEY if l.kind=="temple" else TRACE
	var n:=stage(s,k)
	var side:=result(s,k)
	for j in 3:
		var i:=j if k==KEY else j+3
		var key:String=SITES[i]
		if side<0 and (not applies(s) or not s.active):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=TEMPLE[j] if k==KEY else s.witness.Ribbon190.place(l,[4,1,2][j])
			if not p.is_finite():return
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i==0:
				var orcus:Node3D=l.streets._actor("gravekeeper",p+Vector2(.72,-.58),-.54)
				orcus.reparent(node)
			if i==3:
				var figure:=MeshInstance3D.new()
				figure.mesh=Art.new().silhouette()
				figure.material_override=node.material_override
				figure.cast_shadow=node.cast_shadow
				node.add_child(figure)
				l.sites[key].figure=figure
		var it:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if it.state==mark:continue
		it.state=mark
		it.title=title(i,n,side)
		it.node.mesh=Art.new().build(i,n,side)
		it.age=0.
		if i==3:it.figure.visible=false

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.kind!="city" or not l.sites.has(SITES[3]) or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s) or not s.tracing or stage(s,TRACE)==3:return
	var it:Dictionary=l.sites[SITES[3]]
	var held:bool=l._pos().distance_to(it.pos+SLAB)<.5
	it.age=minf(1.5,it.age+dt) if held else 0.
	it.figure.visible=held
	it.figure.position.y=-1.5+it.age
	it.title="Узнать гонца" if it.age>=1.5 else ("Вглядись · %d%%"%int(it.age*100./1.5) if held else "Прорезь в камне")

static func advance(l,n:int):
	var s=l.g.saga
	if n==0:s.witness.progress.erase(job(s))
	else:s.witness.progress[job(s)]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==KEY:s.signal_event("room",REGION,"temple")
	else:s.signal_event("landmark",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Оркус")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	if l.kind!=("temple" if i<3 else "city"):return
	var s=l.g.saga
	var k:=KEY if i<3 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):
		if live(s):l.g.note(hint(s),6.)
		return
	var n:=stage(s,k)
	if i==3:
		if n==3:finish_job(l,0)
		elif l.sites[key].age>=1.5 and l._pos().distance_to(l.sites[key].pos+SLAB)<.5:finish_job(l,1)
		else:l.g.note(hint(s),6.)
	elif i>3:advance(l,n|(i-3))
	elif i==0:
		if n in [3,7]:finish_job(l,int(n==7))
		elif n<3:advance(l,4)
		elif n==4:advance(l,0)
		else:l.g.note(hint(s),6.)
	elif n>=4:advance(l,n|i)
	elif n<3:
		l.g.sound.play("parry" if i==1 else "crystal")
		advance(l,n+1 if i==[1,2,1][n] else int(i==1))
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func runner(at:Vector3):
		var old:=start(at)
		ring(0.,0.,.11,.33,1.04,.17,WATER_BLUE,CLOTH)
		stone(U*1.25,Vector3(.202,.23,.215),SOOT,CLOTH,10)
		band(0.,0.,1.34,.236,.1,WATER_BLUE,CLOTH)
		rod(X*.17+U*.97+Z*.135,X*(-.29)+U*.49+Z*.25,.052,BRASS,METAL)
		box(-.29,.49,.25,.39,.32,.17,OAK,WOOD)
		jewel(-.29,.49,.35,.065,BRASS)
		frame=old

	func silhouette()->Mesh:
		runner(-X*1.23+Z*.31)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=2100+i
		match i:
			0:
				box(0.,.45,0.,1.23,.86,.61,BEAM,WOOD)
				box(0.,.91,0.,1.37,.1,.95,OAK,WOOD)
				for d:float in S:
					box(.29*d,.99,0.,.55,.045,.82,IVORY,CLOTH)
					for j in 4:box(.29*d,1.02,.13*j-.3,.39,.018,.03,SOOT,METAL)
					if n>=4 and n&(1 if d<0 else 2) or side==1:jewel(.29*d,1.05,.28,.086,ROSE)
				if n==3 or side==0:runner(X*(-.98))
				for j in (n if n<=3 else 0):jewel((j-1)*.31,.71,.33,.093,IVORY if j==1 else BRONZE)
			1,2:
				var col:=BRONZE if i==1 else IVORY
				for d:float in S:box(d*.59,.9,0.,.13,1.8,.18,BEAM,WOOD)
				box(0.,1.82,0.,1.54,.16,.22,OAK,WOOD)
				rod(U*1.76,U*.56,.054,IRON,METAL)
				ring(0.,0.,.79,.46,1.56,.21,col,METAL)
				band(0.,0.,.72,.49,.11,col,METAL)
				jewel(0.,.58,0.,.146,BRASS)
				if (n>=4 and n&i) or side==1:box(.59,.88,.15,.21,.48,.05,ROSE,CLOTH)
			3:
				for d:float in S:
					box(d*.325,.94,0.,.51,1.88,.49,IRON,METAL)
					if n&(1 if d<0 else 2) or side==0:jewel(d*.325,1.13,.29,.16,BRASS)
				box(0.,1.92,0.,1.36,.22,.56,BRONZE,METAL)
				if side==1:runner(X*SLAB.x+Z*SLAB.y)
				if n<3 and side<0:band(SLAB.x,SLAB.y,.04,.49,.068,WATER_BLUE,GLASS)
			_:
				band(0.,0.,0.,.34,.68,OAK,WOOD)
				if i==4:stone(U*.91,Vector3(.49,.62,.12),IRON,METAL,11)
				else:box(0.,.84,0.,.76,.48,.41,OAK,WOOD)
				if side<0 and not (n&(i-3)):jewel(0.,.91,.26,.16,BRASS)
		return finish()
