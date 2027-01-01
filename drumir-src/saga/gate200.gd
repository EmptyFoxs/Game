extends RefCounted

const ID:=200
const REGION:=17
const KEY:=800
const TRACE:=801
const SITES:=["gate200_fence","gate200_tally","gate200_barn","gate200_beds","gate200_stamp","gate200_list"]
const HOUSE:=[Vector2(-2.23,-.29),Vector2(2.17,-.64),Vector2(0.,.76)]
const AFTER:=[
	"Мира узнала почерк и забрала девочку к себе.",
	"Трое вышли из амбара. Теперь у Миры все семеро."
]
const SIGNS:=[
	"На тюфяке ночуют дети. У ограды нет давки.",
	"Четыре пропуска сверены. Мира проверила счёт."
]

# 1–3 are the two braces and the address. 4–8 carry a count of 0–4 missing travellers.
static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=8) or (k==TRACE and n<=4))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and (s.tracing or not s.oath) and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and result(s,TRACE if s.tracing else KEY)<0

static func hint(s)->String:
	if s.tracing:return [
		"Слева тюфяк для детей, справа печать для пропусков.",
		"Прижми край у стены. Иди по синей полосе к двери.",
		"Места готовы. Отметь у порога, кто останется ночевать.",
		"Нажми на печать, когда выйдут все четыре зубца.",
		"Отнеси оттиски к списку у порога."
	][stage(s,TRACE)]
	var n:=stage(s)
	if n>=4:return "Прошли 4 из 7. Счёты — %d. Сколько ждут в амбаре?"%(n-4)
	return [
		"Подопри ограду или пересчитай людей на счётах.",
		"Удержи левый золотой упор, пока доски не встанут на место.",
		"Стой на правой метке, пока не выйдет девочка.",
		"Забери адрес у девочки и передай Мире."
	][n]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	if s.tracing:
		if l.kind=="city":return "house"
		return SITES[[3,3,5,4,5][stage(s,TRACE)]] if l.kind=="house" else "exit"
	if l.kind!="city":return "exit"
	return SITES[2 if stage(s)==7 else (1 if stage(s)>=4 else 0)]

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","house"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=KEY if l.kind=="city" else TRACE
	var side:=result(s,k)
	var n:=stage(s,k)
	var names:=["Подпереть ограду","Счёты","Амбар","Раскатать тюфяк","Проверить пропуска","Список у порога"]
	if k==KEY:
		if side>=0:
			names[0]="Мира с девочкой" if side==0 else "Мира"
			names[1]="Семеро прошли" if side==1 else "Счёты"
			names[2]="Открытый амбар" if side==1 else "Амбар"
		elif n>=4:
			names[1]="Не хватает %d  ·  +1"%(n-4)
			names[2]="Позвать троих" if n==7 else "Проверить число"
		elif n!=0:names[0]=["","Левый упор","Правый упор","Взять листок"][n]
	else:
		if n in [2,4]:names[5]="Записать ночующих" if n==2 else "Сверить оттиски"
		if n in [1,2] or side==0:names[3]="Детская постель"
		if side==1:names[4]="Четыре пропуска"
	for i in (range(3) if k==KEY else range(3,6)):
		var key:String=SITES[i]
		if side<0 and (not live(s) or s.tracing!=(k==TRACE)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,[5,0,2][i]) if i<3 else HOUSE[i-3]
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.position=Vector3(p.x,0.,p.y)
			node.name=key
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1,"people":[]}
			if i in [0,2]:
				for j in (2 if i==0 else 3):
					var actor:Node3D=l.streets._actor("herald" if i==0 and j==1 else "citizen",p+Vector2((j-1)*.62,.62),.2*j)
					actor.reparent(node)
					if i==0 and j==0:actor.scale*=.66
					l.sites[key].people.append(actor)
			if i in [0,3,4]:
				var part:=MeshInstance3D.new()
				part.mesh=Art.new().moving(i)
				part.cast_shadow=node.cast_shadow
				var mat:=StandardMaterial3D.new()
				mat.vertex_color_use_as_albedo=true
				part.material_override=mat
				node.add_child(part)
				l.sites[key].part=part
		var item:Dictionary=l.sites[key]
		var mark:=n+10*(side+1)
		if item.state==mark:continue
		item.state=mark
		item.age=0.
		item.lit=false
		item.title=names[i]
		item.node.mesh=Art.new().build(i,n,side)
		if i==0:
			item.people[0].visible=side==0 or n in [1,2,3]
			item.people[1].position=Vector3(-.67,0.,.47)
			item.people[1].visible=side>=0 or n==3
			item.people[0].position=Vector3(.12,0.,.55 if side==0 or n==3 else -.68)
			item.part.visible=n in [1,2]
			item.part.position=Vector3(-1. if n==1 else 1.,.06,.82)
		if i==2:
			for actor in item.people:actor.visible=side==1
		if i==3:
			item.part.visible=n in [1,2] or side==0
			unroll(item,0. if n==1 else 1.)
		if i==4:
			item.part.visible=n==3
			item.part.position.y=.82

static func unroll(item:Dictionary,portion:float):
	item.part.scale.z=.15+1.85*portion
	item.part.position.z=-.6+item.part.scale.z*.5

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
	if k==KEY:s.signal_event("kill",REGION,"")
	else:s.signal_event("room",REGION,"house")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Мира")
	l.g.save_game()
	if s.ready():s.open()

static func tick(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0.:return
	var s=l.g.saga
	if not live(s):return
	if l.kind=="city" and not s.tracing and stage(s) in [1,2] and l.sites.has(SITES[0]):
		var a:Dictionary=l.sites[SITES[0]]
		var offset:Vector2=l._pos()-a.pos
		var weight:=Vector2(a.part.position.x,a.part.position.z)
		var limit:=.65 if result(s,TRACE)==0 else 1.25
		a.age=minf(limit,a.age+dt) if offset.distance_to(weight)<.5 else 0.
		a.part.scale.y=1.+a.age/limit*3.
		a.title="Держать!" if a.age>0. else ("Левый упор" if stage(s)==1 else "Правый упор")
		if a.age>=limit:
			l.g.sound.play("reply")
			change(l,stage(s)+1)
	if l.kind!="house" or not s.tracing:return
	if stage(s,TRACE)==1 and l.sites.has(SITES[3]):
		var mat:Dictionary=l.sites[SITES[3]]
		var delta:Vector2=l._pos()-mat.pos
		if absf(delta.x)>.46:mat.lit=false
		elif delta.y<-.31 and delta.y>-.96:mat.lit=true
		if mat.lit and delta.y>=1.05:change(l,2)
		else:unroll(mat,clampf((delta.y+.6)/1.85,0.,1.) if mat.lit else 0.)
	elif stage(s,TRACE)==3 and l.sites.has(SITES[4]):
		var press:Dictionary=l.sites[SITES[4]]
		press.age=fmod(press.age+dt,3.6)
		var teeth:=1+int(press.age/.9)
		press.lit=teeth==4
		press.part.position.y=.82+.17*teeth
		press.title="Печать  ·  %d/4"%teeth

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or l.kind!=("city" if i<3 else "house") or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=KEY if i<3 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or s.tracing!=(k==TRACE):return
	var n:=stage(s,k)
	match i:
		0:
			if n==3:finish_job(l,0)
			elif n in [1,2]:l.g.note(hint(s),5.)
			else:change(l,1)
		1:
			if n<4:change(l,7 if result(s,TRACE)==1 else 4)
			else:change(l,4+(n-3)%5)
		2:
			if n==7:finish_job(l,1)
			else:l.g.note("Из семи прошли четверо. Выстави остаток на счётах.",6.)
		3:
			if n in [1,2]:l.g.note(hint(s),5.)
			else:change(l,1)
		4:
			if n!=3:change(l,3)
			elif l.sites[key].lit:change(l,4)
			else:l.g.note("Не все зубцы вышли. Подожди до четырёх.",4.)
		5:
			if n in [2,4]:finish_job(l,int(n==4))
			else:l.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	func moving(i:int)->Mesh:
		if i==0:band(0.,0.,0.,.5,.07,BRASS,METAL)
		if i==3:
			box(0.,.105,0.,.89,.16,1.,WATER_BLUE,CLOTH)
			box(0.,.195,.3,.83,.022,.22,IVORY,CLOTH)
		if i==4:
			box(0.,0.,0.,.7,.12,.48,BRONZE,METAL)
			for j in 4:box(0.,-.12-.17*j,0.,.32,.105,.28,BRASS,METAL)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=2000+i
		match i:
			0:
				for d:float in S:
					rod(X*1.27*d,X*1.27*d+U*1.66,.09,OAK,WOOD)
					for j in 3:
						var opened:=side>=0 or n==3 or (n==2 and d<0.)
						box((1.16 if opened else .69)*d,.43+j*.4,0.,.34 if opened else 1.25,.18,.14,BEAM,WOOD)
				if n==3 or side==0:box(.13,1.01,.78,.35,.27,.04,SNOW,CLOTH)
			1:
				for d:float in S:rod(X*.76*d,X*.76*d+U*1.6,.065,BRONZE,METAL)
				for j in 2:
					var row:=U*(1.35-.66*j)
					rod(row-X*.76,row+X*.76,.035,IRON,METAL)
					for b in (7 if not j else 4):
						var moved:=j and ((n>=4 and b<n-4) or side==1)
						stone(row+X*(-.61+b*.18+(.68 if moved else 0.)),Vector3(.078,.13,.13),BRASS if moved else (WATER_BLUE if j else ROSE),CLOTH,8)
			2:
				box(0.,.78,-.47,1.74,1.56,.34,SOOT,WOOD)
				for j in 6:box((j-2.5)*.27,.76,-.18 if side!=1 else -.7,.24,1.51,.13,OAK,WOOD)
				box(0.,1.69,-.34,2.,.17,1.,BEAM,WOOD)
			3:
				box(0.,.043,.4,1.,.06,2.18,IRON,CLOTH)
				for j in 4:box(0.,.083,-.43+.51*j,.47,.012,.11,WATER_BLUE,LIGHT)
			4:
				band(0.,0.,.01,.45,.82,OAK,WOOD)
				box(0.,.86,0.,.77,.06,.61,IVORY,CLOTH)
				if side==1 or n==4:
					for j in 4:box(.15*j-.24,.91,0.,.09,.035,.14,ROSE,CLOTH)
			5:
				box(0.,.79,0.,1.13,1.53,.14,BEAM,WOOD)
				box(0.,.88,.1,.91,1.14,.06,IVORY,CLOTH)
				for j in 7:box(-.09,1.34-j*.148,.15,.52,.042,.05,SOOT,CLOTH)
				if side>=0:
					for j in (3 if side==0 else 4):box(.29,1.34-.148*j,.15,.1,.085,.05,ROSE if side else WATER_BLUE,CLOTH)
		return finish()
