extends RefCounted

const ID:=234
const REGION:=34
const KEY:=936
const TRACE:=937
const SITES:=["lash234_column","lash234_crucible"]
const AFTER:=[
	"Соскоб со шва собран на белый платок. На опоре остались следы зубов.",
	"В колбе шевелится яд с хлыста. Сквозь чистое стекло видны парные бороздки."
]
const SIGNS:=[
	"В воде застыла стальная чешуйка. Сиреневый прикрыл ею ожог.",
	"Живая капля обвила клинок. Теперь кузнец знает, чем приманить тварь."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=5) or (k==TRACE and n<=3))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

# A single named patrol. Its remaining slots are saved by the ordinary pack
# system. A natural sting or an enemy in a nearby dungeon cannot replace it.
static func den(w)->Vector2:return w.center(REGION)+Vector2(27.,6.)
static func deploy(w)->Vector2:
	var s=w.g.saga
	if live(s) and not s.tracing and stage(s)<2:
		w.packs.ambush(den(w),["sting","sting"].slice(stage(s)))
	return target(w)

static func target(w)->Vector2:
	if stage(w.g.saga)>=2:return w.center(REGION)+w.g.locals.DOOR
	for f in w.g.foes:
		if not f.dead and f.has("pack") and f.pack.group==w.packs._quest_key(den(w)):return w.g.xz(f.node.position)
	return den(w)

static func credit(s,group:String):
	if not applies(s) or s.receipt or s.main_count or s.witness.history.has(KEY) or stage(s)>=2:return
	var w=s.g.wild
	if group!=w.packs._quest_key(den(w)):return
	# Kills during combat are persisted with loot by w.gain().
	s.witness.progress[KEY]=1 if w.packs._ambushes.has(group) else 2
	if not s.tracing:s.g.note(hint(s),4.)

static func hint(s)->String:
	if s.tracing:return [
		"Забери с наковальни в кузнице каплю живого металла.",
		"Слева остуди каплю в воде, справа подставь клинок.",
		"Шагни от горна справа к воде слева, пока металл горяч.",
		"Подведи клинок в центр и жди, пока капля обовьёт лезвие."
	][stage(s,TRACE)]
	return [
		"За восточными воротами убей двух тварей с хлыста.",
		"Убей вторую тварь у восточной стены.",
		"Вернись в Цитадель. Размотай хлыст у опоры купола.",
		"Слева возьми скребок или справа приставь колбу к желобу.",
		"Соскреби налёт по шву сверху вниз, обратно и снова вниз.",
		"Лови третью каплю в колбу. Переполнишь — начни снова."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if s.tracing:return SITES[1] if l.kind=="forge" else "forge" if l.kind=="city" else "exit"
	return SITES[0] if l.kind=="city" and stage(s)>=2 else "exit"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","forge"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var forge:bool=l.kind=="forge"
	var i:=int(forge)
	var key:String=SITES[i]
	var k:=TRACE if forge else KEY
	var n:=stage(s,k)
	var side:=result(s,k)
	if side<0 and (not live(s) or k!=job(s) or (not forge and n<2)):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:Vector2=Vector2(-2.15,.17) if forge else s.witness.Ribbon190.place(l,3)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		var tool:=MeshInstance3D.new()
		tool.material_override=node.material_override
		tool.cast_shadow=node.cast_shadow
		node.add_child(tool)
		l.sites[key]={"node":node,"tool":tool,"key":key,"pos":p,"state":-1}
	var a:Dictionary=l.sites[key]
	var stamp:=n+10*(1+side)
	if a.state==stamp:return
	a.state=stamp
	a.age=0.
	a.count=0
	a.ready=false
	a.title=(["Чешуя","Клинок"] if forge else ["Платок","Колба"])[side] if side>=0 else "Капля" if forge else "Опора"
	a.node.mesh=Art.new().build(forge,n,side)
	a.tool.visible=side<0 and n>=(2 if forge else 4)
	if a.tool.visible:
		a.tool.position=Vector3.ZERO
		a.tool.mesh=Art.new().moving(forge,n)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var key:String=SITES[int(s.tracing)]
	if not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var p:Vector2=l._pos()-a.pos
	var n:=stage(s,job(s))
	if n==(1 if s.tracing else 3):
		a.title=("К воде" if s.tracing else "Скребок") if p.x<-.28 else ("К клинку" if s.tracing else "Колба") if p.x>.28 else "Выбери край"
	elif n==4:
		if a.count<4 and p.distance_to(Vector2.UP*(.59 if not a.count%2 else -.59))<.28:a.count+=1
		a.tool.position.y=clampf(.86-p.y,.26,1.46)
		a.ready=a.count==4
		a.title="Собрать" if a.ready else "Вниз" if a.count%2 else "Вверх"
	elif n==5:
		a.age=fmod(a.age+dt,4.8)
		a.count=mini(4,int(a.age/.92))
		a.tool.position=Vector3(.51,1.44-fmod(a.age,.92),0.)
		a.ready=a.count==3
		a.title="Закрыть!" if a.ready else "Перелив" if a.count>=4 else "Капли %d/3"%a.count
	elif n==2 and s.tracing:
		if p.distance_to(Vector2.RIGHT*.57)<.26:a.age=1.8
		a.age=maxf(0.,a.age-dt)
		a.tool.position=Vector3(clampf(p.x,-.58,.58),.99,0.)
		a.ready=a.age>0. and p.distance_to(Vector2.LEFT*.57)<.3
		a.title="Закалить!" if a.ready else "К воде" if a.age else "В огонь"
	elif n==3 and s.tracing:
		a.age=clampf(a.age+dt*(1. if p.length()<.31 else -2.),0.,1.8)
		a.tool.position=Vector3(.55-a.age*.3,.93+a.age*.17,0.)
		a.ready=a.age>=1.8
		a.title="Снять" if a.ready else "Ближе" if p.length()>=.31 else "Жди"

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or l.kind!=["city","forge"][i] or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=TRACE if i else KEY
	var side:=result(s,k)
	if side>=0:
		l.g.note(SIGNS[side] if i else AFTER[side],6.)
		return
	if not live(s) or job(s)!=k:return
	var n:=stage(s,k)
	var base:=0 if i else 2
	if n<base:return
	var a:Dictionary=l.sites[key]
	if n<base+2:
		var dx:float=l._pos().x-a.pos.x
		if n==base:s.witness.progress[k]=n+1
		elif absf(dx)>.28:s.witness.progress[k]=n+1+int(dx>0.)
		install(l)
		l.g.note(hint(s),6.)
		l.g.save_game()
		return
	if not a.ready:
		l.g.note(hint(s),6.)
		return
	side=n-base-2
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if i:s.signal_event("room",REGION,"forge")
	else:s.signal_event("kill",REGION,"sting")
	install(l)
	var line:String=SIGNS[side] if i else AFTER[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Сиреневый")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func moving(forge:bool,n:int)->Mesh:
		if forge or n==5:stone(Vector3.ZERO,Vector3(.11,.16,.11),FIRE if n==2 else WATER_BLUE,METAL,8)
		else:
			box(0.,0.,.06,.49,.14,.17,IRON,METAL)
			rod(U*.01+Z*.13,U*.11+Z*.42,.052,OAK,WOOD)
		return finish()

	func build(forge:bool,n:int,side:int)->Mesh:
		if forge:
			box(0.,.37,-.27,1.55,.74,.83,BEAM,WOOD)
			for d:float in S:
				band(d*.55,-.19,.74,.26,.16,IRON,METAL)
				band(d*.55,-.19,.9,.22,.04,WATER_BLUE if d<0 else FIRE,LIGHT)
			if n==3 or side==1:
				rod(U*.76,U*1.61,.055,IVORY,METAL)
				rod(U*.97-X*.22,U*.97+X*.22,.04,BRASS,METAL)
				if side==1:ring(0.,0.,1.23,.13,.19,.14,WATER_BLUE,METAL)
			else:stone(U*.85,Vector3(.14,.045,.2),IVORY if side==0 else FIRE,METAL,8)
		else:
			band(0.,-.31,0.,.46,1.95,STONE_GREY,STONE)
			for h:float in [.05,1.75]:band(0.,-.31,h,.56,.17,BRASS,METAL)
			if side<0:
				stem([U*1.77-Z*.12,U*1.54+Z*.16,U*.91+Z*.17,U*.19+Z*.14],[.08,.063,.05,.018],ROSE,CLOTH,7)
			else:
				for j in 3:box(0.,1.+j*.15,.14,.18,.046,.07,SOOT,STONE)
			if n==5 or side==1:
				rod(U*1.44,U*1.44+X*.51,.047,BRASS,METAL)
				stone(X*.51+U*.34,Vector3(.21,.25,.21),WATER_BLUE if side==1 else IVORY,GLASS,8)
				band(.51,0.,.55,.1,.13,BRASS,METAL)
			elif side==0:box(-.52,.14,.29,.68,.09,.41,IVORY,CLOTH)
			else:
				band(-.52,0.,.02,.18,.04,BRASS,METAL)
				band(.52,0.,.02,.18,.04,WATER_BLUE,LIGHT)
		return finish()
