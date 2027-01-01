extends RefCounted

const ID:=231
const REGION:=12
const KEY:=924
const TRACE:=925
const SITES:=["rat231_throne","rat231_burrow","rat231_guard","rat231_scales","rat231_toll"]
const AFTER:=[
	"Под троном звякнула корона. Стая унесла её в нору и открыла проход.",
	"У прохода встали два усатых копейщика. Стая под твоей защитой."
]
const SIGNS:=[
	"Детям отдали полную меру сыра. Остаток вернули торговцам.",
	"Медная стружка осела на лапах сборщика. Вторую десятину брать некому."
]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n>=0 and n<=3
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and not l.vault and not l.annex and l.sites.has("boss") and l.level==l.hollows.floors(REGION)-1

static func hint(s)->String:
	if s.tracing:return [
		"На площади прочти список повинностей у памятника.",
		"Отмерь сыр детям на весах или вымани сборщика у лотка.",
		"Сдвинь гирю шагом влево. Отдай сыр, когда чаши сравняются.",
		"Сыпь стружку справа от лотка. Зайди с тыла и накрой сборщика."
	][stage(s,TRACE)]
	var l=s.g.locals
	if not room(l):return "Спустись через Золотую жилу в Чёрное ущелье."
	if not l.done("boss"):return "Победи хранителя у трона Крысиного Короля."
	return [
		"Подними корону с опустевшего трона.",
		"Верни корону стае у норы или подними копья у стойки дозора.",
		"Возьми канат у синего узла. Потяни к себе и отпусти корону в нору.",
		"Зови дозор, когда копья сойдутся. Встань между ними."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	var n:=stage(s,job(s))
	if s.tracing:
		if l.kind!="city":return "exit"
		return "landmark" if not n else SITES[3+int(n==3)]
	if l.kind=="city":return "dungeon"
	if not room(l):return "down" if l.kind=="dungeon" and not l.vault and not l.annex and l.sites.has("down") else "exit"
	if not l.done("boss"):return "boss"
	return SITES[1 if n in [1,2] else 2 if n==3 else 0]

static func install(l):
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return
	var city:bool=l.kind=="city"
	if not city and (not room(l) or not l.done("boss")):return
	var s=l.g.saga
	var k:=TRACE if city else KEY
	var n:=stage(s,k)
	var side:=result(s,k)
	var active:bool=side>=0 or (live(s) and k==job(s))
	var points:Array=[]
	if not city and active and not l.sites.has(SITES[0]):
		points=s.witness.Lock148.around(l,[l.sites.boss.pos,l.sites.get("chest",l.sites.exit).pos,l.sites.get("secret",l.sites.exit).pos],SITES)
		if points.size()!=3:return
	for i in range(3,5) if city else range(3):
		var key:String=SITES[i]
		if not active or (side>=0 and i!=0 and i!=(3 if city else 1)+side):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,i-2) if city else points[i]
			if not p.is_finite():return
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material if city else l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			var tool:=MeshInstance3D.new()
			tool.material_override=node.material_override
			tool.cast_shadow=node.cast_shadow
			node.add_child(tool)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1,"tool":tool}
		var a:Dictionary=l.sites[key]
		var stamp:=n+4*(1+side)
		if a.state==stamp:continue
		a.state=stamp
		a.title=["Трон","Нора","Дозор","Весы","Лоток"][i]
		a.node.mesh=Art.new().model(i,n,side)
		a.age=0.
		a.ready=false
		a.tool.visible=i>0 and side<0 and n==(2 if i in [1,3] else 3)
		if a.tool.visible:
			a.tool.mesh=Art.new().moving(i)
			a.tool.position=Vector3.ZERO
			a.tool.rotation=Vector3.ZERO

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	if n<2:return
	var i:=n+(1 if s.tracing else -1)
	if not l.sites.has(SITES[i]):return
	var a:Dictionary=l.sites[SITES[i]]
	var p:Vector2=l._pos()-a.pos
	match i:
		1:
			if p.distance_to(Vector2.UP*.61)<.31:a.age=1.
			if absf(p.x)>.4 or p.length()>1.05:a.age=0.
			var t:float=clampf((p.y+.61)/1.22,0.,1.)*a.age
			a.tool.position.y=1.3-t
			a.ready=t>.85
			a.title="Отпустить" if a.ready else "Тяни" if a.age else "К узлу"
		2:
			a.age+=dt
			var swing:=cos(float(a.age)*2.)
			a.tool.rotation.z=swing*.9
			a.ready=absf(swing)<.29 and p.length()<.32
			a.title="К оружию!" if a.ready else "К стойке" if p.length()>=.32 else "Жди"
		3:
			var tilt:=clampf(p.x+.52,-.4,.4)
			a.tool.rotation.z=tilt
			a.tool.position.y=.93
			a.ready=absf(tilt)<.2 and absf(p.y)<.47
			a.title="Раздать" if a.ready else "Левее" if tilt>0. else "Правее"
		4:
			if p.distance_to(Vector2.RIGHT*.61)<.32:a.age=3.4
			a.age=maxf(0.,a.age-dt)
			a.tool.position.x=clampf(a.age,0.,1.)*.77-.44
			a.ready=a.age>0. and p.distance_to(Vector2.UP*.61)<.32
			a.title="Поймать" if a.ready else "За лоток" if a.age else "Посыпь"

static func advance(l,n:int):
	var s=l.g.saga
	s.witness.progress[job(s)]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func listen(l)->bool:
	if not l.active or l.region!=REGION or l.kind!="city" or not l.near("landmark"):return false
	var s=l.g.saga
	if not live(s) or not s.tracing:return false
	if not stage(s,TRACE):advance(l,1)
	else:l.g.note(hint(s),6.)
	return true

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	if (i>=3 and l.kind!="city") or (i<3 and (not room(l) or not l.done("boss"))):return
	var s=l.g.saga
	var k:=KEY if i<3 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	if i==0 and not n:
		advance(l,1)
		return
	if not n or i==0:
		l.g.note(hint(s),6.)
		return
	side=int(i in [2,4])
	if n!=2+side:
		advance(l,2+side)
		return
	if not l.sites[key].ready:
		l.g.note(hint(s),6.)
		return
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==KEY:s.signal_event("boss",REGION,"dungeon")
	else:s.signal_event("landmark",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Лаит")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func crown(h:float):
		ring(0.,0.,h,.28,.17,.37,BRASS,METAL)
		for j in 6:
			var angle:=TAU*j/6.
			jewel(.32*cos(angle),h+.19,.32*sin(angle),.08,ROSE if j%2 else BRASS)

	func spear(x:float):
		rod(X*x,X*x+U*1.6,.036,OAK,WOOD)
		rod(X*x+U*1.55,X*x+U*1.92,.08,IVORY,METAL)

	func mouse(x:float,h:float):
		stone(X*x+U*h,Vector3(.23,.15,.29),STONE_GREY,CLOTH,8)
		for d:float in S:
			jewel(x+.15*d,h+.19,.09,.09,SOOT,CLOTH)
			jewel(x+.086*d,h+.1,.246,.03,ROSE)
		stem([X*x+U*h-Z*.21,X*(x-.36)+U*h-Z*.39,X*(x-.54)+U*h-Z*.26],[.036,.022,.012],ROSE,CLOTH,6)

	func pan():
		rod(-X*.81,X*.81,.045,BRASS,METAL)
		for d:float in S:
			band(d*.69,0.,.02,.24,.07,IRON,METAL)
			band(d*.69,0.,.09,.165,.17,FIRE if d>0 else BRASS,CLOTH)

	func moving(i:int)->Mesh:
		match i:
			1:crown(0.)
			2:spear(0.)
			3:pan()
			4:mouse(0.,.85)
		return finish()

	func model(i:int,n:int,side:int)->Mesh:
		rng.seed=2310+i
		match i:
			0:
				box(0.,.43,0.,1.27,.86,.79,BEAM,WOOD)
				box(0.,1.1,-.38,1.34,1.51,.16,ROSE,CLOTH)
				for d:float in S:box(.61*d,.8,0.,.13,.63,.85,BRASS,METAL)
				if not n and side<0:crown(.88)
				elif side==1:mouse(0.,1.05)
			1:
				band(0.,0.,0.,.5,.08,SOOT,CLOTH)
				ring(0.,0.,.06,.41,.18,.54,IRON,METAL)
				if side==0:mouse(.39,.36)
				elif n==2:
					band(0.,-.61,.01,.19,.04,WATER_BLUE,LIGHT)
					band(0.,.61,.01,.19,.04,BRASS,LIGHT)
					rod(U*.21,U*1.44,.024,OAK,WOOD)
			2:
				box(0.,.13,-.25,1.44,.26,.36,BEAM,WOOD)
				for d:float in S:
					spear(d*.61)
					if side==1:mouse(d*.41,.41)
				if n==3 and side<0:band(0.,0.,.02,.28,.04,BRASS,LIGHT)
			3:
				band(0.,0.,0.,.18,.93,OAK,WOOD)
				if side==0 or n!=2:
					shift_pan()
			4:
				box(0.,.32,0.,1.41,.64,.72,OAK,WOOD)
				for x:float in S:band(x*.46,0.,.65,.16,.11,FIRE,CLOTH)
				if side==1:box(0.,.71,0.,1.16,.08,.83,IRON,METAL)
				elif n==3:
					band(.61,0.,.02,.18,.04,BRASS,LIGHT)
					band(0.,-.61,.02,.18,.04,WATER_BLUE,LIGHT)
		return finish()

	func shift_pan():
		frame.origin=U*.93
		pan()
