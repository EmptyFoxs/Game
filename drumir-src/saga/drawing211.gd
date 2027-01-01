extends RefCounted

const Figure=preload("res://portraits/figure.gd")
const ID:=211
const REGION:=18
const KEY:=844
const TRACE:=845
const SITES:=["drawing211_report","drawing211_child","drawing211_roll","drawing211_names","drawing211_page","drawing211_fold","drawing211_tree"]
const HOUSE:=[Vector2(-2.23,-.29),Vector2(2.17,-.64),Vector2(0.,.76)]
const AFTER:=[
	"Алёнка сама вписала в отчёт просьбу вернуть дядю Глеба. Младкор оставил ей место рядом с собой.",
	"На столе Младкора лежит сшитый список. Напротив имени Глеба вместо отметки открылся глаз."
]
const SIGNS:=[
	"Семья узнала почерк. Алёнка больше не боится идти к Младкору.",
	"На карте Древа ветка указала на Глеба. Теперь его имя можно найти по этой метке."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=6) or (k==TRACE and n<=4))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func hint(s)->String:
	if s.tracing:return [
		"В доме возьми рисунок Алёнки.",
		"Сложи лист на доске справа или примерь ветку к карте Древа посередине.",
		"Обойди доску с другой стороны и прижми второй сгиб.",
		"Верни сложенное письмо семье у рисунка.",
		"У карты поверни ветку к стволу и прижми кальку."
	][stage(s,TRACE)]
	return [
		"В городе найди Младкора за столом с отчётом.",
		"Приведи Алёнку к Младкору или собери обе половины списка в любом порядке.",
		"Веди Алёнку к столу. Если она отстала, подожди её.",
		"У пропавших смести лист влево. Когда сойдутся строки, сшей листы.",
		"У спасённых смести лист вправо. Когда сойдутся строки, сшей листы.",
		"Приложи обе половины к отчёту Младкора.",
		"Дай Алёнке вписать просьбу в отчёт Младкора."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	if s.tracing:
		if l.kind=="city":return "house"
		return SITES[[4,5,5,4,6][stage(s,TRACE)]] if l.kind=="house" else "exit"
	return SITES[[0,1,0,3,2,0,0][stage(s)]] if l.kind=="city" else "exit"

static func title(i:int,n:int,side:int)->String:
	match i:
		0:return "Младкор" if side<0 else ("Просьба Алёнки" if side==0 else "Имена пропавших")
		1:return "Алёнка" if n not in [2,6] and side!=0 else "Мелки"
		2:return "Спасённые"
		3:return "Пропавшие"
		4:return "Рисунок Алёнки" if n!=3 else "Передать семье"
		5:return "Второй сгиб" if n==2 else "Сложить рисунок"
		_:return "Карта Древа" if n!=4 else "Повернуть ветку"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","house"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=KEY if l.kind=="city" else TRACE
	var side:=result(s,k)
	var n:=stage(s,k)
	for i in (range(4) if k==KEY else range(4,7)):
		var key:String=SITES[i]
		if side<0 and (not live(s) or s.tracing!=(k==TRACE)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,i) if i<4 else HOUSE[i-4]
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.position=Vector3(p.x,0.,p.y)
			node.name=key
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1}
			if i in [0,1]:
				var actor:=Figure.new()
				node.add_child(actor)
				actor.make("Алёнка" if i==1 else "Младкор")
				actor.position=Vector3(-.71,0.,-.66)
				actor.rotation.y=.72
				l.sites[key].person=actor
		var item:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if item.state==mark:continue
		item.state=mark
		item.title=title(i,n,side)
		item.node.mesh=Art.new().build(i,n,side)
		if i in [2,3]:
			item.aligned=false
			item.held=0.
			if not item.has("slip"):
				var slip:=MeshInstance3D.new()
				slip.mesh=Art.new().slip()
				slip.material_override=item.node.material_override
				slip.cast_shadow=item.node.cast_shadow
				item.node.add_child(slip)
				item.slip=slip
			item.slip.visible=n+i==6 and n in [3,4]
			item.slip.position.x=0.
		if i==1:
			item.path=[]
			item.last=Vector2.INF
			var home:Vector2=l.sites[SITES[0]].pos-item.pos+Vector2(.7,-.29) if n==6 or side==0 else Vector2(-.44,-.24)
			item.person.position=Vector3(home.x,0.,home.y)
			item.person.rotation.y=-.7 if n==6 or side==0 else .7

static func change(l,n:int,msg:=""):
	var s=l.g.saga
	s.witness.progress[TRACE if s.tracing else KEY]=n
	install(l)
	l.g.note(hint(s) if msg.is_empty() else msg,6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=TRACE if s.tracing else KEY
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==KEY:s.signal_event("meet",REGION,s.speaker())
	else:s.signal_event("room",REGION,"house")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Младкор")
	l.g.save_game()
	if s.ready():s.open()

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if l.kind=="city" and l.sites.has_all(SITES.slice(0,2)):
		for id in [0,1]:
			var actor:Node3D=l.sites[SITES[id]].person
			if actor.global_position.distance_squared_to(l.g.hero.global_position)<100.:actor.animate(dt)
	if not live(s):return
	if l.kind=="city" and not s.tracing and stage(s) in [3,4]:
		var i:=6-stage(s)
		if not l.sites.has(SITES[i]):return
		var page:Dictionary=l.sites[SITES[i]]
		var x:float=clampf(l._pos().x-page.pos.x,-1.22,1.22)
		var seam:float=.66 if i==2 else -.66
		page.slip.position.x=(x-seam)*.42
		var centered:bool=l.near(SITES[i]) and absf(x-seam)<(.54 if result(s,TRACE)==1 else .33)
		page.held=page.held+dt if centered else 0.
		var fit:bool=page.held>=.28
		var label: String="Сшить листы" if fit else "Придержи лист" if centered else ("Вправо" if x<seam else "Влево")
		if page.aligned!=fit or page.title!=label:
			page.aligned=fit
			page.title=label
			l.g.hud.queue_redraw()
	if l.kind!="city" or s.tracing or stage(s)!=2 or not l.sites.has_all(SITES.slice(0,2)):return
	var item:Dictionary=l.sites[SITES[1]]
	var actor:Node3D=item.person
	var here:Vector2=item.pos+Vector2(actor.position.x,actor.position.z)
	var hero:Vector2=l._pos()
	var desk:Vector2=l.sites[SITES[0]].pos+Vector2(.7,-.29)
	var arriving:bool=l.near(SITES[0])
	if arriving:hero=desk
	var margin:=.065 if arriving else .64
	if here.distance_to(hero)>margin and (item.last.distance_to(hero)>.5 or (arriving and item.last!=desk)):
		item.last=hero
		item.path=Array(l.nav.plan(here,hero))
	if here.distance_to(hero)>margin and not item.path.is_empty():
		var point:Vector2=item.path[0]
		var p:=here.move_toward(point,dt*(5.8 if result(s,TRACE)==0 else 3.2))
		actor.position=Vector3(p.x-item.pos.x,0.,p.y-item.pos.y)
		actor.rotation.y=atan2(point.x-here.x,point.y-here.y)
		if p.distance_to(point)<.05:item.path.pop_front()
	if arriving and here.distance_to(desk)<.09:change(l,6)

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or l.kind!=("city" if i<4 else "house") or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=KEY if i<4 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or s.tracing!=(k==TRACE):return
	var n:=stage(s,k)
	var dx:float=l._pos().x-l.sites[key].pos.x
	if i==0 and n==0:change(l,1)
	elif i==0 and n in [5,6]:finish_job(l,int(n==5))
	elif i==1 and n in [1,3,4]:change(l,2)
	elif i in [2,3] and n==1:change(l,i+1)
	elif i in [2,3] and n+i==6 and l.sites[key].aligned:change(l,5)
	elif i==4 and n==0:change(l,1)
	elif i==4 and n==3:finish_job(l,0)
	elif i==5 and n in [1,2]:
		if dx<-.32 and n==1:change(l,2)
		elif dx>.32 and n==2:change(l,3)
		else:l.g.note("Прижми лист слева." if n==1 else "Прижми лист справа.",5.)
	elif i==6 and n==1:change(l,4)
	elif i==6 and n==4:
		if dx<-.32:finish_job(l,1)
		else:l.g.note("Совмести ветку со стволом слева от карты.",5.)
	else:l.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	func slip()->Mesh:
		box(0.,.95,0.,.44,.042,.68,WATER_BLUE,CLOTH)
		for j in 4:box(0.,.98,(j-1.5)*.13,.42,.014,.032,SOOT,METAL)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=2110+i
		if i==1:
			band(0.,0.,.03,.26,.43,BRASS,METAL)
			for j in 3:rod(U*.3,U*.72+X*(j-1)*.21,.05,[ROSE,FIRE,WATER_BLUE][j],CLOTH)
			return finish()
		for a:float in S:box(a*.38,.37,0.,.11,.74,.55,BEAM,WOOD)
		box(0.,.76,0.,1.1,.1,.82,OAK,WOOD)
		var fold:bool=i==5 and n in [2,3] or i==4 and side==0
		box(0.,.85,0.,.51 if fold else .93,.06,.67,IVORY,CLOTH)
		if i==6 or i==4 and side!=0 or i==0 and side==0:
			rod(Vector3(0.,.91,.25),Vector3(0.,.91,-.25),.03,BEAM,WOOD)
			var x:=.31 if i!=6 or side==1 else -.31
			rod(U*.91,Vector3(x,.91,-.22),.035,BEAM,WOOD)
			jewel(x,.95,-.22,.08,ROSE,LIGHT)
		else:
			for j in 4:box(0.,.9,(j-1.5)*.13,.31 if fold else .6,.02,.032,SOOT,METAL)
			if side==1 or i==2 and n in [3,5] or i==3 and n in [4,5]:
				jewel(.34,.96,0.,.09,WATER_BLUE,LIGHT)
		return finish()
