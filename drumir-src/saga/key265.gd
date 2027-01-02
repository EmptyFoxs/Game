extends RefCounted

const ID:=265
const REGION:=0
const KEY:=1060
const TRACE:=1061
const SITES:=["key265_gate","key265_yard"]
const AFTER:=[
	"Посыльный оставил ключ у Элкила по своей воле. Из-за калитки он показал на нить у дороги.",
	"На ступенях памятника вы с посыльным нашли оборванную нить. На другом конце бьётся сердце."
]
const SIGNS:=[
	"Снятую струну повесили у стойки. Окажись кто во дворе, об этом первым узнает хозяин.",
	"Стрела так и торчит в соломенной шляпе. К древку привязана петля из сети наёмников."
]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n in range(6)
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0
static func room(l)->int:
	if not l.active or l.region!=REGION or not l.sites.has("exit"):return -1
	if l.kind=="city":return KEY
	if l.kind=="inn":return TRACE
	return -1

# The tine tuned in the music box determines which end of the tripwire is taut.
static func anchor(s)->int:return -1 if result(s,1057)==1 else 1

static func hint(s)->String:
	if s.tracing:return [
		"Осмотри растяжку у чёрного хода таверны.",
		"Слева возьми клещи. Справа надень шляпу на шест.",
		"Зажми дрожащий конец слева." if anchor(s)<0 else "Зажми дрожащий конец справа.",
		"Присядь за бочку внизу. Подними шляпу, когда лучник наведёт прицел на середину.",
		"Спусти тетиву. От центра веди клещи к свободному концу, пока струна не провиснет.",
		"Спрячься слева или справа. После выстрела осмотри стрелу в центре."
	][stage(s,TRACE)]
	return [
		"Найди Элкила на площади Ясного города. Попроси у него ключ.",
		"Слева доверь ключ посыльному. Справа позови его с собой.",
		"Оставь ключ на пороге в центре. Отойди вниз на шаг, дай гостю забрать его самому.",
		"Подоприте створку вдвоём. Встань у правой петли и дождись посыльного у левой.",
		"Отойди к Элкилу. Дождись, когда гость сам решит вернуться к нему.",
		"Проводи посыльного до памятника. Найдите на ступенях оборванную нить."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if l.kind=="city":
		if s.tracing:return "inn"
		if stage(s) in [0,4]:return "companion"
		return "landmark" if stage(s)==5 else SITES[0]
	return SITES[1] if l.kind=="inn" and s.tracing else "exit"

static func begin(l)->bool:
	if room(l)!=KEY or not l.near("companion") or l.visitor!="Элкил":return false
	var s=l.g.saga
	if not live(s) or s.tracing or l.danger() or l.g.hp<=0.:return false
	if not stage(s):advance(l,KEY,1)
	elif stage(s)==4:arrive(l,"companion")
	else:l.g.note(hint(s),6.)
	return true

static func listen(l)->bool:
	if room(l)!=KEY or not l.near("landmark"):return false
	var s=l.g.saga
	if not live(s) or s.tracing or stage(s)!=5 or l.danger() or l.g.hp<=0.:return false
	arrive(l,"landmark")
	return true

static func arrive(l,destination:String):
	var a:Dictionary=l.sites[SITES[0]]
	var feet:Vector2=a.pos+l.g.xz(a.person.position)
	var goal:Vector2=l.sites[destination].pos
	if feet.distance_to(goal)>2.25 or not l.clear_path(feet,goal,.03):
		l.g.note("Дождись посыльного у ступеней." if destination=="landmark" else "Элкил выглядывает за твою спину. Посыльный ещё в пути.",5.)
		return
	complete(l,KEY,stage(l.g.saga)%2)

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var key:String=SITES[int(k==TRACE)]
	var side:=result(s,k)
	var n:=stage(s,k)
	if side<0 and (not live(s) or k!=job(s) or (k==KEY and not n)):
		if l.sites.has(key):
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has(key):
		var p:Vector2=s.witness.Pendulum253.place(l,1013) if k==KEY else s.witness.Map256.press_site(l)
		if not p.is_finite():return
		var node:=MeshInstance3D.new()
		node.name=key
		node.position=Vector3(p.x,0.,p.y)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(node)
		l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
	var a:Dictionary=l.sites[key]
	var stamp:=n+10*(side+1)
	if a.state==stamp:return
	a.state=stamp
	a.age=.0
	a.ready=false
	a.step=0
	a.node.mesh=Art.new().build(k==TRACE,n,side)
	for child in a.node.get_children():child.queue_free()
	a.erase("tool")
	a.erase("person")
	if side>=0:
		a.title=(["Струна","Стрела"] if k==TRACE else ["Ключ","Две тропы"])[side]
		if k==KEY and not side:a.person=l.g.castbook.spawn(a.node,"Посыльный",Vector2(-.52,-.44))
		return
	a.title="Растяжка" if k==TRACE else "Калитка"
	if k==KEY:a.person=l.g.castbook.spawn(a.node,"Посыльный",Vector2(.06,-.64))
	if n>1 and (k==TRACE or n<4):a.tool=s.witness.Evac238.part(a.node,Art.new().tool(k==TRACE,n))
	tick_local(l,.0)

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var key:String=SITES[int(s.tracing)]
	if not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	var n:=stage(s,job(s))
	if not n:return
	var edge:=int(signf(d.x)) if absf(d.x)>.31 and d.length()<.96 else 0
	if n==1:
		a.title=(["Клещи","К краю","Шляпа"] if s.tracing else ["Доверить","К краю","Вместе"])[edge+1]
		return
	a.ready=false
	if s.tracing:yard(a,n,d,edge,anchor(s),dt)
	elif n>=4:
		# Given the key he walks independently, otherwise he waits and follows.
		var alone:=n==4
		var aim:Vector2=l.sites.companion.pos if alone else l._pos()
		var pos:Vector2=a.pos+l.g.xz(a.person.position)
		var distance:=pos.distance_to(aim)
		if distance>.75:
			var delta:Vector2=l.nav.towards(pos,aim,.27)*minf(dt*(2.44 if alone else 3.72),distance-.74)
			pos=l.nav.slide(pos,delta,.24)
			a.person.rotation.y=atan2(delta.x,delta.y)
			a.person.position=Vector3(pos.x-a.pos.x,0.,pos.y-a.pos.y)
		a.title="К Элкилу" if alone else "К ступеням"
	elif n==2:
		if d.length()<.26:a.step=1
		var space:=d.distance_to(Vector2.DOWN*1.04)<.28
		a.age=clampf(a.age+dt*(1. if space and a.step else -2.),.0,1.25)
		a.person.position.z=-.64+.58*a.age
		a.tool.position=Vector3(-.17 if a.step else -.54,.95 if a.step else 1.4,.11)
		a.ready=a.age>=1.23
		a.title="Отдать" if a.ready else "Жди" if space and a.step else "Шаг вниз" if a.step else "На порог"
	else:
		a.age=clampf(a.age+dt*(1. if edge>0 else -2.),.0,1.)
		a.person.position.x=.06-.68*a.age
		a.tool.position=Vector3(.0,1.14+a.age*.52,.0)
		a.ready=a.age>=.99 and edge>0
		a.title="Поднять" if a.ready else "Держи" if edge>0 else "К петле →"

static func yard(a:Dictionary,n:int,d:Vector2,edge:int,end:int,dt:float):
	a.age+=dt
	var center:=d.length()<.26
	match n:
		2:
			a.tool.position=Vector3(end*.57,.78+.054*sin(a.age*18.),.0)
			a.ready=edge==end
			a.title="Зажать" if a.ready else "Влево" if end<0 else "Вправо"
		3:
			var x:=.63*cos(a.age*2.)
			a.tool.position=Vector3(x,1.23,.0)
			var low:=d.distance_to(Vector2.DOWN*.6)<.27
			a.ready=low and absf(x)<.27
			a.title="Поднять" if a.ready else "Жди" if low else "Вниз"
		4:
			if center:a.step=1
			if edge==end:a.step=0
			a.tool.position=Vector3(clampf(d.x,-.53,.53),.78+(d.x*end*.44 if a.step else .0),.0)
			a.ready=a.step and edge==-end
			a.title="Разжать" if a.ready else "В центр" if not a.step else "Влево" if end>0 else "Вправо"
		5:
			if not a.step:
				if not edge:a.age=.0
				if a.age>1.12:a.step=1
			a.tool.position=Vector3(.0,1.36,.0)
			a.tool.rotation.z=.97 if a.step else .0
			a.ready=a.step and center
			a.title="Осмотреть" if a.ready else "В центр" if a.step else "В укрытие" if not edge else "Жди"

static func advance(l,k:int,n:int):
	var s=l.g.saga
	s.witness.progress[k]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func use(l,key:String):
	var k:=room(l)
	if k<0 or key!=SITES[int(k==TRACE)] or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s):return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	tick_local(l,.0)
	if (n==1 and (absf(d.x)<=.31 or d.length()>=.96)) or (n>1 and not a.ready):
		l.g.note(hint(s),6.)
		return
	if n<4:advance(l,k,1 if not n else 2+int(d.x>0.) if n==1 else n+2)
	elif k==TRACE:complete(l,TRACE,n%2)

static func complete(l,k:int,side:int):
	var s=l.g.saga
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("meet" if k==KEY else "room",REGION,s.speaker() if k==KEY else l.kind)
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Элкил")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func tool(trace:bool,n:int)->Mesh:
		if trace and n==5:
			band(.0,.0,.0,.33,.055,OAK,WOOD)
			band(.0,.0,.055,.18,.21,BRASS,CLOTH)
		elif trace and n==3:
			for j in 8:
				var p:=Vector3(.19*sin(j*PI/4.),.19*cos(j*PI/4.),.0)
				var q:=Vector3(.19*sin((j+1)*PI/4.),.19*cos((j+1)*PI/4.),.0)
				rod(p,q,.02,FIRE,LIGHT)
			jewel(.0,.0,.0,.035,FIRE,LIGHT)
		elif trace:
			for j:float in S:rod(Vector3(-j*.07,-.09,.0),Vector3(j*.16,.29,.0),.036,BRASS,METAL)
		elif n==3:box(.0,.0,.0,1.51,.13,.15,BRONZE,METAL)
		else:key_at(.0,.0)
		return finish()

	func key_at(x:float,y:float):
		jewel(x,y+.18,.0,.09,BRASS,LIGHT)
		box(x,y,.0,.056,.36,.06,BRASS,METAL)
		for i in 2:box(x+.064,y-.15+i*.088,.0,.12,.042,.06,BRASS,METAL)

	func build(trace:bool,n:int,side:int)->Mesh:
		for d:float in S:
			box(.76*d,.7,.0,.12,1.4,.14,BEAM,WOOD)
			jewel(.76*d,1.46,.0,.095,BRASS,METAL)
			ashlar(Vector3(.76*d,.12,.0),Vector3(.16,.12,.26),.045,STONE_GREY,STONE)
		if trace:
			if side==1:
				band(.0,.0,.88,.38,.076,OAK,WOOD)
				band(.0,.0,.94,.25,.26,BRASS,CLOTH)
				rod(Vector3(-.52,.93,-.3),Vector3(.47,1.2,.27),.032,IRON,METAL)
			elif side==0:
				for j in 4:band(.0,.0,.05+j*.042,.34,.034,BRASS,METAL)
			else:
				box(.0,.78,.0,1.52,.032,.04,FIRE,LIGHT)
				if n==3:band(.0,.56,.04,.22,.48,BEAM,WOOD)
		else:
			for j in 3:ashlar(Vector3(.0,.042,.32*j-.31),Vector3(.64,.042,.155),.02,STONE_GREY,STONE)
			if n<4 and side<0 and n!=3:box(.0,1.14,.0,1.51,.13,.15,OAK,WOOD)
			if side==0:key_at(.73,1.19)
			if side==1:
				for d:float in S:
					for j in 3:box(.29*d+.055*(j%2),.098,.32*j-.31,.107,.023,.19,BRASS,METAL)
		return finish()
